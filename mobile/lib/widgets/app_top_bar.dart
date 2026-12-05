import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String? rfidBadge;
  final bool rfidActive;
  final int unreadCount;
  final VoidCallback? onBellTap;
  final VoidCallback? onRfidTap;
  final List<Widget> actions;
  final Widget? leading;

  const AppTopBar({
    super.key,
    this.rfidBadge,
    this.rfidActive = true,
    this.unreadCount = 0,
    this.onBellTap,
    this.onRfidTap,
    this.actions = const [],
    this.leading,
  });

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final badgeBg = rfidActive ? AppColors.successSoft : AppColors.dangerSoft;
    final badgeColor = rfidActive ? AppColors.success : AppColors.danger;

    return Container(
      height: 60 + topInset,
      padding: EdgeInsets.only(
        top: topInset,
        left: AppSpacing.screenH,
        right: AppSpacing.screenH,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: Row(
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: AppSpacing.sm),
          ] else ...[
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.lock_rounded,
                  size: 16, color: AppColors.onPrimary),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text('LockMate', style: AppFonts.h3.copyWith(fontSize: 16)),
          ],
          const Spacer(),
          if (rfidBadge != null) ...[
            InkWell(
              onTap: onRfidTap,
              borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
                  border: Border.all(
                      color: badgeColor.withValues(alpha: 0.4), width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      rfidActive
                          ? Icons.nfc_rounded
                          : Icons.credit_card_off_outlined,
                      size: 13,
                      color: badgeColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      rfidActive ? rfidBadge! : '$rfidBadge · Off',
                      style: AppFonts.monoSmall.copyWith(
                        color: badgeColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
          ...actions,
          _BellButton(count: unreadCount, onTap: onBellTap),
        ],
      ),
    );
  }
}

class _BellButton extends StatelessWidget {
  final int count;
  final VoidCallback? onTap;

  const _BellButton({required this.count, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: count > 0
          ? 'Security notifications, $count unread'
          : 'Security notifications',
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
