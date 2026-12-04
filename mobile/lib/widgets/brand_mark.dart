import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';

class BrandMark extends StatelessWidget {
  final bool showSubtitle;
  final double iconSize;
  final VoidCallback? onTap;

  const BrandMark({
    super.key,
    this.showSubtitle = true,
    this.iconSize = 28,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: iconSize,
          height: iconSize,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(Icons.lock_rounded, size: iconSize * 0.55, color: AppColors.onPrimary),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('LockMate', style: AppFonts.h3),
              if (showSubtitle)
                const Text(
                  'SMCTI Smart Faculty Locker System',
                  style: AppFonts.caption,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ],
    );
    if (onTap == null) return row;
    return GestureDetector(onTap: onTap, child: row);
  }
}
