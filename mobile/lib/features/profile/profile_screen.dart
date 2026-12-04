import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../providers/auth_provider.dart';
import '../../services/mock_data.dart';
import '../../widgets/buttons.dart';
import '../../widgets/inputs.dart';
import '../authentication/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  static const route = '/profile';

  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final faculty = auth.faculty ?? MockData.faculty;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const BackHeader(title: 'Account Information'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 390),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Identity card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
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
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(faculty.fullName,
                                      style: AppFonts.h3),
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
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            _InfoTile(
                                label: 'Faculty ID',
                                value: faculty.facultyId,
                                mono: true),
                            const Divider(height: 1),
                            _InfoTile(
                                label: 'School Email',
                                value: faculty.email,
                                mono: true),
                            const Divider(height: 1),
                            _InfoTile(
                              label: 'Assigned Lockers',
                              value: faculty.assignedLockers.join(', '),
                              mono: true,
                            ),
                            const Divider(height: 1),
                            _InfoTile(
                              label: 'Linked RFID Card',
                              value: '${faculty.rfidId} Active',
                              mono: true,
                              valueColor: AppColors.success,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      OutlinedAppButton(
                        label: 'Sign Out',
                        icon: Icons.logout_rounded,
                        onPressed: () {
                          context.read<AuthProvider>().signOut();
                          Navigator.of(context)
                              .pushNamedAndRemoveUntil(
                            LoginScreen.route,
                            (r) => false,
                          );
                        },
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
