import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../models/security_alert.dart';
import '../../providers/notifications_provider.dart';
import '../../widgets/glass_header.dart';
import '../../widgets/toast.dart';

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
    final topInset = MediaQuery.of(context).padding.top;
    final headerHeight = 60 + topInset;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async {
                await Future<void>.delayed(const Duration(milliseconds: 350));
                if (!context.mounted) return;
                showToast(context, 'Alerts up to date');
              },
              child: Align(
                alignment: Alignment.topCenter,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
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
                      // Active Alerts
                      Row(
                        children: [
                          Text('Active Alerts', style: AppFonts.title),
                          const SizedBox(width: 8),
                          if (provider.unreadActive > 0)
                            _CountPill(count: provider.unreadActive),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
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
                          const SizedBox(height: AppSpacing.md),
                        ],

                      const SizedBox(height: AppSpacing.lg),

                      // Earlier
                      Text('Earlier', style: AppFonts.title),
                      const SizedBox(height: AppSpacing.md),
                      if (earlier.isEmpty)
                        const _EmptyCard(
                          icon: Icons.history_rounded,
                          message: 'No earlier alerts recorded',
                        )
                      else
                        for (final a in earlier) ...[
                          _AlertCard(alert: a),
                          const SizedBox(height: AppSpacing.md),
                        ],
                    ],
                  ),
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
              title: 'Security Notifications',
              actions: [
                TextButton(
                  onPressed: provider.unreadActive > 0
                      ? provider.markAllRead
                      : null,
                  child: const Text('Mark Read',
                      style: TextStyle(fontSize: 13)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  final int count;

  const _CountPill({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
      ),
      child: Text(
        '$count new',
        style: AppFonts.monoSmall
            .copyWith(color: AppColors.onPrimary, fontWeight: FontWeight.w600),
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.border, width: 1),
      ),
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

class _CategoryChip extends StatelessWidget {
  final AlertCategory category;

  const _CategoryChip({required this.category});

  (String, Color) get _data => switch (category) {
        AlertCategory.doorAjar => ('Door Ajar', AppColors.warning),
        AlertCategory.failedPin => ('Failed PIN', AppColors.danger),
        AlertCategory.firmware => ('Firmware', AppColors.primary),
        AlertCategory.rfidRenewal => ('RFID Renewal', AppColors.sky),
      };

  @override
  Widget build(BuildContext context) {
    final (label, color) = _data;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1),
      ),
      child: Text(
        label,
        style: AppFonts.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 10,
        ),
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
          AppColors.primary,
          AppColors.primarySoft,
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
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A0F1B33),
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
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
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _CategoryChip(category: alert.category),
                      const SizedBox(width: 6),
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
                  const SizedBox(height: 6),
                  Text(
                    alert.title,
                    style: AppFonts.bodyMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: isActive ? accent : AppColors.textPrimary,
                    ),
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
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        )
                      else
                        Text(
                          isActive ? 'Active' : 'Resolved',
                          style: AppFonts.caption.copyWith(
                            color:
                                isActive ? accent : AppColors.success,
                            fontWeight: FontWeight.w700,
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
