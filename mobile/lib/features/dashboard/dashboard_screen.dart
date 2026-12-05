import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../models/access_log_event.dart';
import '../../models/faculty.dart';
import '../../models/locker.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locker_provider.dart';
import '../../providers/logs_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/log_detail_sheet.dart';
import '../../widgets/status_badge.dart';
import '../access_logs/access_logs_screen.dart';
import '../emergency/card_security_screen.dart';
import '../locker/pin_verification_screen.dart';
import '../locker/report_problem_screen.dart';
import '../notifications/notifications_screen.dart';
import '../profile/profile_screen.dart';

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
            rfidActive: lockers.cardActive,
            unreadCount: notifications.unreadActive,
            onRfidTap: () =>
                Navigator.of(context).pushNamed(CardSecurityScreen.route),
            onBellTap: () =>
                Navigator.of(context).pushNamed(NotificationsScreen.route),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async {
                await Future<void>.delayed(const Duration(milliseconds: 350));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Locker status synced'),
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
                        // Faculty identity strip
                        _IdentityStrip(
                          faculty: faculty,
                          lockerCount: lockers.lockers.length,
                          onTap: () => Navigator.of(context)
                              .pushNamed(ProfileScreen.route),
                        ),
                        const SizedBox(height: 12),

                        // Open-door banner
                        if (openLocker != null && !lockers.bannerDismissed)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Dismissible(
                              key: const ValueKey('open-door-banner'),
                              direction: DismissDirection.endToStart,
                              onDismissed: (_) => lockers.dismissBanner(),
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 16),
                                decoration: BoxDecoration(
                                  color: AppColors.warning,
                                  borderRadius: BorderRadius.circular(
                                      AppSpacing.cardRadius),
                                ),
                                child: const Icon(Icons.close_rounded,
                                    color: AppColors.onPrimary),
                              ),
                              child: _OpenDoorBanner(
                                locker: openLocker,
                                isSelected: openLocker.id == selected.id,
                                onView: () => lockers.select(openLocker.id),
                                onDismiss: lockers.dismissBanner,
                              ),
                            ),
                          ),

                        // Hero status card (switcher integrated at top)
                        _HeroLockerCard(
                          locker: selected,
                          allLockers: lockers.lockers,
                          selectedId: selected.id,
                          onSelect: lockers.select,
                          controllerOnline: lockers.controllerOnline,
                          onToggleController: () {
                            lockers.toggleController();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  lockers.controllerOnline
                                      ? 'ESP32 controller connected'
                                      : 'Previewing ESP32 offline state',
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),

                        // Segmented tabs
                        _SegmentedTabs(
                          left: 'Quick Controls',
                          right: 'Recent Logs',
                          index: _tab,
                          onChanged: (i) => setState(() => _tab = i),
                        ),
                        const SizedBox(height: 12),

                        if (_tab == 0)
                          _ActionGrid(
                            unreadAlerts: notifications.unreadActive,
                            onNavigate: (route) {
                              if (route == 'logs') {
                                Navigator.of(context)
                                    .pushNamed(AccessLogsScreen.route);
                              } else {
                                Navigator.of(context).pushNamed(route);
                              }
                            },
                          )
                        else
                          const _MiniLogList(),
                      ],
                    ),
                  ),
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
  final bool isSelected;
  final VoidCallback onView;
  final VoidCallback onDismiss;

  const _OpenDoorBanner({
    required this.locker,
    required this.isSelected,
    required this.onView,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isSelected ? null : onView,
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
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
                '${locker.id} left open · Sensor active for ${locker.openAlertLabel}',
                style: AppFonts.caption.copyWith(
                  color: const Color(0xFF92400E),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (!isSelected)
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  'View',
                  style: AppFonts.caption.copyWith(
                    color: AppColors.warning,
                    fontWeight: FontWeight.w700,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            InkWell(
              onTap: onDismiss,
              borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
              child: const SizedBox(
                width: 32,
                height: 32,
                child: Icon(Icons.close_rounded,
                    size: 16, color: AppColors.warning),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IdentityStrip extends StatelessWidget {
  final Faculty? faculty;
  final int lockerCount;
  final VoidCallback onTap;

  const _IdentityStrip({
    required this.faculty,
    required this.lockerCount,
    required this.onTap,
  });

  String get _shortDepartment =>
      (faculty?.department ?? '').replaceAll(' School Department', ' Dept');

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(color: AppColors.border, width: 1),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A0F172A),
              blurRadius: 12,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(19),
              ),
              child: Text(
                faculty?.initials ?? 'FM',
                style: AppFonts.caption.copyWith(
                  color: AppColors.onPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    faculty?.fullName ?? 'Faculty',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.title.copyWith(fontSize: 14),
                  ),
                  Text(
                    '$_shortDepartment · $lockerCount Assigned Lockers',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.caption,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Profile',
                    style: AppFonts.caption.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(Icons.chevron_right_rounded,
                      size: 16, color: AppColors.textSecondary),
                ],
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
  final List<Locker> allLockers;
  final String selectedId;
  final ValueChanged<String> onSelect;
  final bool controllerOnline;
  final VoidCallback onToggleController;

  const _HeroLockerCard({
    required this.locker,
    required this.allLockers,
    required this.selectedId,
    required this.onSelect,
    required this.controllerOnline,
    required this.onToggleController,
  });

  @override
  Widget build(BuildContext context) {
    final isOpen = locker.isOpen;
    final isUnlocked = !locker.isLocked;

    return BorderedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Integrated locker switcher
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
              border: Border.all(color: AppColors.border, width: 1),
            ),
            child: Row(
              children: [
                for (final l in allLockers) ...[
                  Expanded(
                    child: _LockerSeg(
                      label: '${l.id} · ${l.isOpen ? "Open" : "Locked"}',
                      dotColor: l.isOpen
                          ? AppColors.warning
                          : (l.isLocked
                              ? AppColors.success
                              : AppColors.primary),
                      active: l.id == selectedId,
                      onTap: () => onSelect(l.id),
                    ),
                  ),
                  if (l != allLockers.last) const SizedBox(width: 4),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isOpen
                      ? AppColors.warningSoft
                      : (isUnlocked
                          ? AppColors.primarySoft
                          : AppColors.successSoft),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isOpen
                      ? Icons.door_front_door_outlined
                      : (isUnlocked
                          ? Icons.lock_open_rounded
                          : Icons.lock_rounded),
                  size: 22,
                  color: isOpen
                      ? AppColors.warning
                      : (isUnlocked ? AppColors.primary : AppColors.success),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(locker.id, style: AppFonts.h2),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 13, color: AppColors.textTertiary),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            locker.location,
                            style: AppFonts.caption,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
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
          if (isOpen) ...[
            const SizedBox(height: 8),
            _InfoRow(
              label: 'Open Duration',
              value: locker.openAlertLabel,
              mono: true,
              danger: true,
            ),
          ],
          const SizedBox(height: 8),
          _InfoRow(
            label: 'Last Access',
            value: locker.lastAccess,
            mono: true,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text('ESP32 Controller', style: AppFonts.caption),
              const Spacer(),
              _ControllerPill(
                online: controllerOnline,
                onToggle: onToggleController,
              ),
            ],
          ),
          if (!controllerOnline) ...[
            const SizedBox(height: 12),
            _OfflineNotice(
              onEmergencyAccess: () =>
                  Navigator.of(context).pushNamed(CardSecurityScreen.route),
            ),
          ],
          const SizedBox(height: 16),
          PrimaryButton(
            label: isUnlocked ? 'Lock Locker' : 'Unlock with PIN',
            icon: isUnlocked ? Icons.lock_rounded : Icons.pin_rounded,
            onPressed: () {
              if (isUnlocked) {
                final lockerProvider = context.read<LockerProvider>();
                final logsProvider = context.read<LogsProvider>();
                lockerProvider.lockSelected();
                logsProvider.addEvent(
                  AccessLogEvent(
                    id: 'e-${DateTime.now().millisecondsSinceEpoch}',
                    lockerId: locker.id,
                    title: 'Locker Locked',
                    detail: 'Mobile · Manual lock',
                    timestamp: lockerProvider.currentTimeLabel,
                    dayGroup: 'Today',
                    type: LogEventType.unlocked,
                  ),
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${locker.id} locked and secured')),
                );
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

class _LockerSeg extends StatelessWidget {
  final String label;
  final Color dotColor;
  final bool active;
  final VoidCallback onTap;

  const _LockerSeg({
    required this.label,
    required this.dotColor,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSpacing.buttonRadius - 2);
    return InkWell(
      onTap: onTap,
      borderRadius: radius,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.transparent,
          borderRadius: radius,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? AppColors.onPrimary : dotColor,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.caption.copyWith(
                  color: active ? AppColors.onPrimary : AppColors.textSecondary,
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

class _OfflineNotice extends StatelessWidget {
  final VoidCallback onEmergencyAccess;

  const _OfflineNotice({required this.onEmergencyAccess});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.dangerSoft,
        borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
        border: Border.all(
            color: AppColors.danger.withValues(alpha: 0.35), width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off_rounded,
              size: 16, color: AppColors.danger),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Controller unreachable. Use Emergency Access if needed.',
              style: AppFonts.caption.copyWith(
                color: AppColors.danger,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: onEmergencyAccess,
            borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Text(
                'Override',
                style: AppFonts.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ControllerPill extends StatelessWidget {
  final bool online;
  final VoidCallback onToggle;

  const _ControllerPill({required this.online, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSpacing.pillRadius);
    return InkWell(
      onTap: onToggle,
      borderRadius: radius,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: online ? AppColors.successSoft : AppColors.surfaceMuted,
          borderRadius: radius,
          border: Border.all(
            color: online
                ? AppColors.success.withValues(alpha: 0.35)
                : AppColors.border,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: online ? AppColors.success : AppColors.textTertiary,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              online ? 'Online' : 'Offline',
              style: AppFonts.caption.copyWith(
                color: online ? AppColors.success : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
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
                    fontWeight: FontWeight.w500,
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
      padding: const EdgeInsets.all(4),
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
          const SizedBox(width: 4),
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
        borderRadius: BorderRadius.circular(AppSpacing.buttonRadius - 3),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSpacing.buttonRadius - 3),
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
  final int unreadAlerts;
  final ValueChanged<String> onNavigate;

  const _ActionGrid({
    required this.unreadAlerts,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final actions = [
      (
        Icons.pin_outlined,
        'PIN & RFID',
        'Verify & unlock',
        PinVerificationScreen.route,
        AppColors.primary,
        AppColors.primarySoft,
        0,
      ),
      (
        Icons.credit_card_off_outlined,
        'Card & Security',
        'Lost ID & override',
        CardSecurityScreen.route,
        AppColors.cardDark,
        AppColors.surfaceMuted,
        0,
      ),
      (
        Icons.build_outlined,
        'Report Issue',
        'Locker maintenance',
        ReportProblemScreen.route,
        AppColors.warning,
        AppColors.warningSoft,
        0,
      ),
      (
        Icons.notifications_active_outlined,
        'Security Alerts',
        unreadAlerts > 0 ? '$unreadAlerts unread alerts' : 'All alerts read',
        NotificationsScreen.route,
        unreadAlerts > 0 ? AppColors.danger : AppColors.success,
        unreadAlerts > 0 ? AppColors.dangerSoft : AppColors.successSoft,
        unreadAlerts,
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.55,
      children: [
        for (final (icon, label, subtitle, route, iconColor, iconBg, badgeCount)
            in actions)
          InkWell(
            onTap: () => onNavigate(route),
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                border: Border.all(color: AppColors.border, width: 1),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A0F172A),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: iconBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(icon, size: 18, color: iconColor),
                      ),
                      const Spacer(),
                      if (badgeCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.danger,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '$badgeCount',
                            style: const TextStyle(
                              color: AppColors.onPrimary,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      else
                        const Icon(Icons.arrow_forward_ios_rounded,
                            size: 12, color: AppColors.textTertiary),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFonts.title.copyWith(fontSize: 13),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFonts.caption.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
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
            InkWell(
              onTap: () => showLogDetailSheet(context, e),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    _LogIcon(type: e.type),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${e.lockerId} · ${e.title}',
                            style: AppFonts.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          Text(e.detail, style: AppFonts.caption),
                        ],
                      ),
                    ),
                    Text(e.timestamp, style: AppFonts.monoSmall),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right_rounded,
                        size: 16, color: AppColors.textTertiary),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
          ],
          InkWell(
            onTap: () =>
                Navigator.of(context).pushNamed(AccessLogsScreen.route),
            borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(AppSpacing.cardRadius)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'View All Access Logs',
                    style: AppFonts.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_forward_rounded,
                      size: 14, color: AppColors.primary),
                ],
              ),
            ),
          ),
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
      LogEventType.doorAlert => (Icons.sensors_rounded, AppColors.warning),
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
