import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locker_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../services/mock_data.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/form_fields.dart';
import '../../widgets/status_badge.dart';
import '../access_logs/access_logs_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../locker/pin_verification_screen.dart';
import '../locker/report_problem_screen.dart';
import '../notifications/notifications_screen.dart';

class CardSecurityScreen extends StatelessWidget {
  static const route = '/card';

  const CardSecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final lockers = context.watch<LockerProvider>();
    final notifications = context.watch<NotificationsProvider>();
    final faculty = auth.faculty ?? MockData.faculty;
    final lockerLabel = faculty.assignedLockers.join(' · ');
    final cardActive = lockers.cardActive;
    final badgeId = '${faculty.rfidId}-SMCTI';

    return Scaffold(
      body: Column(
        children: [
          AppTopBar(
            rfidBadge: faculty.rfidId,
            rfidActive: cardActive,
            unreadCount: notifications.unreadActive,
            onBellTap: () =>
                Navigator.of(context).pushNamed(NotificationsScreen.route),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Card & Security',
                          style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 14),

                      // Dark RFID credential card with tap-to-copy
                      InkWell(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: badgeId));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text('Copied $badgeId to clipboard')),
                          );
                        },
                        borderRadius:
                            BorderRadius.circular(AppSpacing.cardRadius),
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity: cardActive ? 1.0 : 0.72,
                          child: Container(
                            width: double.infinity,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: cardActive
                                    ? const [
                                        AppColors.cardDark,
                                        AppColors.cardDarkAlt,
                                      ]
                                    : const [
                                        Color(0xFF334155),
                                        Color(0xFF1E293B),
                                      ],
                              ),
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.cardRadius),
                              border: Border.all(
                                color: cardActive
                                    ? AppColors.primary
                                    : AppColors.danger,
                                width: 1,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x180F172A),
                                  blurRadius: 16,
                                  offset: Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Stack(
                              children: [
                                Positioned(
                                  right: -28,
                                  top: -28,
                                  child: Container(
                                    width: 120,
                                    height: 120,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.onPrimary
                                            .withValues(alpha: 0.08),
                                        width: 18,
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(Icons.nfc_rounded,
                                              color: AppColors.onPrimary,
                                              size: 22),
                                          const SizedBox(width: 8),
                                          Text(
                                            'SMCTI FACULTY RFID',
                                            style: AppFonts.caption.copyWith(
                                              color: AppColors.onPrimary
                                                  .withValues(alpha: 0.75),
                                              letterSpacing: 1.1,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const Spacer(),
                                          StatusBadge(
                                            label: cardActive
                                                ? 'Active'
                                                : 'Deactivated',
                                            tone: cardActive
                                                ? BadgeTone.success
                                                : BadgeTone.danger,
                                            icon: cardActive
                                                ? Icons.check_circle_rounded
                                                : Icons.cancel_rounded,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 20),
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              badgeId,
                                              style: AppFonts.monoLarge.copyWith(
                                                color: AppColors.onPrimary,
                                                fontSize: 20,
                                                letterSpacing: 1.5,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Icon(
                                            Icons.copy_rounded,
                                            size: 14,
                                            color: AppColors.onPrimary
                                                .withValues(alpha: 0.65),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        faculty.fullName,
                                        style: AppFonts.bodyMedium.copyWith(
                                          color: AppColors.onPrimary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        lockerLabel,
                                        style: AppFonts.monoSmall.copyWith(
                                          color: AppColors.onPrimary
                                              .withValues(alpha: 0.75),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (!cardActive) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.dangerSoft,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.cardRadius),
                            border: Border.all(
                                color: AppColors.danger.withValues(alpha: 0.35)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline_rounded,
                                  size: 18, color: AppColors.danger),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'This RFID card is disabled. Contact SMCTI IT Staff to issue or reactivate a card. PIN unlock remains active.',
                                  style: AppFonts.caption
                                      .copyWith(color: AppColors.danger),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),

                      // Authentication & Alerts
                      const SectionHeader(title: 'Authentication & Alerts'),
                      BorderedCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            _SettingRow(
                              icon: Icons.pin_outlined,
                              title: '4-Digit Faculty PIN',
                              subtitle: 'Required after every RFID scan',
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TextButton(
                                    onPressed: () =>
                                        _showChangePinSheet(context, auth),
                                    child: const Text('Change',
                                        style: TextStyle(fontSize: 12)),
                                  ),
                                  const SizedBox(width: 4),
                                  OutlinedButton(
                                    onPressed: () => Navigator.of(context)
                                        .pushNamed(PinVerificationScreen.route),
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(58, 34),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10),
                                      textStyle: AppFonts.caption.copyWith(
                                          fontWeight: FontWeight.w600),
                                    ),
                                    child: const Text('Verify'),
                                  ),
                                ],
                              ),
                            ),
                            const Divider(height: 1),
                            _SettingRow(
                              icon: Icons.timer_outlined,
                              title: 'Open-Door Alert Timer',
                              subtitle: lockers.alertTimerOn
                                  ? 'Tap row to change duration (${lockers.alertTimerSeconds}s)'
                                  : 'Alert notifications paused',
                              onTap: lockers.alertTimerOn
                                  ? () => _pickTimerDuration(context, lockers)
                                  : null,
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${lockers.alertTimerSeconds}s ${lockers.alertTimerOn ? "ON" : "OFF"}',
                                    style: AppFonts.monoSmall.copyWith(
                                      color: lockers.alertTimerOn
                                          ? AppColors.success
                                          : AppColors.textTertiary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Switch(
                                    value: lockers.alertTimerOn,
                                    onChanged: lockers.setAlertTimerOn,
                                    activeThumbColor: AppColors.primary,
                                  ),
                                ],
                              ),
                            ),
                            const Divider(height: 1),
                            _SettingRow(
                              icon: Icons.bug_report_outlined,
                              title: 'Report Locker Problem',
                              subtitle: 'Send a maintenance report to staff',
                              trailing: const Icon(
                                Icons.chevron_right_rounded,
                                size: 20,
                                color: AppColors.textTertiary,
                              ),
                              onTap: () => Navigator.of(context)
                                  .pushNamed(ReportProblemScreen.route),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Emergency & Lost ID
                      const SectionHeader(title: 'Emergency & Lost ID'),
                      BorderedCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.warningSoft,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.emergency_outlined,
                                      size: 20, color: AppColors.warning),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text('Emergency Locker Access',
                                          style: AppFonts.title),
                                      Text(
                                        'Locked out? Request a staff override for ${lockers.selected.id}.',
                                        style: AppFonts.caption,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            OutlinedAppButton(
                              label: 'Request Staff Override',
                              icon: Icons.support_agent_outlined,
                              onPressed: () => _confirmOverride(
                                  context, lockers.selected.id),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      AccentButton(
                        label: cardActive
                            ? 'Deactivate Lost RFID Card'
                            : 'RFID Card Deactivated',
                        icon: Icons.credit_card_off_outlined,
                        onPressed: cardActive
                            ? () => _confirmDeactivate(
                                context, lockers, badgeId)
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        current: AppNavTab.cardHelp,
        onChanged: (tab) {
          switch (tab) {
            case AppNavTab.locker:
              Navigator.of(context).pushNamedAndRemoveUntil(
                  DashboardScreen.route, (r) => false);
              break;
            case AppNavTab.logs:
              Navigator.of(context)
                  .pushReplacementNamed(AccessLogsScreen.route);
              break;
            case AppNavTab.cardHelp:
              break;
          }
        },
      ),
    );
  }

  void _showChangePinSheet(BuildContext context, AuthProvider auth) {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    String? err;
    final expectedPin = auth.faculty?.pin ?? MockData.faculty.pin;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              14,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Update 4-Digit PIN', style: AppFonts.h3),
                const SizedBox(height: 4),
                const Text(
                  'Enter your current PIN and choose a new 4-digit security PIN.',
                  style: AppFonts.caption,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'Current PIN',
                  hint: '••••',
                  controller: currentCtrl,
                  keyboardType: TextInputType.number,
                  obscure: true,
                  maxLength: 4,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'New 4-Digit PIN',
                  hint: '••••',
                  controller: newCtrl,
                  keyboardType: TextInputType.number,
                  obscure: true,
                  maxLength: 4,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                if (err != null) ...[
                  const SizedBox(height: 8),
                  Text(err!,
                      style:
                          AppFonts.caption.copyWith(color: AppColors.danger)),
                ],
                const SizedBox(height: 16),
                PrimaryButton(
                  label: 'Save New PIN',
                  icon: Icons.check_rounded,
                  onPressed: () {
                    if (currentCtrl.text != expectedPin) {
                      setSheetState(
                          () => err = 'Current PIN does not match.');
                      return;
                    }
                    if (newCtrl.text.length != 4) {
                      setSheetState(
                          () => err = 'New PIN must be exactly 4 digits.');
                      return;
                    }
                    auth.updatePin(newCtrl.text);
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('4-digit Faculty PIN updated')),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _pickTimerDuration(BuildContext context, LockerProvider lockers) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Open-Door Alert Delay', style: AppFonts.h3),
              const SizedBox(height: 4),
              const Text(
                'Choose how long a locker door can stay open before an alert is sent.',
                style: AppFonts.caption,
              ),
              const SizedBox(height: 14),
              for (final sec in [30, 60, 120]) ...[
                ListTile(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  title: Text('$sec seconds', style: AppFonts.bodyMedium),
                  trailing: lockers.alertTimerSeconds == sec
                      ? const Icon(Icons.check_circle_rounded,
                          color: AppColors.primary)
                      : null,
                  onTap: () {
                    lockers.setAlertTimerSeconds(sec);
                    Navigator.of(ctx).pop();
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _confirmOverride(BuildContext context, String lockerId) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.border),
        ),
        title: Text('Request Staff Override?',
            style: AppFonts.h3.copyWith(fontSize: 16)),
        content: Text(
          'SMCTI Campus Security & IT Staff will be notified to remotely unlock $lockerId for you.',
          style: AppFonts.bodyText,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      'Override request sent to SMCTI staff for $lockerId'),
                ),
              );
            },
            child: const Text('Send Request'),
          ),
        ],
      ),
    );
  }

  void _confirmDeactivate(
      BuildContext context, LockerProvider lockers, String badgeId) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.border),
        ),
        title: Text('Deactivate RFID Card?',
            style: AppFonts.h3.copyWith(fontSize: 16)),
        content: Text(
          'Your linked RFID card ($badgeId) will stop working until a staff member reactivates it. You can still unlock with your PIN.',
          style: AppFonts.bodyText,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              lockers.deactivateCard();
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('RFID card deactivated'),
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Deactivate'),
          ),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  const _SettingRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppFonts.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                Text(subtitle, style: AppFonts.caption),
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing,
        ],
      ),
    );
    if (onTap == null) return row;
    return InkWell(onTap: onTap, child: row);
  }
}
