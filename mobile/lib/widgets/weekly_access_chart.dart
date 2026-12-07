import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';

/// Compact 7-day interactive access bar chart drawn with [CustomPaint].
class WeeklyAccessChart extends StatefulWidget {
  final List<int> values;
  final List<String> labels;

  const WeeklyAccessChart({
    super.key,
    required this.values,
    required this.labels,
  });

  @override
  State<WeeklyAccessChart> createState() => _WeeklyAccessChartState();
}

class _WeeklyAccessChartState extends State<WeeklyAccessChart> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex =
        widget.values.isEmpty ? 0 : widget.values.length - 1;
  }

  @override
  Widget build(BuildContext context) {
    final max = widget.values.fold<int>(1, (m, v) => v > m ? v : m);
    final selectedLabel = _selectedIndex < widget.labels.length
        ? widget.labels[_selectedIndex]
        : '';
    final selectedVal = _selectedIndex < widget.values.length
        ? widget.values[_selectedIndex]
        : 0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.values.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
                  ),
                  child: Text(
                    '$selectedLabel · $selectedVal event${selectedVal == 1 ? '' : 's'}',
                    style: AppFonts.monoSmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  'Tap a day',
                  style: AppFonts.caption.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
        SizedBox(
          height: 92,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < widget.values.length; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _selectedIndex = i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: CustomPaint(
                        painter: _SingleBarPainter(
                          value: widget.values[i],
                          max: max,
                          selected: i == _selectedIndex,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            for (var i = 0; i < widget.labels.length; i++)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _selectedIndex = i),
                  child: Center(
                    child: Text(
                      widget.labels[i],
                      style: AppFonts.monoSmall.copyWith(
                        fontSize: 10,
                        color: i == _selectedIndex
                            ? AppColors.primary
                            : AppColors.textTertiary,
                        fontWeight: i == _selectedIndex
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _SingleBarPainter extends CustomPainter {
  final int value;
  final int max;
  final bool selected;

  _SingleBarPainter({
    required this.value,
    required this.max,
    required this.selected,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const radius = Radius.circular(6);
    final fraction = value / max;
    final barHeight =
        (size.height - 8) * (fraction < 0.08 ? 0.08 : fraction);
    final rect = Rect.fromLTWH(
      0,
      size.height - 4 - barHeight,
      size.width,
      barHeight,
    );

    final track = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 4, size.width, size.height - 8),
      radius,
    );
    canvas.drawRRect(track, Paint()..color = AppColors.surfaceMuted);

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: selected
            ? [AppColors.primaryHover, AppColors.primary]
            : [AppColors.navyLight.withValues(alpha: 0.75), AppColors.primary.withValues(alpha: 0.55)],
      ).createShader(rect);

    canvas.drawRRect(RRect.fromRectAndRadius(rect, radius), paint);
  }

  @override
  bool shouldRepaint(_SingleBarPainter oldDelegate) =>
      oldDelegate.value != value ||
      oldDelegate.max != max ||
      oldDelegate.selected != selected;
}
