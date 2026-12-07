import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../models/access_log_event.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locker_provider.dart';
import '../../providers/logs_provider.dart';
import '../../services/mock_data.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/buttons.dart';
import '../../widgets/glass_header.dart';
import '../../widgets/inputs.dart';
import '../../widgets/toast.dart';
import '../emergency/card_security_screen.dart';
import '../shell/shell_controller.dart';

class PinVerificationScreen extends StatefulWidget {
  static const route = '/pin';

  const PinVerificationScreen({super.key});

  @override
  State<PinVerificationScreen> createState() => _PinVerificationScreenState();
}

class _PinVerificationScreenState extends State<PinVerificationScreen> {
  bool _error = false;
  bool _unlocked = false;
  String? _message;
  int _attempts = 0;

  void _verify() {
    final lockers = context.read<LockerProvider>();
    final auth = context.read<AuthProvider>();
    final logs = context.read<LogsProvider>();
    final faculty = auth.faculty ?? MockData.faculty;
    final locker = lockers.selected;
    final expected = auth.faculty?.pin ?? MockData.faculty.pin;

    if (lockers.verifyPin(expected)) {
      _attempts = 0;
      lockers.unlockSelected(method: 'PIN');
      logs.addEvent(AccessLogEvent(
        id: 'e${DateTime.now().millisecondsSinceEpoch}',
        lockerId: locker.id,
        title: 'Locker Unlocked',
        detail: 'PIN · 6-digit Faculty PIN',
        timestamp: lockers.currentTimeLabel,
        dayGroup: 'Today',
        type: LogEventType.unlocked,
        facultyName: faculty.fullName,
        method: LogMethod.pin,
      ));
      setState(() {
        _error = false;
        _unlocked = true;
        _message = '${locker.id} unlocked successfully';
      });
      showToast(context, _message!, success: true);
    } else {
      _attempts += 1;
      logs.addEvent(AccessLogEvent(
        id: 'e${DateTime.now().millisecondsSinceEpoch}',
        lockerId: locker.id,
        title: 'Failed PIN Attempt',
        detail: 'PIN · Incorrect code',
        timestamp: lockers.currentTimeLabel,
        dayGroup: 'Today',
        type: LogEventType.denied,
        facultyName: faculty.fullName,
        method: LogMethod.pin,
      ));
      lockers.clearPin();
      setState(() {
        _error = true;
        _unlocked = false;
        _message = _attempts >= 3
            ? 'Multiple failed PIN attempts. Use Emergency Card access if locked out.'
            : 'Incorrect PIN · Attempt $_attempts of 3';
      });
    }
  }

  void _pickLocker(BuildContext context, LockerProvider lockers) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Select Locker', style: AppFonts.h3),
              const SizedBox(height: 4),
              const Text(
                'Choose which locker to unlock with your 6-digit PIN.',
                style: AppFonts.caption,
              ),
              const SizedBox(height: 12),
              for (final l in lockers.lockers)
                ListTile(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  title: Text(l.id, style: AppFonts.mono),
                  subtitle: Text(l.location, style: AppFonts.caption),
                  trailing: l.id == lockers.selected.id
                      ? const Icon(Icons.check_circle_rounded,
                          color: AppColors.primary)
                      : null,
                  onTap: () {
                    lockers.select(l.id);
                    Navigator.of(ctx).pop();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _reset() {
    context.read<LockerProvider>().clearPin();
    setState(() {
      _error = false;
      _unlocked = false;
      _message = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lockers = context.watch<LockerProvider>();
    final auth = context.watch<AuthProvider>();
    final faculty = auth.faculty;
    final locker = lockers.selected;
    final entered = lockers.enteredPin;
    final complete = entered.length == LockerProvider.pinLength;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screenH,
                  60 + MediaQuery.of(context).padding.top + AppSpacing.md,
                  AppSpacing.screenH,
                  AppSpacing.xxl,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Contextual locker header card
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.cardPadding),
                      decoration: BoxDecoration(
                        gradient: AppColors.cardGradient,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.cardRadius),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.navy.withValues(alpha: 0.3),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.25),
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              locker.isLocked
                                  ? Icons.lock_rounded
                                  : Icons.lock_open_rounded,
                              color: AppColors.textInverse,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: InkWell(
                              onTap: () => _pickLocker(context, lockers),
                              borderRadius: BorderRadius.circular(8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'PIN Verification',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppFonts.caption
                                        .copyWith(color: Colors.white70),
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          locker.id,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppFonts.monoLarge.copyWith(
                                            color: AppColors.textInverse,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        size: 18,
                                        color: Colors.white70,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.pillRadius),
                            ),
                            child: Text(
                              faculty?.facultyId ?? 'SMCTI-FAC-0412',
                              style: AppFonts.monoSmall.copyWith(
                                color: AppColors.textInverse,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    if (_unlocked) ...[
                      _UnlockedConfirmation(
                        lockerId: locker.id,
                        message: _message ?? '',
                        onDone: _reset,
                      ),
                    ] else ...[
                      Center(
                        child: Text(
                          'Enter 6-Digit Faculty PIN',
                          style: AppFonts.h3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Center(
                        child: Text(
                          'Use your personal PIN to unlock ${locker.id}',
                          style: AppFonts.caption,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xl,
                            vertical: AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.cardRadius),
                          border: Border.all(
                            color: _error
                                ? AppColors.danger
                                : AppColors.border,
                            width: _error ? 1.5 : 1,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x0A0F1B33),
                              blurRadius: 12,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: PinDots(
                          filled: entered.length,
                          length: LockerProvider.pinLength,
                          hasError: _error,
                        ),
                      ),
                      if (_message != null && _error) ...[
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: AppColors.dangerSoft,
                            borderRadius: BorderRadius.circular(
                                AppSpacing.buttonRadius),
                            border: Border.all(
                              color: AppColors.danger
                                  .withValues(alpha: 0.4),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline_rounded,
                                  size: 18, color: AppColors.danger),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  _message!,
                                  style: AppFonts.bodyText
                                      .copyWith(color: AppColors.danger),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xl),
                        child: NumericKeypad(
                          onDigit: (d) {
                            setState(() {
                              _error = false;
                              _message = null;
                            });
                            lockers.appendPin(d);
                          },
                          onClear: _reset,
                          onBackspace: lockers.backspacePin,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      PrimaryButton(
                        label: 'Verify & Unlock',
                        onPressed: complete ? _verify : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Center(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          children: [
                            TextButton(
                              onPressed: () => Navigator.of(context)
                                  .pushNamed(CardSecurityScreen.route),
                              child: Text(
                                'Emergency / Lost Card',
                                style: AppFonts.label.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => context
                                  .read<ShellController>()
                                  .goTo(AppNavTab.home),
                              child: Text(
                                'Back to Home',
                                style: AppFonts.label.copyWith(
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: GlassHeader(
              title: 'PIN Verification',
              badge: StatusBadgePill(label: locker.id),
              leading: Semantics(
                label: 'Back to Home',
                button: true,
                child: InkWell(
                  onTap: () =>
                      context.read<ShellController>().goTo(AppNavTab.home),
                  borderRadius: BorderRadius.circular(10),
                  child: const SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(Icons.arrow_back_rounded,
                        size: 22, color: AppColors.textPrimary),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UnlockedConfirmation extends StatelessWidget {
  final String lockerId;
  final String message;
  final VoidCallback onDone;

  const _UnlockedConfirmation({
    required this.lockerId,
    required this.message,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(
          color: AppColors.success.withValues(alpha: 0.4),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0F1B33),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.successSoft,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.success.withValues(alpha: 0.4),
                width: 1.5,
              ),
            ),
            child: const Icon(Icons.lock_open_rounded,
                size: 34, color: AppColors.success),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Unlocked', style: AppFonts.h2),
          const SizedBox(height: 4),
          Text(message,
              style: AppFonts.bodyText, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(
            'Collect your belongings and close the door.',
            style: AppFonts.caption,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(label: 'Done', onPressed: onDone),
        ],
      ),
    );
  }
}
