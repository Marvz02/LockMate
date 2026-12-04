import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locker_provider.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/inputs.dart';
import '../../widgets/status_badge.dart';
import '../dashboard/dashboard_screen.dart';

class PinVerificationScreen extends StatefulWidget {
  static const route = '/pin';

  const PinVerificationScreen({super.key});

  @override
  State<PinVerificationScreen> createState() => _PinVerificationScreenState();
}

class _PinVerificationScreenState extends State<PinVerificationScreen> {
  String? _error;

  @override
  Widget build(BuildContext context) {
    final lockers = context.watch<LockerProvider>();
    final auth = context.watch<AuthProvider>();
    final selected = lockers.selected;
    final facultyPin = auth.faculty?.pin ?? '4821';
    final filled = lockers.enteredPin.length;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            BackHeader(
              title: 'PIN Verification',
              badge: selected.id,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 390),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // RFID verified card
                      BorderedCard(
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.successSoft,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.nfc_rounded,
                                  size: 20, color: AppColors.success),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('RFID Verified',
                                      style: AppFonts.title),
                                  Text(
                                    'Card scanned near ${selected.id}',
                                    style: AppFonts.caption,
                                  ),
                                ],
                              ),
                            ),
                            StatusBadge(
                              label: auth.faculty?.rfidId ?? 'ID-8842',
                              tone: BadgeTone.success,
                              icon: Icons.check_rounded,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),

                      // PIN indicator
                      Text(
                        'Enter 4-digit Faculty PIN',
                        textAlign: TextAlign.center,
                        style: AppFonts.h3,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Protected against RFID cloning',
                        textAlign: TextAlign.center,
                        style: AppFonts.caption,
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 22),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.cardRadius),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: PinDots(filled: filled),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: AppFonts.caption
                              .copyWith(color: AppColors.danger),
                        ),
                      ],
                      const SizedBox(height: 24),

                      // Keypad
                      NumericKeypad(
                        onDigit: (d) {
                          setState(() => _error = null);
                          lockers.appendPin(d);
                        },
                        onClear: () {
                          setState(() => _error = null);
                          lockers.clearPin();
                        },
                        onBackspace: lockers.backspacePin,
                      ),
                      const SizedBox(height: 12),

                      PrimaryButton(
                        label: 'Verify & Unlock Locker',
                        icon: Icons.lock_open_rounded,
                        onPressed: filled == 4
                            ? () {
                                if (lockers.verifyPin(facultyPin)) {
                                  lockers.unlockSelected(method: 'PIN');
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                          '${selected.id} unlocked successfully'),
                                    ),
                                  );
                                  Navigator.of(context)
                                      .pushNamedAndRemoveUntil(
                                    DashboardScreen.route,
                                    (r) => false,
                                  );
                                } else {
                                  setState(() => _error =
                                      'Incorrect PIN. Try again.');
                                  lockers.clearPin();
                                }
                              }
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: TextButton(
                          onPressed: () => Navigator.of(context)
                              .pushReplacementNamed('/card'),
                          child: const Text(
                            'Lost RFID card or need Emergency Access?',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
