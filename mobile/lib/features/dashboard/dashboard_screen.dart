import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../models/access_log_event.dart';
import '../../models/locker.dart';
import '../../models/security_alert.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locker_provider.dart';
import '../../providers/logs_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../services/mock_data.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/glass_header.dart';
import '../../widgets/log_detail_sheet.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/toast.dart';
import '../../widgets/weekly_access_chart.dart';
import '../access_logs/access_logs_screen.dart';
import '../emergency/card_security_screen.dart';
import '../shell/shell_controller.dart';

class DashboardScreen extends StatelessWidget {
  static const route = '/dashboard';

  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final lockers = context.watch<LockerProvider>();
    final notifications = context.watch<NotificationsProvider>();
    final logs = context.watch<LogsProvider>();
    final faculty = auth.faculty;
    final selected = lockers.selected;
    final openLocker = lockers.openLocker;
    final activeAlert = notifications.active.isNotEmpty
        ? notifications.active.first
        : null;
    final recent = logs.filtered.take(4).toList();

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
                showToast(context, 'Locker status synced');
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
                      // Welcome
                      Text(
                        'Welcome back,',
                        style: AppFonts.bodyText.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        faculty?.greetingName ?? 'Faculty',
                        style: AppFonts.h1,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Hero locker card with one-tap unlock/lock
                      _HeroLockerCard(
                        locker: selected,
                        onToggle: () => _toggleLock(context),
                        onUsePin: () => context
                            .read<ShellController>()
                            .goTo(AppNavTab.pin),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Open-door banner
                      if (openLocker != null && !lockers.bannerDismissed) ...[
                        _OpenDoorBanner(
                          locker: openLocker,
                          onView: () {
                            lockers.select(openLocker.id);
                            context
                                .read<ShellController>()
                                .goTo(AppNavTab.lockers);
                          },
                          onDismiss: lockers.dismissBanner,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],

                      // 3-column status summary
                      _StatusSummary(
                        available: lockers.availableCount,
                        occupied: lockers.occupiedCount,
                        locked: lockers.lockedCount,
                        onTapFilter: (filter) => context
                            .read<ShellController>()
                            .goToLockersWithFilter(filter),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // 7-day access chart
                      _SectionCard(
                        title: 'Access · Last 7 Days',
                        trailing: Text(
                          '${MockData.weeklyAccess.reduce((a, b) => a + b)} events',
                          style: AppFonts.monoSmall,
                        ),
                        child: WeeklyAccessChart(
                          values: MockData.weeklyAccess,
                          labels: MockData.weeklyLabels,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Active security alert
                      if (activeAlert != null) ...[
                        _ActiveAlertCard(
                          alert: activeAlert,
                          onTap: () => context
                              .read<ShellController>()
                              .goTo(AppNavTab.alerts),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],

                      // Recent activity
                      _SectionCard(
                        title: 'Recent Activity',
                        trailing: TextButton(
                          onPressed: () => Navigator.of(context)
                              .pushNamed(AccessLogsScreen.route),
                          child: Text(
                            'View All',
                            style: AppFonts.label.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        child: recent.isEmpty
                            ? Text('No recent activity', style: AppFonts.caption)
                            : Column(
                                children: [
                                  for (var i = 0; i < recent.length; i++) ...[
                                    _ActivityRow(event: recent[i]),
                                    if (i < recent.length - 1)
                                      const Divider(height: 1),
                                  ],
                                ],
                              ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Quick links
                      Row(
                        children: [
                          Expanded(
                            child: _QuickLink(
                              icon: Icons.credit_card_rounded,
                              label: 'RFID Card',
                              onTap: () => Navigator.of(context)
                                  .pushNamed(CardSecurityScreen.route),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: _QuickLink(
                              icon: Icons.report_gmailerrorred_outlined,
                              label: 'Report Issue',
                              onTap: () => Navigator.of(context)
                                  .pushNamed('/report'),
                            ),
                          ),
                        ],
                      ),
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
              showBrand: true,
              actions: [
                _RfidPill(
                  badge: faculty?.rfidId ?? 'ID-8842',
                  active: lockers.cardActive,
                  onTap: () => Navigator.of(context)
                      .pushNamed(CardSecurityScreen.route),
                ),
                const SizedBox(width: AppSpacing.xs),
                _BellButton(
                  count: notifications.unreadActive,
                  onTap: () => context
                      .read<ShellController>()
                      .goTo(AppNavTab.alerts),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _toggleLock(BuildContext context) {
    final lockers = context.read<LockerProvider>();
    final logs = context.read<LogsProvider>();
    final faculty =
        context.read<AuthProvider>().faculty ?? MockData.faculty;
    final locker = lockers.selected;

    if (locker.isLocked) {
      lockers.unlockSelected(method: 'PIN');
      logs.addEvent(AccessLogEvent(
        id: 'e${DateTime.now().millisecondsSinceEpoch}',
        lockerId: locker.id,
        title: 'Locker Unlocked',
        detail: 'PIN · One-tap unlock',
        timestamp: lockers.currentTimeLabel,
        dayGroup: 'Today',
        type: LogEventType.unlocked,
        facultyName: faculty.fullName,
        method: LogMethod.pin,
      ));
      showToast(context, '${locker.id} unlocked successfully', success: true);
    } else {
      lockers.lockSelected();
      logs.addEvent(AccessLogEvent(
        id: 'e${DateTime.now().millisecondsSinceEpoch}',
        lockerId: locker.id,
        title: 'Locker Locked',
        detail: 'PIN · One-tap lock',
        timestamp: lockers.currentTimeLabel,
        dayGroup: 'Today',
        type: LogEventType.unlocked,
        facultyName: faculty.fullName,
        method: LogMethod.pin,
      ));
      showToast(context, '${locker.id} locked securely', success: true);
    }
  }
}

class _HeroLockerCard extends StatelessWidget {
  final Locker locker;
  final VoidCallback onToggle;
  final VoidCallback onUsePin;

  const _HeroLockerCard({
    required this.locker,
    required this.onToggle,
    required this.onUsePin,
  });

  @override
  Widget build(BuildContext context) {
    final isUnlocked = !locker.isLocked;
    final isOpen = locker.isOpen;

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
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
            right: -30,
            top: -30,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.08),
                  width: 18,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        isUnlocked
                            ? Icons.lock_open_rounded
                            : Icons.lock_rounded,
                        color: AppColors.textInverse,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your Assigned Locker',
                            style: AppFonts.caption
                                .copyWith(color: Colors.white70),
                          ),
                          Text(
                            locker.id,
                            style: AppFonts.monoLarge.copyWith(
                              color: AppColors.textInverse,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(
                      label: isOpen
                          ? 'Door Ajar'
                          : isUnlocked
                              ? 'Unlocked'
                              : 'Locked',
                      tone: isOpen
                          ? BadgeTone.warning
                          : isUnlocked
                              ? BadgeTone.success
                              : BadgeTone.primary,
                      icon: isOpen
                          ? Icons.sensors_rounded
                          : isUnlocked
                              ? Icons.lock_open_rounded
                              : Icons.lock_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined,
                        size: 14, color: Colors.white70),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${locker.location} · Last ${locker.lastAccess}',
                        style: AppFonts.bodyText.copyWith(color: Colors.white70),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: ElevatedButton(
                          onPressed: onToggle,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isUnlocked
                                ? AppColors.textInverse
                                : AppColors.primary,
                            foregroundColor:
                                isUnlocked ? AppColors.navy : AppColors.onPrimary,
                            elevation: 0,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isUnlocked
                                    ? Icons.lock_rounded
                                    : Icons.lock_open_rounded,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(isUnlocked ? 'Lock Locker' : 'Unlock'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: onUsePin,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white70,
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 32),
                    ),
                    child: Text(
                      isUnlocked
                          ? 'Verify with 6-digit PIN instead →'
                          : 'Unlock with 6-digit PIN →',
                      style: AppFonts.caption.copyWith(color: Colors.white70),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusSummary extends StatelessWidget {
  final int available;
  final int occupied;
  final int locked;
  final ValueChanged<LockerTabFilter> onTapFilter;

  const _StatusSummary({
    required this.available,
    required this.occupied,
    required this.locked,
    required this.onTapFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryTile(
            label: 'Available',
            value: available,
            color: AppColors.success,
            bg: AppColors.successSoft,
            icon: Icons.check_circle_outline_rounded,
            onTap: () => onTapFilter(LockerTabFilter.available),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _SummaryTile(
            label: 'Occupied',
            value: occupied,
            color: AppColors.sky,
            bg: AppColors.skySoft,
            icon: Icons.person_outline_rounded,
            onTap: () => onTapFilter(LockerTabFilter.occupied),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _SummaryTile(
            label: 'Locked',
            value: locked,
            color: AppColors.navy,
            bg: AppColors.surfaceMuted,
            icon: Icons.lock_outline_rounded,
            onTap: () => onTapFilter(LockerTabFilter.locked),
          ),
        ),
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final Color bg;
  final IconData icon;
  final VoidCallback onTap;

  const _SummaryTile({
    required this.label,
    required this.value,
    required this.color,
    required this.bg,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        child: Container(
          padding:
              const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            border: Border.all(color: AppColors.border, width: 1),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A0F1B33),
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 17, color: color),
              ),
              const SizedBox(height: 6),
              Text(
                '$value',
                style: AppFonts.monoLarge.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
              Text(
                label,
                style: AppFonts.caption.copyWith(fontSize: 11),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.border, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0F1B33),
            blurRadius: 12,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.title),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppSpacing.sm),
                trailing!,
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _ActiveAlertCard extends StatelessWidget {
  final SecurityAlert alert;
  final VoidCallback onTap;

  const _ActiveAlertCard({required this.alert, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tone = switch (alert.severity) {
      AlertSeverity.danger => (AppColors.danger, AppColors.dangerSoft),
      AlertSeverity.warning => (AppColors.warning, AppColors.warningSoft),
      AlertSeverity.info => (AppColors.primary, AppColors.primarySoft),
    };
    final (fg, bg) = tone;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            border: Border.all(color: fg.withValues(alpha: 0.4), width: 1),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  alert.severity == AlertSeverity.danger
                      ? Icons.gpp_maybe_outlined
                      : Icons.warning_amber_rounded,
                  size: 20,
                  color: fg,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Active Security Alert', style: AppFonts.label
                        .copyWith(color: fg, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(
                      alert.title,
                      style: AppFonts.title.copyWith(fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      alert.detail,
                      style: AppFonts.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Icon(Icons.chevron_right_rounded,
                  size: 20, color: AppColors.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final AccessLogEvent event;

  const _ActivityRow({required this.event});

  @override
  Widget build(BuildContext context) {
    final status = event.status;
    final (icon, color) = switch (status) {
      LogStatus.success => (Icons.check_rounded, AppColors.success),
      LogStatus.alert => (Icons.warning_amber_rounded, AppColors.warning),
      LogStatus.blocked => (Icons.block_rounded, AppColors.danger),
    };
    final label = switch (status) {
      LogStatus.success => 'Success',
      LogStatus.alert => 'Alert',
      LogStatus.blocked => 'Blocked',
    };
    final tone = switch (status) {
      LogStatus.success => BadgeTone.success,
      LogStatus.alert => BadgeTone.warning,
      LogStatus.blocked => BadgeTone.danger,
    };

    return InkWell(
      onTap: () => showLogDetailSheet(context, event),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 16, color: color),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${event.lockerId} · ${event.title}',
                    style: AppFonts.bodyText.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${event.methodLabel} · ${event.facultyName}',
                    style: AppFonts.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(event.timestamp, style: AppFonts.monoSmall),
                const SizedBox(height: 4),
                StatusBadge(label: label, tone: tone),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickLink extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Flexible(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.label.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    )),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OpenDoorBanner extends StatelessWidget {
  final Locker locker;
  final VoidCallback onView;
  final VoidCallback onDismiss;

  const _OpenDoorBanner({
    required this.locker,
    required this.onView,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(
            color: AppColors.warning.withValues(alpha: 0.6), width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.sensors_rounded,
              size: 18, color: AppColors.warning),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${locker.id} left open · ${locker.openAlertLabel}',
              style: AppFonts.caption.copyWith(
                color: const Color(0xFF92400E),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: onView,
            child: Text(
              'View',
              style: AppFonts.caption.copyWith(
                color: AppColors.warning,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            onPressed: onDismiss,
            icon: const Icon(Icons.close_rounded,
                size: 16, color: AppColors.warning),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class _RfidPill extends StatelessWidget {
  final String badge;
  final bool active;
  final VoidCallback onTap;

  const _RfidPill({
    required this.badge,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = active ? AppColors.success : AppColors.danger;
    final bg = active ? AppColors.successSoft : AppColors.dangerSoft;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
          border: Border.all(color: fg.withValues(alpha: 0.4), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.nfc_rounded, size: 13, color: fg),
            const SizedBox(width: 4),
            Text(
              active ? badge : '$badge · Off',
              style: AppFonts.monoSmall
                  .copyWith(color: fg, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _BellButton extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _BellButton({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: count > 0 ? 'Security notifications, $count unread' : 'Security notifications',
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.notifications_none_rounded,
                  size: 22, color: AppColors.textPrimary),
              if (count > 0)
                Positioned(
                  top: 4,
                  right: 4,
                  child: Container(
                    constraints:
                        const BoxConstraints(minWidth: 16, minHeight: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.bellDot,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.surface, width: 1.5),
                    ),
                    child: Text(
                      count > 9 ? '9+' : '$count',
                      style: const TextStyle(
                        color: AppColors.onPrimary,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
