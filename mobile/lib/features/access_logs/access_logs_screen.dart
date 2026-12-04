import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/access_log_event.dart';
import '../../providers/logs_provider.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/bottom_nav.dart';
import '../dashboard/dashboard_screen.dart';
import '../emergency/card_security_screen.dart';

class AccessLogsScreen extends StatelessWidget {
  static const route = '/logs';

  const AccessLogsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final logs = context.watch<LogsProvider>();
    final groups = logs.dayGroups;

    return Scaffold(
      body: Column(
        children: [
          const AppTopBar(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 390),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('Access Logs',
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Text(
                            '${logs.total} events',
                            style: AppFonts.caption,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Filter chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _FilterChip(
                            label: 'All Events',
                            selected: logs.filter == LogFilter.all,
                            onTap: () => logs.setFilter(LogFilter.all),
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'Unlocked',
                            selected: logs.filter == LogFilter.unlocked,
                            onTap: () => logs.setFilter(LogFilter.unlocked),
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'Door Alerts',
                            selected: logs.filter == LogFilter.doorAlerts,
                            onTap: () =>
                                logs.setFilter(LogFilter.doorAlerts),
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'Denied',
                            selected: logs.filter == LogFilter.denied,
                            onTap: () => logs.setFilter(LogFilter.denied),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    if (groups.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(24),
                        alignment: Alignment.center,
                        child: Text('No events match this filter',
                            style: AppFonts.caption),
                      ),

                    for (final group in groups) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8, top: 4),
                        child: Text(group, style: AppFonts.label),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            for (final e in logs.forGroup(group)) ...[
                              _LogRow(event: e),
                              if (e != logs.forGroup(group).last)
                                const Divider(height: 1),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        current: AppNavTab.logs,
        onChanged: (tab) {
          switch (tab) {
            case AppNavTab.locker:
              Navigator.of(context).pushNamedAndRemoveUntil(
                  DashboardScreen.route, (r) => false);
              break;
            case AppNavTab.logs:
              break;
            case AppNavTab.cardHelp:
              Navigator.of(context)
                  .pushNamed(CardSecurityScreen.route);
              break;
          }
        },
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: AppFonts.caption.copyWith(
            color: selected ? AppColors.onPrimary : AppColors.textSecondary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _LogRow extends StatelessWidget {
  final AccessLogEvent event;

  const _LogRow({required this.event});

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (event.type) {
      LogEventType.unlocked => (Icons.lock_open_rounded, AppColors.success),
      LogEventType.doorAlert => (Icons.sensors_rounded, AppColors.warning),
      LogEventType.denied => (Icons.gpp_maybe_outlined, AppColors.danger),
    };

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${event.lockerId} · ${event.title}',
                  style: AppFonts.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(event.detail, style: AppFonts.caption),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(event.timestamp, style: AppFonts.monoSmall),
        ],
      ),
    );
  }
}
