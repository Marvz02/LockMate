import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../models/access_log_event.dart';
import '../../models/locker.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locker_provider.dart';
import '../../providers/logs_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/status_badge.dart';
import '../access_logs/access_logs_screen.dart';
import '../emergency/card_security_screen.dart';
import '../locker/pin_verification_screen.dart';
import '../notifications/notifications_screen.dart';

class DashboardScreen extends StatefulWidget {
  static const route = '/dashboard';

  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _tab = 0; // 0 Controls, 1 Access Logs

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final lockers = context.watch<LockerProvider>();
    final notifications = context.watch<NotificationsProvider>();
    final faculty = auth.faculty;
    final selected = lockers.selected;
    final openLocker = lockers.openLocker;

    return Scaffold(
      body: Column(
        children: [
          AppTopBar(
            rfidBadge: faculty?.rfidId ?? 'ID-8842',
            unreadCount: notifications.unreadActive,
            onBellTap: () => Navigator.of(context)
                .pushNamed(NotificationsScreen.route),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 390),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Greeting
                    Text(
                      faculty?.greetingName ?? 'Faculty',
                      style: AppFonts.h3,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${faculty?.department ?? ''} · ${lockers.lockers.length} Assigned Lockers'
                          .replaceFirst(' · ', ' · '),
                      style: AppFonts.caption,
                    ),
                    const SizedBox(height: 12),

                    // Open-door banner
                    if (openLocker != null && !lockers.bannerDismissed)
                      _OpenDoorBanner(
                        locker: openLocker,
                        onDismiss: lockers.dismissBanner,
                      ),

                    // Locker switcher pills
                    Row(
                      children: [
                        for (final l in lockers.lockers) ...[
                          Expanded(
                            child: _LockerPill(
                              locker: l,
                              selected: l.id == selected.id,
                              onTap: () => lockers.select(l.id),
                            ),
                          ),
                          if (l != lockers.lockers.last)
                            const SizedBox(width: 8),
                        ],
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Hero status card
                    _HeroLockerCard(locker: selected),
                    const SizedBox(height: 16),

                    // Segmented tabs
                    _SegmentedTabs(
                      left: 'Controls',
                      right: 'Access Logs',
                      index: _tab,
                      onChanged: (i) => setState(() => _tab = i),
                    ),
                    const SizedBox(height: 12),

                    if (_tab == 0)
                      _ActionGrid(onNavigate: (route) {
                        if (route == 'logs') {
                          setState(() {});
                          Navigator.of(context)
                              .pushNamed(AccessLogsScreen.route);
                        } else {
                          Navigator.of(context).pushNamed(route);
                        }
                      })
                    else
                      const _MiniLogList(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        current: AppNavTab.locker,
        onChanged: (tab) {
          switch (tab) {
            case AppNavTab.locker:
              break;
            case AppNavTab.logs:
              Navigator.of(context).pushNamed(AccessLogsScreen.route);
              break;
            case AppNavTab.cardHelp:
              Navigator.of(context).pushNamed(CardSecurityScreen.route);
              break;
          }
        },
      ),
    );
  }
}

class _OpenDoorBanner extends StatelessWidget {
  final Locker locker;
  final VoidCallback onDismiss;

  const _OpenDoorBanner({required this.locker, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.warning, width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.sensors_rounded,
              size: 18, color: AppColors.warning),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Locker ${locker.id} left open · Door sensor active for ${locker.openAlertLabel}',
              style: AppFonts.caption.copyWith(
                color: AppColors.warning,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          InkWell(
            onTap: onDismiss,
            borderRadius: BorderRadius.circular(6),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child:
                  Icon(Icons.close_rounded, size: 16, color: AppColors.warning),
            ),
          ),
        ],
      ),
    );
  }
}

class _LockerPill extends StatelessWidget {
  final Locker locker;
  final bool selected;
  final VoidCallback onTap;

  const _LockerPill({
    required this.locker,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isOpen = locker.isOpen;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : isOpen
                    ? AppColors.warning
                    : AppColors.border,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isOpen) ...[
              const Icon(Icons.error_outline_rounded,
                  size: 14, color: AppColors.warning),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                '${locker.id} ${isOpen ? "Open" : (locker.isPrimary ? "Primary" : "Locked")}',
                overflow: TextOverflow.ellipsis,
                style: AppFonts.caption.copyWith(
                  color: selected
                      ? AppColors.onPrimary
                      : isOpen
                          ? AppColors.warning
                          : AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroLockerCard extends StatelessWidget {
  final Locker locker;

  const _HeroLockerCard({required this.locker});

  @override
  Widget build(BuildContext context) {
    final isOpen = locker.isOpen;
    final isUnlocked = !locker.isLocked;

    return BorderedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(locker.id, style: AppFonts.h2),
                    const SizedBox(height: 2),
                    Text(locker.location, style: AppFonts.caption),
                  ],
                ),
              ),
              StatusBadge(
                label: isOpen
                    ? 'Door Open'
                    : isUnlocked
                        ? 'Unlocked'
                        : 'Locked & Closed',
                tone: isOpen
                    ? BadgeTone.warning
                    : isUnlocked
                        ? BadgeTone.primary
                        : BadgeTone.success,
                icon: isOpen
                    ? Icons.door_front_door_outlined
                    : isUnlocked
                        ? Icons.lock_open_rounded
                        : Icons.lock_rounded,
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 12),
          _InfoRow(
            label: 'Door Sensor',
            value: isOpen ? 'Magnetic Open' : 'Magnetic Closed',
            mono: false,
            danger: isOpen,
          ),
          const SizedBox(height: 8),
          _InfoRow(
            label: 'Last Access',
            value: locker.lastAccess,
            mono: true,
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: isUnlocked ? 'Lock Locker' : 'Unlock with PIN',
            icon: isUnlocked
                ? Icons.lock_rounded
                : Icons.pin_rounded,
            onPressed: () {
              if (isUnlocked) {
                context.read<LockerProvider>().lockSelected();
              } else {
                Navigator.of(context).pushNamed(PinVerificationScreen.route);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool mono;
  final bool danger;

  const _InfoRow({
    required this.label,
    required this.value,
    this.mono = false,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: AppFonts.caption),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: mono
                ? AppFonts.monoSmall.copyWith(
                    color: danger ? AppColors.danger : AppColors.textPrimary,
                  )
                  : AppFonts.bodyMedium.copyWith(
                      color: danger ? AppColors.danger : AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                  ),
          ),
        ),
      ],
    );
  }
}

class _SegmentedTabs extends StatelessWidget {
  final String left;
  final String right;
  final int index;
  final ValueChanged<int> onChanged;

  const _SegmentedTabs({
    required this.left,
    required this.right,
    required this.index,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Row(
        children: [
          _Seg(
            label: left,
            active: index == 0,
            onTap: () => onChanged(0),
          ),
          _Seg(
            label: right,
            active: index == 1,
            onTap: () => onChanged(1),
          ),
        ],
      ),
    );
  }
}

class _Seg extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _Seg({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
            border: active
                ? Border.all(color: AppColors.border, width: 1)
                : null,
          ),
          child: Text(
            label,
            style: AppFonts.caption.copyWith(
              color: active ? AppColors.textPrimary : AppColors.textSecondary,
              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionGrid extends StatelessWidget {
  final ValueChanged<String> onNavigate;

  const _ActionGrid({required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final actions = [
      (Icons.pin_outlined, 'PIN & RFID', '/pin'),
      (Icons.credit_card_off_outlined, 'Lost RFID', '/card'),
      (Icons.emergency_outlined, 'Emergency', '/card'),
      (Icons.notifications_active_outlined, 'Door Alerts', '/notifications'),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.7,
      children: [
        for (final (icon, label, route) in actions)
          InkWell(
            onTap: () => onNavigate(route),
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(icon, size: 18, color: AppColors.primary),
                  ),
                  Text(label, style: AppFonts.title.copyWith(fontSize: 13)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _MiniLogList extends StatelessWidget {
  const _MiniLogList();

  @override
  Widget build(BuildContext context) {
    final logs = context.watch<LogsProvider>();
    final events = logs.filtered.take(4).toList();

    if (events.isEmpty) {
      return const BorderedCard(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text('No events yet', style: AppFonts.caption),
          ),
        ),
      );
    }

    return BorderedCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final e in events) ...[
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  _LogIcon(type: e.type),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${e.lockerId} · ${e.title}',
                            style: AppFonts.caption
                                .copyWith(fontWeight: FontWeight.w600)),
                        Text(e.detail, style: AppFonts.caption),
                      ],
                    ),
                  ),
                  Text(e.timestamp, style: AppFonts.monoSmall),
                ],
              ),
            ),
            if (e != events.last) const Divider(height: 1),
          ],
        ],
      ),
    );
  }
}

class _LogIcon extends StatelessWidget {
  final LogEventType type;

  const _LogIcon({required this.type});

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (type) {
      LogEventType.unlocked => (Icons.lock_open_rounded, AppColors.success),
      LogEventType.doorAlert =>
        (Icons.sensors_rounded, AppColors.warning),
      LogEventType.denied => (Icons.gpp_maybe_outlined, AppColors.danger),
    };
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 16, color: color),
    );
  }
}
