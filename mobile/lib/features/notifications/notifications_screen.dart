import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../models/security_alert.dart';
import '../../providers/notifications_provider.dart';
import '../../widgets/cards.dart';
import '../../widgets/inputs.dart';

class NotificationsScreen extends StatelessWidget {
  static const route = '/notifications';

  const NotificationsScreen({super.key});

  void _resolveWithUndo(
    BuildContext context,
    NotificationsProvider provider,
    SecurityAlert alert,
  ) {
    provider.resolve(alert.id);
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${alert.title} marked resolved'),
        action: SnackBarAction(
          label: 'Undo',
          textColor: AppColors.primarySoft,
          onPressed: () => provider.unresolve(alert.id),
        ),
      ),
    );
  }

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
                onPressed:
                    provider.unreadActive > 0 ? provider.markAllRead : null,
                child: const Text('Mark all read',
                    style: TextStyle(fontSize: 13)),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async {
                  await Future<void>.delayed(const Duration(milliseconds: 350));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Alerts up to date'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Active Alerts
                          Row(
                            children: [
                              Text('Active Alerts',
                                  style:
                                      Theme.of(context).textTheme.titleMedium),
                              const SizedBox(width: 8),
                              if (provider.unreadActive > 0)
                                StatusBadgePill(
                                    label: '${provider.unreadActive} new'),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (active.isEmpty)
                            const _EmptyCard(
                              icon: Icons.verified_user_outlined,
                              message:
                                  'No active security alerts. All clear!',
                            )
                          else
                            for (final a in active) ...[
                              Dismissible(
                                key: ValueKey('alert-${a.id}'),
                                direction: DismissDirection.endToStart,
                                onDismissed: (_) =>
                                    _resolveWithUndo(context, provider, a),
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 16),
                                  decoration: BoxDecoration(
                                    color: AppColors.success,
                                    borderRadius: BorderRadius.circular(
                                        AppSpacing.cardRadius),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Resolve',
                                        style: TextStyle(
                                          color: AppColors.onPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(width: 6),
                                      Icon(Icons.check_rounded,
                                          color: AppColors.onPrimary),
                                    ],
                                  ),
                                ),
                                child: _AlertCard(
                                  alert: a,
                                  onTap: () => provider.markRead(a.id),
                                  onResolve: () =>
                                      _resolveWithUndo(context, provider, a),
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],

                          const SizedBox(height: 14),

                          // Earlier
                          Text('Earlier',
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 10),
                          if (earlier.isEmpty)
                            const _EmptyCard(
                              icon: Icons.history_rounded,
                              message: 'No earlier alerts recorded',
                            )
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyCard({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return BorderedCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        children: [
          Icon(icon, size: 26, color: AppColors.textTertiary),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center, style: AppFonts.caption),
        ],
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  final SecurityAlert alert;
  final VoidCallback? onTap;
  final VoidCallback? onResolve;

  const _AlertCard({
    required this.alert,
    this.onTap,
    this.onResolve,
  });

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

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isActive ? soft : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(
            color:
                isActive ? accent.withValues(alpha: 0.5) : AppColors.border,
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isActive
                    ? accent.withValues(alpha: 0.15)
                    : AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: accent),
            ),
            const SizedBox(width: 12),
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
                            color: isActive ? accent : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (isActive && !alert.isRead)
                        Container(
                          width: 8,
                          height: 8,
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
                    style: AppFonts.caption.copyWith(
                      color: isActive
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(alert.timestamp, style: AppFonts.monoSmall),
                      const Spacer(),
                      if (isActive && onResolve != null)
                        InkWell(
                          onTap: onResolve,
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                  color: accent.withValues(alpha: 0.4)),
                            ),
                            child: Text(
                              'Resolve',
                              style: AppFonts.caption.copyWith(
                                color: accent,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        )
                      else
                        Text(
                          isActive ? 'Active' : 'Resolved',
                          style: AppFonts.caption.copyWith(
                            color: isActive ? accent : AppColors.success,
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
    );
  }
}
