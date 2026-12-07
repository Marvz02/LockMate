import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locker_provider.dart';
import '../../services/mock_data.dart';
import '../../widgets/buttons.dart';
import '../../widgets/form_fields.dart';
import '../../widgets/glass_header.dart';
import '../../widgets/toast.dart';
import '../access_logs/access_logs_screen.dart';
import '../emergency/card_security_screen.dart';
import '../locker/report_problem_screen.dart';
import '../shell/shell_controller.dart';

class ProfileScreen extends StatelessWidget {
  static const route = '/profile';

  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final lockers = context.watch<LockerProvider>();
    final faculty = auth.faculty ?? MockData.faculty;
    final lockerLabel = faculty.assignedLockers.join(' · ');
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
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Faculty profile summary card
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      decoration: BoxDecoration(
                        gradient: AppColors.cardGradient,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.cardRadius),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.navy.withValues(alpha: 0.3),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.3),
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              faculty.initials,
                              style: AppFonts.h2.copyWith(
                                color: AppColors.textInverse,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            faculty.fullName,
                            textAlign: TextAlign.center,
                            style: AppFonts.h2.copyWith(
                              color: AppColors.textInverse,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            faculty.department,
                            textAlign: TextAlign.center,
                            style: AppFonts.bodyText
                                .copyWith(color: Colors.white70),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.pillRadius),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.25),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('Assigned ',
                                    style: AppFonts.caption.copyWith(
                                        color: Colors.white70)),
                                Text(
                                  lockerLabel,
                                  style: AppFonts.monoSmall.copyWith(
                                    color: AppColors.textInverse,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Key info
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.cardRadius),
                        border:
                            Border.all(color: AppColors.border, width: 1),
                      ),
                      child: Column(
                        children: [
                          _InfoRow(
                            label: 'Faculty ID',
                            value: faculty.facultyId,
                            copyable: true,
                          ),
                          const Divider(height: 1),
                          _InfoRow(
                            label: 'School Email',
                            value: faculty.email,
                            copyable: true,
                          ),
                          const Divider(height: 1),
                          _InfoRow(
                              label: 'Linked RFID Card',
                              value: '${faculty.rfidId}-SMCTI'),
                          const Divider(height: 1),
                          _InfoRow(
                              label: 'RFID Status',
                              value:
                                  lockers.cardActive ? 'Active' : 'Suspended',
                              valueColor: lockers.cardActive
                                  ? AppColors.success
                                  : AppColors.danger),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Quick links
                    Text('Quick Links', style: AppFonts.title),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.cardRadius),
                        border:
                            Border.all(color: AppColors.border, width: 1),
                      ),
                      child: Column(
                        children: [
                          _LinkRow(
                            icon: Icons.credit_card_rounded,
                            iconBg: AppColors.primarySoft,
                            iconColor: AppColors.primary,
                            title: 'RFID Card & Emergency',
                            onTap: () => Navigator.of(context)
                                .pushNamed(CardSecurityScreen.route),
                          ),
                          const Divider(height: 1),
                          _LinkRow(
                            icon: Icons.password_rounded,
                            iconBg: AppColors.surfaceMuted,
                            iconColor: AppColors.navy,
                            title: 'Change 6-Digit PIN',
                            onTap: () => _showChangePinSheet(context, auth),
                          ),
                          const Divider(height: 1),
                          _LinkRow(
                            icon: Icons.history_rounded,
                            iconBg: AppColors.skySoft,
                            iconColor: AppColors.sky,
                            title: 'Access History',
                            onTap: () => Navigator.of(context)
                                .pushNamed(AccessLogsScreen.route),
                          ),
                          const Divider(height: 1),
                          _LinkRow(
                            icon: Icons.report_gmailerrorred_outlined,
                            iconBg: AppColors.warningSoft,
                            iconColor: AppColors.warning,
                            title: 'Report Locker Problem',
                            onTap: () => Navigator.of(context)
                                .pushNamed(ReportProblemScreen.route),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    OutlinedAppButton(
                      label: 'Sign Out',
                      icon: Icons.logout_rounded,
                      color: AppColors.danger,
                      onPressed: () => _confirmSignOut(context, auth),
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
            child: GlassHeader(title: 'Account Information'),
          ),
        ],
      ),
    );
  }

  void _confirmSignOut(BuildContext context, AuthProvider auth) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.border),
        ),
        title: Text('Sign Out?', style: AppFonts.h3.copyWith(fontSize: 16)),
        content: const Text(
          'You’ll need your Faculty ID and 6-digit PIN to sign back in.',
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
              context.read<ShellController>().syncIndex(0);
              auth.signOut();
              Navigator.of(context)
                  .pushNamedAndRemoveUntil('/', (_) => false);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Sign Out'),
          ),
        ],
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
                Text('Change 6-Digit PIN', style: AppFonts.h3),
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

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool copyable;

  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.copyable = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.cardPadding, vertical: 12),
      child: Row(
        children: [
          Text(label, style: AppFonts.caption),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.monoSmall.copyWith(
                color: valueColor ?? AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (copyable) ...[
            const SizedBox(width: 6),
            const Icon(Icons.copy_rounded,
                size: 13, color: AppColors.textTertiary),
          ],
        ],
      ),
    );
    if (!copyable) return content;
    return InkWell(
      onTap: () {
        Clipboard.setData(ClipboardData(text: value));
        showToast(context, 'Copied $value');
      },
      child: content,
    );
  }
}

class _LinkRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final VoidCallback onTap;

  const _LinkRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                title,
                style: AppFonts.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                size: 20, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}
