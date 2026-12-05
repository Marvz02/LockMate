import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import '../features/locker/report_problem_screen.dart';
import '../models/access_log_event.dart';
import 'buttons.dart';

void showLogDetailSheet(BuildContext context, AccessLogEvent event) {
  final (icon, color, bg, statusLabel) = switch (event.type) {
    LogEventType.unlocked => (
        Icons.lock_open_rounded,
        AppColors.success,
        AppColors.successSoft,
        'Authorized Access',
      ),
    LogEventType.doorAlert => (
        Icons.sensors_rounded,
        AppColors.warning,
        AppColors.warningSoft,
        'Door Sensor Event',
      ),
    LogEventType.denied => (
        Icons.gpp_maybe_outlined,
        AppColors.danger,
        AppColors.dangerSoft,
        'Access Denied',
      ),
  };

  showModalBottomSheet<void>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 22, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(event.title, style: AppFonts.h3),
                      Text(
                        statusLabel,
                        style: AppFonts.caption.copyWith(
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _DetailRow(label: 'Locker ID', value: event.lockerId),
                  const Divider(height: 18),
                  _DetailRow(label: 'Method / Sensor', value: event.detail),
                  const Divider(height: 18),
                  _DetailRow(
                    label: 'Timestamp',
                    value: '${event.dayGroup} · ${event.timestamp}',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (event.type == LogEventType.denied ||
                event.type == LogEventType.doorAlert)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OutlinedAppButton(
                  label: 'Report Issue with ${event.lockerId}',
                  icon: Icons.build_outlined,
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    Navigator.of(context).pushNamed(ReportProblemScreen.route);
                  },
                ),
              ),
            PrimaryButton(
              label: 'Close',
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      ),
    ),
  );
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: AppFonts.caption),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppFonts.monoSmall.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
