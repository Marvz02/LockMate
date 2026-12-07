import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';

/// Shared toast/snackbar helper for lightweight feedback.
void showToast(
  BuildContext context,
  String message, {
  bool error = false,
  bool success = false,
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Row(
        children: [
          if (success)
            const Icon(Icons.check_circle_rounded,
                size: 18, color: AppColors.success)
          else if (error)
            const Icon(Icons.error_outline_rounded,
                size: 18, color: AppColors.danger)
          else
            const Icon(Icons.info_outline_rounded,
                size: 18, color: AppColors.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(message, style: AppFonts.bodyMedium.copyWith(
              color: AppColors.textInverse,
              fontSize: 13,
            )),
          ),
        ],
      ),
    ),
  );
}
