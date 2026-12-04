import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locker_provider.dart';
import '../../services/mock_data.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/status_badge.dart';
import '../access_logs/access_logs_screen.dart';
import '../dashboard/dashboard_screen.dart';

class CardSecurityScreen extends StatefulWidget {
  static const route = '/card';

  const CardSecurityScreen({super.key});

  @override
  State<CardSecurityScreen> createState() => _CardSecurityScreenState();
}

class _CardSecurityScreenState extends State<CardSecurityScreen> {
  bool _cardActive = MockData.rfidCard.isActive;
  final int _alertTimerSeconds = 60;
  bool _alertTimerOn = true;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final lockers = context.watch<LockerProvider>();
    final faculty = auth.faculty ?? MockData.faculty;
    final lockerLabel =
        faculty.assignedLockers.join(' · ');

    return Scaffold(
      body: Column(
        children: [
          const AppTopBar(rfidBadge: 'ID-8842'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 390),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Card & Security',
                        style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 14),

                    // Dark RFID credential card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.cardDark,
                            AppColors.cardDarkAlt,
                          ],
                        ),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.cardRadius),
                        border: Border.all(
                          color: AppColors.primary,
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.nfc_rounded,
                                  color: AppColors.onPrimary, size: 22),
                              const Spacer(),
                              StatusBadge(
                                label: _cardActive ? 'Active' : 'Deactivated',
                                tone: _cardActive
                                    ? BadgeTone.success
                                    : BadgeTone.danger,
                                icon: _cardActive
                                    ? Icons.check_circle_rounded
                                    : Icons.cancel_rounded,
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text(
                            MockData.rfidCard.badgeId,
                            style: AppFonts.monoLarge.copyWith(
                              color: AppColors.onPrimary,
                              fontSize: 20,
                              letterSpacing: 1.5,
                            ),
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
                              color: AppColors.onPrimary.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Authentication & Alerts
                    SectionHeader(title: 'Authentication & Alerts'),
                    BorderedCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          _SettingRow(
                            icon: Icons.pin_outlined,
                            title: '4-Digit Faculty PIN',
                            subtitle: 'Required after every RFID scan',
                            trailing: OutlinedButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        'PIN test mode — enter current PIN on device'),
                                  ),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(64, 34),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12),
                                textStyle: AppFonts.caption
                                    .copyWith(fontWeight: FontWeight.w600),
                              ),
                              child: const Text('Test'),
                            ),
                          ),
                          const Divider(height: 1),
                          _SettingRow(
                            icon: Icons.timer_outlined,
                            title: 'Open-Door Alert Timer',
                            subtitle:
                                'Notify if door stays open past timer',
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${_alertTimerSeconds}s ${_alertTimerOn ? "ON" : "OFF"}',
                                  style: AppFonts.monoSmall.copyWith(
                                    color: _alertTimerOn
                                        ? AppColors.success
                                        : AppColors.textTertiary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Switch(
                                  value: _alertTimerOn,
                                  onChanged: (v) =>
                                      setState(() => _alertTimerOn = v),
                                  activeThumbColor: AppColors.primary,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Emergency & Lost ID
                    SectionHeader(title: 'Emergency & Lost ID'),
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
                                child: const Icon(
                                    Icons.emergency_outlined,
                                    size: 20,
                                    color: AppColors.warning),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text('Emergency Locker Access',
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
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Override request sent to SMCTI staff'),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    AccentButton(
                      label: 'Deactivate Lost RFID Card',
                      icon: Icons.credit_card_off_outlined,
                      onPressed: _cardActive
                          ? () => _confirmDeactivate(context)
                          : null,
                    ),
                  ],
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
                  .pushNamed(AccessLogsScreen.route);
              break;
            case AppNavTab.cardHelp:
              break;
          }
        },
      ),
    );
  }

  void _confirmDeactivate(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.border),
        ),
        title: Text('Deactivate RFID Card?',
            style: AppFonts.h3.copyWith(fontSize: 16)),
        content: const Text(
          'Your linked RFID card (ID-8842-SMCTI) will stop working until a staff member reactivates it. You can still unlock with your PIN.',
          style: TextStyle(fontSize: 13, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() => _cardActive = false);
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('RFID card deactivated'),
                ),
              );
            },
            style: TextButton.styleFrom(
                foregroundColor: AppColors.danger),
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

  const _SettingRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppFonts.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                )),
                Text(subtitle, style: AppFonts.caption),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}
