import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locker_provider.dart';
import '../../services/mock_data.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/inputs.dart';
import '../authentication/login_screen.dart';
import '../emergency/card_security_screen.dart';
import '../locker/report_problem_screen.dart';

class ProfileScreen extends StatelessWidget {
  static const route = '/profile';

  const ProfileScreen({super.key});

  void _confirmSignOut(BuildContext context) {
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
          'You will need to enter your SMCTI faculty credentials to access your lockers again.',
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
              context.read<AuthProvider>().signOut();
              Navigator.of(context).pushNamedAndRemoveUntil(
                LoginScreen.route,
                (r) => false,
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final lockers = context.watch<LockerProvider>();
    final faculty = auth.faculty ?? MockData.faculty;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const BackHeader(title: 'Account Information'),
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
                        // Identity card
                        BorderedCard(
                          child: Row(
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(28),
                                ),
                                child: Text(
                                  faculty.initials,
                                  style: AppFonts.h2.copyWith(
                                    color: AppColors.onPrimary,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(faculty.fullName, style: AppFonts.h3),
                                    const SizedBox(height: 2),
                                    Text(faculty.department,
                                        style: AppFonts.caption),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Key-value list
                        BorderedCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              _InfoTile(
                                label: 'Faculty ID',
                                value: faculty.facultyId,
                                mono: true,
                              ),
                              const Divider(height: 1),
                              _InfoTile(
                                label: 'School Email',
                                value: faculty.email,
                                mono: true,
                              ),
                              const Divider(height: 1),
                              _InfoTile(
                                label: 'Assigned Lockers',
                                value: faculty.assignedLockers.join(', '),
                                mono: true,
                              ),
                              const Divider(height: 1),
                              _InfoTile(
                                label: 'Linked RFID Card',
                                value: lockers.cardActive
                                    ? '${faculty.rfidId} · Active'
                                    : '${faculty.rfidId} · Deactivated',
                                mono: true,
                                valueColor: lockers.cardActive
                                    ? AppColors.success
                                    : AppColors.danger,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Quick account links
                        BorderedCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              _ActionTile(
                                icon: Icons.credit_card_outlined,
                                title: 'Card & Security Settings',
                                subtitle: 'Manage RFID status & door alert timer',
                                onTap: () => Navigator.of(context)
                                    .pushNamed(CardSecurityScreen.route),
                              ),
                              const Divider(height: 1),
                              _ActionTile(
                                icon: Icons.build_outlined,
                                title: 'Report a Locker Issue',
                                subtitle: 'Send maintenance request to staff',
                                onTap: () => Navigator.of(context)
                                    .pushNamed(ReportProblemScreen.route),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        OutlinedAppButton(
                          label: 'Sign Out',
                          icon: Icons.logout_rounded,
                          color: AppColors.danger,
                          onPressed: () => _confirmSignOut(context),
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
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 18, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppFonts.bodyMedium
                        .copyWith(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  Text(subtitle, style: AppFonts.caption),
                ],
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

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  final bool mono;
  final Color? valueColor;

  const _InfoTile({
    required this.label,
    required this.value,
    this.mono = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: AppFonts.caption),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: (mono ? AppFonts.monoSmall : AppFonts.bodyMedium)
                  .copyWith(
                color: valueColor ?? AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
