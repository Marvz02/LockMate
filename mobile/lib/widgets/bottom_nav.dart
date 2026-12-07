import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';

enum AppNavTab { home, lockers, pin, alerts, account }

extension AppNavTabX on AppNavTab {
  int get index => switch (this) {
        AppNavTab.home => 0,
        AppNavTab.lockers => 1,
        AppNavTab.pin => 2,
        AppNavTab.alerts => 3,
        AppNavTab.account => 4,
      };

  static AppNavTab fromIndex(int i) => switch (i) {
        1 => AppNavTab.lockers,
        2 => AppNavTab.pin,
        3 => AppNavTab.alerts,
        4 => AppNavTab.account,
        _ => AppNavTab.home,
      };
}

class AppBottomNav extends StatelessWidget {
  final AppNavTab current;
  final ValueChanged<AppNavTab> onChanged;
  final int unreadAlerts;

  const AppBottomNav({
    super.key,
    required this.current,
    required this.onChanged,
    this.unreadAlerts = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              _NavItem(
                key: const ValueKey('nav-home'),
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: 'Home',
                active: current == AppNavTab.home,
                onTap: () => onChanged(AppNavTab.home),
              ),
              _NavItem(
                key: const ValueKey('nav-lockers'),
                icon: Icons.lock_outline_rounded,
                activeIcon: Icons.lock_rounded,
                label: 'Lockers',
                active: current == AppNavTab.lockers,
                onTap: () => onChanged(AppNavTab.lockers),
              ),
              _NavItem(
                key: const ValueKey('nav-pin'),
                icon: Icons.pin_outlined,
                activeIcon: Icons.pin_rounded,
                label: 'PIN',
                active: current == AppNavTab.pin,
                onTap: () => onChanged(AppNavTab.pin),
              ),
              _NavItem(
                key: const ValueKey('nav-alerts'),
                icon: Icons.notifications_none_rounded,
                activeIcon: Icons.notifications_rounded,
                label: 'Alerts',
                badgeCount: unreadAlerts,
                active: current == AppNavTab.alerts,
                onTap: () => onChanged(AppNavTab.alerts),
              ),
              _NavItem(
                key: const ValueKey('nav-account'),
                icon: Icons.person_outline_rounded,
                activeIcon: Icons.person_rounded,
                label: 'Account',
                active: current == AppNavTab.account,
                onTap: () => onChanged(AppNavTab.account),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool active;
  final int badgeCount;
  final VoidCallback onTap;

  const _NavItem({
    super.key,
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.active,
    this.badgeCount = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : AppColors.textTertiary;
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        label: badgeCount > 0 ? '$label, $badgeCount unread' : label,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: active ? AppColors.primarySoft : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(active ? activeIcon : icon, size: 22, color: color),
                    if (badgeCount > 0)
                      Positioned(
                        top: -3,
                        right: -6,
                        child: Container(
                          constraints:
                              const BoxConstraints(minWidth: 15, minHeight: 15),
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.bellDot,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                                color: AppColors.surface, width: 1.5),
                          ),
                          child: Text(
                            badgeCount > 9 ? '9+' : '$badgeCount',
                            style: const TextStyle(
                              color: AppColors.onPrimary,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              height: 1.0,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: AppFonts.caption.copyWith(
                  color: color,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
