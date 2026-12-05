import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../models/access_log_event.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locker_provider.dart';
import '../../providers/logs_provider.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/inputs.dart';
import '../../widgets/status_badge.dart';
import '../dashboard/dashboard_screen.dart';
import '../emergency/card_security_screen.dart';

class PinVerificationScreen extends StatefulWidget {
  static const route = '/pin';

  const PinVerificationScreen({super.key});

  @override
  State<PinVerificationScreen> createState() => _PinVerificationScreenState();
}

class _PinVerificationScreenState extends State<PinVerificationScreen> {
  String? _error;
  int _failedAttempts = 0;

  void _verify(LockerProvider lockers, String facultyPin, String lockerId) {
    if (lockers.verifyPin(facultyPin)) {
      _failedAttempts = 0;
      lockers.unlockSelected(method: 'PIN');
      context.read<LogsProvider>().addEvent(
            AccessLogEvent(
              id: 'e-${DateTime.now().millisecondsSinceEpoch}',
              lockerId: lockerId,
              title: 'Locker Unlocked',
              detail: 'PIN · 4-digit Faculty PIN',
              timestamp: lockers.currentTimeLabel,
              dayGroup: 'Today',
              type: LogEventType.unlocked,
            ),
          );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$lockerId unlocked successfully')),
      );
      Navigator.of(context).pushNamedAndRemoveUntil(
        DashboardScreen.route,
        (r) => false,
      );
    } else {
      _failedAttempts += 1;
      context.read<LogsProvider>().addEvent(
            AccessLogEvent(
              id: 'e-${DateTime.now().millisecondsSinceEpoch}',
              lockerId: lockerId,
              title: 'Failed PIN Attempt',
              detail: 'PIN · Incorrect code',
              timestamp: lockers.currentTimeLabel,
              dayGroup: 'Today',
              type: LogEventType.denied,
            ),
          );
      setState(() => _error = _failedAttempts >= 3
          ? 'Multiple failed PIN attempts. Use Emergency Access if locked out.'
          : 'Incorrect PIN. Attempt $_failedAttempts of 3 — please try again.');
      lockers.clearPin();
    }
  }

  @override
  Widget build(BuildContext context) {
    final lockers = context.watch<LockerProvider>();
    final auth = context.watch<AuthProvider>();
    final selected = lockers.selected;
    final facultyPin = auth.faculty?.pin ?? '4821';
    final filled = lockers.enteredPin.length;

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) lockers.clearPin();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              BackHeader(
                title: 'PIN Verification',
                badge: selected.id,
                onBack: () {
                  lockers.clearPin();
                  Navigator.of(context).maybePop();
                },
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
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
                                    color: lockers.cardActive
                                        ? AppColors.successSoft
                                        : AppColors.warningSoft,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    Icons.nfc_rounded,
                                    size: 20,
                                    color: lockers.cardActive
                                        ? AppColors.success
                                        : AppColors.warning,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        lockers.cardActive
                                            ? 'RFID Verified'
                                            : 'PIN-Only Mode',
                                        style: AppFonts.title,
                                      ),
                                      Text(
                                        lockers.cardActive
                                            ? 'Card scanned near ${selected.id}'
                                            : 'Card deactivated · unlock with PIN',
                                        style: AppFonts.caption,
                                      ),
                                    ],
                                  ),
                                ),
                                StatusBadge(
                                  label: auth.faculty?.rfidId ?? 'ID-8842',
                                  tone: lockers.cardActive
                                      ? BadgeTone.success
                                      : BadgeTone.warning,
                                  icon: lockers.cardActive
                                      ? Icons.check_rounded
                                      : Icons.lock_outline_rounded,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // PIN indicator
                          const Text(
                            'Enter 4-Digit Faculty PIN',
                            textAlign: TextAlign.center,
                            style: AppFonts.h3,
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Two-factor protection against RFID cloning',
                            textAlign: TextAlign.center,
                            style: AppFonts.caption,
                          ),
                          const SizedBox(height: 18),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 22),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(
                                  AppSpacing.cardRadius),
                              border: Border.all(
                                color: _error != null
                                    ? AppColors.danger
                                    : AppColors.border,
                                width: _error != null ? 1.5 : 1,
                              ),
                            ),
                            child: PinDots(
                              filled: filled,
                              hasError: _error != null,
                            ),
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppColors.dangerSoft,
                                borderRadius: BorderRadius.circular(
                                    AppSpacing.inputRadius),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.error_outline_rounded,
                                      size: 16, color: AppColors.danger),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      _error!,
                                      style: AppFonts.caption
                                          .copyWith(color: AppColors.danger),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),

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
                                ? () =>
                                    _verify(lockers, facultyPin, selected.id)
                                : null,
                          ),
                          const SizedBox(height: 10),
                          Center(
                            child: TextButton(
                              onPressed: () {
                                lockers.clearPin();
                                Navigator.of(context).pushReplacementNamed(
                                    CardSecurityScreen.route);
                              },
                              child: Text(
                                'Lost RFID card or need Emergency Access?',
                                style: AppFonts.bodyText.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
