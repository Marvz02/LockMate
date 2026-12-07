import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locker_provider.dart';
import '../../services/mock_data.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/buttons.dart';
import '../../widgets/form_fields.dart';
import '../../widgets/glass_header.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/toast.dart';
import '../locker/report_problem_screen.dart';
import '../shell/shell_controller.dart';

class CardSecurityScreen extends StatelessWidget {
  static const route = '/card';

  const CardSecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final lockers = context.watch<LockerProvider>();
    final faculty = auth.faculty ?? MockData.faculty;
    final lockerLabel = faculty.assignedLockers.join(' · ');
    final cardActive = lockers.cardActive;
    final badgeId = '${faculty.rfidId}-SMCTI';
    final topInset = MediaQuery.of(context).padding.top;
    final headerHeight = 60 + topInset;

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
                  headerHeight + AppSpacing.md,
                  AppSpacing.screenH,
                  AppSpacing.xxl,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Virtual navy-gradient SMCTI RFID Faculty Badge
                    InkWell(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: badgeId));
                        showToast(context, 'Copied $badgeId to clipboard');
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
                            gradient: cardActive
                                ? AppColors.cardGradient
                                : const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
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
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.navy.withValues(alpha: 0.35),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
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
                              Positioned(
                                left: -20,
                                bottom: -30,
                                child: Container(
                                  width: 100,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.25),
                                      width: 14,
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const Spacer(),
                                        StatusBadge(
                                          label: cardActive
                                              ? 'Active'
                                              : 'Suspended',
                                          tone: cardActive
                                              ? BadgeTone.success
                                              : BadgeTone.danger,
                                          icon: cardActive
                                              ? Icons.check_circle_rounded
                                              : Icons.cancel_rounded,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 22),
                                    Text(
                                      'CARD UID',
                                      style: AppFonts.caption.copyWith(
                                        color: AppColors.onPrimary
                                            .withValues(alpha: 0.6),
                                        letterSpacing: 1.4,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            badgeId,
                                            style: AppFonts.monoLarge.copyWith(
                                              color: AppColors.onPrimary,
                                              fontSize: 20,
                                              letterSpacing: 1.5,
                                              fontWeight: FontWeight.w600,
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
                                    const SizedBox(height: 14),
                                    Text(
                                      faculty.fullName,
                                      style: AppFonts.title.copyWith(
                                        color: AppColors.onPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        Text(
                                          'Assigned locker ',
                                          style: AppFonts.caption.copyWith(
                                            color: AppColors.onPrimary
                                                .withValues(alpha: 0.7),
                                          ),
                                        ),
                                        Text(
                                          lockerLabel,
                                          style: AppFonts.monoSmall.copyWith(
                                            color: AppColors.onPrimary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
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
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.dangerSoft,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.cardRadius),
                          border: Border.all(
                              color:
                                  AppColors.danger.withValues(alpha: 0.35)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline_rounded,
                                size: 18, color: AppColors.danger),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'This RFID card is suspended. Contact SMCTI IT Staff to reactivate it. PIN unlock remains active.',
                                style: AppFonts.caption
                                    .copyWith(color: AppColors.danger),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),

                    // Emergency & access actions
                    Text('Emergency & Access', style: AppFonts.title),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.cardRadius),
                        border:
                            Border.all(color: AppColors.border, width: 1),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0A0F1B33),
                            blurRadius: 12,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _ActionRow(
                            icon: Icons.pin_outlined,
                            iconColor: AppColors.primary,
                            iconBg: AppColors.primarySoft,
                            title: 'Use Emergency PIN',
                            subtitle:
                                'Unlock ${lockers.selected.id} with your 6-digit PIN',
                            onTap: () => _confirmEmergencyPin(
                                context, lockers.selected.id),
                          ),
                          const Divider(height: 1),
                          _ActionRow(
                            icon: Icons.credit_card_off_outlined,
                            iconColor: AppColors.danger,
                            iconBg: AppColors.dangerSoft,
                            title: 'Suspend Lost Card',
                            subtitle: cardActive
                                ? 'Disable $badgeId immediately'
                                : 'Card is already suspended',
                            onTap: cardActive
                                ? () => _confirmSuspend(
                                    context, lockers, badgeId)
                                : null,
                          ),
                          const Divider(height: 1),
                          _ActionRow(
                            icon: Icons.support_agent_outlined,
                            iconColor: AppColors.sky,
                            iconBg: AppColors.skySoft,
                            title: 'IT Helpdesk',
                            subtitle: 'SMCTI IT & Campus Security contact',
                            onTap: () => _showHelpdeskSheet(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Account security
                    Text('Account Security', style: AppFonts.title),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.cardRadius),
                        border:
                            Border.all(color: AppColors.border, width: 1),
                      ),
                      child: _ActionRow(
                        icon: Icons.password_rounded,
                        iconColor: AppColors.navy,
                        iconBg: AppColors.surfaceMuted,
                        title: 'Change 6-Digit PIN',
                        subtitle: 'Update your faculty security PIN',
                        trailing: const Icon(Icons.chevron_right_rounded,
                            size: 20, color: AppColors.textTertiary),
                        onTap: () => _showChangePinSheet(context, auth),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    OutlinedAppButton(
                      label: 'Report Locker Problem',
                      icon: Icons.bug_report_outlined,
                      onPressed: () =>
                          Navigator.of(context).pushNamed(ReportProblemScreen.route),
                    ),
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
              title: 'RFID Card & Emergency',
              leading: Semantics(
                label: 'Back',
                button: true,
                child: InkWell(
                  onTap: () => Navigator.of(context).maybePop(),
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

  void _confirmEmergencyPin(BuildContext context, String lockerId) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.border),
        ),
        title: Text('Use Emergency PIN?',
            style: AppFonts.h3.copyWith(fontSize: 16)),
        content: Text(
          'You’ll be taken to the PIN keypad to unlock $lockerId with your 6-digit faculty PIN.',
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
              Navigator.of(context).pop();
              context.read<ShellController>().goTo(AppNavTab.pin);
            },
            child: const Text('Open Keypad'),
          ),
        ],
      ),
    );
  }

  void _confirmSuspend(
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
        title: Text('Suspend Lost Card?',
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
              showToast(context, 'RFID card suspended', success: true);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Suspend'),
          ),
        ],
      ),
    );
  }

  void _showHelpdeskSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl, 4, AppSpacing.xl, AppSpacing.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('SMCTI IT Helpdesk', style: AppFonts.h3),
            const SizedBox(height: 4),
            Text(
              'St. Mary’s College of Tagum, Inc. · IT & Campus Security',
              style: AppFonts.caption,
            ),
            const SizedBox(height: AppSpacing.lg),
            _ContactRow(
              icon: Icons.phone_rounded,
              label: 'Local',
              value: '101',
            ),
            _ContactRow(
              icon: Icons.email_outlined,
              label: 'Email',
              value: 'it.helpdesk@smcti.edu.ph',
            ),
            _ContactRow(
              icon: Icons.place_outlined,
              label: 'Office',
              value: 'ICT Center · 2F Admin Building',
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: 'Message Helpdesk',
              icon: Icons.chat_bubble_outline_rounded,
              onPressed: () {
                Navigator.of(ctx).pop();
                showToast(context, 'Message sent to SMCTI IT Helpdesk',
                    success: true);
              },
            ),
          ],
        ),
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
                Text('Update 6-Digit PIN', style: AppFonts.h3),
                const SizedBox(height: 4),
                const Text(
                  'Enter your current PIN and choose a new 6-digit security PIN.',
                  style: AppFonts.caption,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'Current PIN',
                  hint: '••••••',
                  controller: currentCtrl,
                  keyboardType: TextInputType.number,
                  obscure: true,
                  maxLength: AuthProvider.pinLength,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'New 6-Digit PIN',
                  hint: '••••••',
                  controller: newCtrl,
                  keyboardType: TextInputType.number,
                  obscure: true,
                  maxLength: AuthProvider.pinLength,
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
                    if (newCtrl.text.length != AuthProvider.pinLength) {
                      setSheetState(
                          () => err = 'New PIN must be exactly 6 digits.');
                      return;
                    }
                    auth.updatePin(newCtrl.text);
                    Navigator.of(ctx).pop();
                    showToast(context, '6-digit Faculty PIN updated',
                        success: true);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _ActionRow({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 19, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppFonts.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: onTap == null
                        ? AppColors.textTertiary
                        : AppColors.textPrimary,
                  ),
                ),
                Text(subtitle, style: AppFonts.caption),
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing ??
              const Icon(Icons.chevron_right_rounded,
                  size: 20, color: AppColors.textTertiary),
        ],
      ),
    );
    if (onTap == null) return row;
    return InkWell(onTap: onTap, child: row);
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Text(label, style: AppFonts.caption),
          const Spacer(),
          Text(value, style: AppFonts.monoSmall),
        ],
      ),
    );
  }
}
