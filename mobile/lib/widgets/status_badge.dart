import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';

enum BadgeTone { success, warning, danger, neutral, primary }

class StatusBadge extends StatelessWidget {
  final String label;
  final BadgeTone tone;
  final IconData? icon;
  final bool filled;

  const StatusBadge({
    super.key,
    required this.label,
    this.tone = BadgeTone.neutral,
    this.icon,
    this.filled = true,
  });

  (Color bg, Color fg, Color border) get _colors {
    switch (tone) {
      case BadgeTone.success:
        return (AppColors.successSoft, AppColors.success, AppColors.success);
      case BadgeTone.warning:
        return (AppColors.warningSoft, AppColors.warning, AppColors.warning);
      case BadgeTone.danger:
        return (AppColors.dangerSoft, AppColors.danger, AppColors.danger);
      case BadgeTone.primary:
        return (AppColors.primary, AppColors.onPrimary, AppColors.primary);
      case BadgeTone.neutral:
        return (AppColors.surfaceMuted, AppColors.textSecondary, AppColors.border);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = _colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? bg : Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppFonts.caption.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
