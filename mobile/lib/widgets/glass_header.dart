import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';

/// Translucent glassmorphic sticky header with backdrop blur.
class GlassHeader extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? leading;
  final Widget? badge;
  final List<Widget> actions;
  final bool showBrand;
  final bool navy;

  const GlassHeader({
    super.key,
    this.title,
    this.leading,
    this.badge,
    this.actions = const [],
    this.showBrand = false,
    this.navy = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final fg = navy ? AppColors.textInverse : AppColors.textPrimary;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          height: preferredSize.height + topInset,
          padding: EdgeInsets.only(
            top: topInset,
            left: AppSpacing.screenH,
            right: AppSpacing.screenH,
          ),
          decoration: BoxDecoration(
            color: navy ? AppColors.navy.withValues(alpha: 0.85) : AppColors.glassFill,
            border: Border(
              bottom: BorderSide(
                color: navy ? AppColors.glassBorder : AppColors.border,
                width: 1,
              ),
            ),
          ),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: AppSpacing.sm),
              ] else if (showBrand) ...[
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: navy ? AppColors.primary : AppColors.navy,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.lock_rounded,
                      size: 16,
                      color: navy ? AppColors.onPrimary : AppColors.textInverse),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              if (title != null)
                Expanded(
                  child: Text(title!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.h3
                          .copyWith(fontSize: 16, color: fg)),
                )
              else if (showBrand)
                Expanded(
                  child: Text('LockMate',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.h3
                          .copyWith(fontSize: 16, color: fg)),
                ),
              if (badge != null) ...[
                const SizedBox(width: AppSpacing.sm),
                FittedBox(fit: BoxFit.scaleDown, child: badge!),
              ],
              if (actions.isNotEmpty) ...[
                const SizedBox(width: AppSpacing.sm),
                ...actions,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
