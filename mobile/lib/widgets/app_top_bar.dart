import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String? rfidBadge;
  final int unreadCount;
  final VoidCallback? onBellTap;
  final List<Widget> actions;
  final Widget? leading;

  const AppTopBar({
    super.key,
    this.rfidBadge,
    this.unreadCount = 0,
    this.onBellTap,
    this.actions = const [],
    this.leading,
  });

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;

    return Container(
      height: 60 + topInset,
      padding: EdgeInsets.only(
        top: topInset,
        left: AppSpacing.screenH,
        right: AppSpacing.screenH,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: Row(
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: AppSpacing.sm),
          ] else ...[
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(Icons.lock_rounded,
                  size: 15, color: AppColors.onPrimary),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text('LockMate', style: AppFonts.h3.copyWith(fontSize: 16)),
          ],
          const Spacer(),
          if (rfidBadge != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.successSoft,
                borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
                border: Border.all(color: AppColors.success, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.nfc_rounded, size: 12, color: AppColors.success),
                  const SizedBox(width: 4),
                  Text(
                    rfidBadge!,
                    style: AppFonts.monoSmall
                        .copyWith(color: AppColors.success, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(Icons.notifications_none_rounded,
                size: 22, color: AppColors.textPrimary),
            if (count > 0)
              Positioned(
                top: -1,
                right: -1,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.bellDot,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
