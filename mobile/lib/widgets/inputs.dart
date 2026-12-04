import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';

class NumericKeypad extends StatelessWidget {
  final ValueChanged<String> onDigit;
  final VoidCallback onClear;
  final VoidCallback onBackspace;

  const NumericKeypad({
    super.key,
    required this.onDigit,
    required this.onClear,
    required this.onBackspace,
  });

  static const _keys = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['clear', '0', 'back'],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final row in _keys)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                for (final k in row) ...[
                  Expanded(child: _Key(label: k, onTap: () => _handle(k))),
                  if (k != row.last) const SizedBox(width: 8),
                ],
              ],
            ),
          ),
      ],
    );
  }

  void _handle(String k) {
    if (k == 'clear') {
      onClear();
    } else if (k == 'back') {
      onBackspace();
    } else {
      onDigit(k);
    }
  }
}

class _Key extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _Key({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isAction = label == 'clear' || label == 'back';
    final child = switch (label) {
      'clear' => Text('Clear',
          style: AppFonts.caption.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          )),
      'back' => const Icon(Icons.backspace_outlined,
          size: 20, color: AppColors.textSecondary),
      _ => Text(label, style: AppFonts.monoLarge.copyWith(fontSize: 22)),
    };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
      child: Container(
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isAction ? AppColors.surfaceMuted : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
          border: Border.all(
            color: isAction ? AppColors.surfaceMuted : AppColors.border,
            width: 1,
          ),
        ),
        child: child,
      ),
    );
  }
}

class PinDots extends StatelessWidget {
  final int filled;
  final int length;

  const PinDots({super.key, required this.filled, this.length = 4});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < length; i++) ...[
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < filled ? AppColors.primary : Colors.transparent,
              border: Border.all(
                color: i < filled ? AppColors.primary : AppColors.borderStrong,
                width: 1.5,
              ),
            ),
          ),
          if (i < length - 1) const SizedBox(width: 12),
        ],
      ],
    );
  }
}

class BackHeader extends StatelessWidget {
  final String title;
  final String? badge;
  final Widget? trailing;
  final VoidCallback? onBack;

  const BackHeader({
    super.key,
    required this.title,
    this.badge,
    this.trailing,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenH,
        vertical: 12,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: onBack ?? () => Navigator.of(context).maybePop(),
            borderRadius: BorderRadius.circular(8),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.arrow_back_rounded,
                  size: 22, color: AppColors.textPrimary),
            ),
          ),
          const SizedBox(width: 8),
          Text(title, style: AppFonts.h3),
          if (badge != null) ...[
            const SizedBox(width: 8),
            StatusBadgePill(label: badge!),
          ],
          const Spacer(),
          ?trailing,
        ],
      ),
    );
  }
}

class StatusBadgePill extends StatelessWidget {
  final String label;

  const StatusBadgePill({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
      ),
      child: Text(
        label,
        style: AppFonts.monoSmall
            .copyWith(color: AppColors.onPrimary, fontWeight: FontWeight.w500),
      ),
    );
  }
}
