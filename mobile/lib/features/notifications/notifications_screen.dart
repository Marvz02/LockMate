import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/security_alert.dart';
import '../../providers/notifications_provider.dart';
import '../../widgets/inputs.dart';

class NotificationsScreen extends StatelessWidget {
  static const route = '/notifications';

  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationsProvider>();
    final active = provider.active;
    final earlier = provider.earlier;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            BackHeader(
              title: 'Security Alerts',
              trailing: TextButton(
                onPressed: provider.markAllRead,
                child: const Text('Mark all read', style: TextStyle(fontSize: 13)),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 390),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Active Alerts
                      Row(
                        children: [
                          Text('Active Alerts',
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(width: 8),
                          if (active.isNotEmpty)
                            StatusBadgePill(
                                label: '${provider.unreadActive} new'),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (active.isEmpty)
                        _EmptyCard(message: 'No active security alerts')
                      else
                        for (final a in active) ...[
                          _AlertCard(alert: a),
                          const SizedBox(height: 10),
                        ],

                      const SizedBox(height: 14),

                      // Earlier
                      Text('Earlier',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 10),
                      if (earlier.isEmpty)
                        _EmptyCard(message: 'No earlier alerts')
                      else
                        for (final a in earlier) ...[
                          _AlertCard(alert: a),
                          const SizedBox(height: 10),
                        ],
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

class _EmptyCard extends StatelessWidget {
  final String message;

  const _EmptyCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(message,
          textAlign: TextAlign.center, style: AppFonts.caption),
    );
  }
}

class _AlertCard extends StatelessWidget {
  final SecurityAlert alert;

  const _AlertCard({required this.alert});

  @override
  Widget build(BuildContext context) {
    final isActive = alert.status == AlertStatus.active;
    final (accent, soft, icon) = switch (alert.severity) {
      AlertSeverity.warning =>
        (AppColors.warning, AppColors.warningSoft, Icons.sensors_rounded),
      AlertSeverity.danger => (
          AppColors.danger,
          AppColors.dangerSoft,
          Icons.gpp_maybe_outlined
        ),
      AlertSeverity.info => (
          AppColors.textSecondary,
          AppColors.surfaceMuted,
          Icons.info_outline_rounded
        ),
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isActive ? soft : AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isActive ? accent : AppColors.border,
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: isActive ? accent.withValues(alpha: 0.15) : AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 17, color: accent),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        alert.title,
                        style: AppFonts.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: isActive
                              ? accent
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                    if (isActive && !alert.isRead)
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${alert.lockerId} · ${alert.detail}',
                  style: AppFonts.caption,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(alert.timestamp, style: AppFonts.monoSmall),
                    const Spacer(),
                    if (isActive)
                      Text(
                        'Active',
                        style: AppFonts.caption.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    else
                      Text(
                        'Resolved',
                        style: AppFonts.caption.copyWith(
                          color: AppColors.success,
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
    );
  }
}
