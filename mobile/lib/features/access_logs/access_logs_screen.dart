import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../models/access_log_event.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locker_provider.dart';
import '../../providers/logs_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/cards.dart';
import '../../widgets/log_detail_sheet.dart';
import '../dashboard/dashboard_screen.dart';
import '../emergency/card_security_screen.dart';
import '../notifications/notifications_screen.dart';

class AccessLogsScreen extends StatefulWidget {
  static const route = '/logs';

  const AccessLogsScreen({super.key});

  @override
  State<AccessLogsScreen> createState() => _AccessLogsScreenState();
}

class _AccessLogsScreenState extends State<AccessLogsScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = context.read<LogsProvider>().searchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final logs = context.watch<LogsProvider>();
    final lockers = context.watch<LockerProvider>();
    final groups = logs.dayGroups;
    final auth = context.watch<AuthProvider>();
    final notifications = context.watch<NotificationsProvider>();
    final isFiltered = logs.filter != LogFilter.all ||
        logs.lockerFilter != null ||
        logs.searchQuery.isNotEmpty;

    return Scaffold(
      body: Column(
        children: [
          AppTopBar(
            rfidBadge: auth.faculty?.rfidId ?? 'ID-8842',
            rfidActive: lockers.cardActive,
            unreadCount: notifications.unreadActive,
            onRfidTap: () => Navigator.of(context)
                .pushReplacementNamed(CardSecurityScreen.route),
            onBellTap: () =>
                Navigator.of(context).pushNamed(NotificationsScreen.route),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async {
                await Future<void>.delayed(const Duration(milliseconds: 350));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Access logs refreshed'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              child: Align(
                alignment: Alignment.topCenter,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Access Logs',
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium),
                                  const SizedBox(height: 2),
                                  Text(
                                    isFiltered
                                        ? '${logs.filtered.length} of ${logs.total} events'
                                        : '${logs.total} events',
                                    style: AppFonts.caption,
                                  ),
                                ],
                              ),
                            ),
                            if (isFiltered)
                              TextButton(
                                onPressed: () {
                                  _searchController.clear();
                                  logs.resetFilters();
                                },
                                child: const Text('Reset',
                                    style: TextStyle(fontSize: 12)),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Search bar
                        TextField(
                          controller: _searchController,
                          style: AppFonts.bodyMedium,
                          onChanged: logs.setSearchQuery,
                          decoration: InputDecoration(
                            hintText: 'Search by locker, method, or event…',
                            prefixIcon: const Icon(Icons.search_rounded,
                                size: 20, color: AppColors.textTertiary),
                            suffixIcon: logs.searchQuery.isNotEmpty
                                ? IconButton(
                                    tooltip: 'Clear search',
                                    onPressed: () {
                                      _searchController.clear();
                                      logs.setSearchQuery('');
                                    },
                                    icon: const Icon(Icons.close_rounded,
                                        size: 18,
                                        color: AppColors.textTertiary),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Event type filter chips
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _FilterChip(
                              label: 'All Events',
                              selected: logs.filter == LogFilter.all,
                              onTap: () => logs.setFilter(LogFilter.all),
                            ),
                            _FilterChip(
                              label: 'Unlocked',
                              selected: logs.filter == LogFilter.unlocked,
                              onTap: () => logs.setFilter(LogFilter.unlocked),
                            ),
                            _FilterChip(
                              label: 'Door Alerts',
                              selected: logs.filter == LogFilter.doorAlerts,
                              onTap: () => logs.setFilter(LogFilter.doorAlerts),
                            ),
                            _FilterChip(
                              label: 'Denied',
                              selected: logs.filter == LogFilter.denied,
                              onTap: () => logs.setFilter(LogFilter.denied),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Locker filter chips
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _FilterChip(
                              label: 'All Lockers',
                              selected: logs.lockerFilter == null,
                              onTap: () => logs.setLockerFilter(null),
                            ),
                            for (final l in lockers.lockers)
                              _FilterChip(
                                label: l.id,
                                selected: logs.lockerFilter == l.id,
                                onTap: () => logs.setLockerFilter(l.id),
                              ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        if (groups.isEmpty)
                          BorderedCard(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 28),
                            child: Column(
                              children: [
                                const Icon(Icons.search_off_rounded,
                                    size: 28, color: AppColors.textTertiary),
                                const SizedBox(height: 8),
                                Text('No events match this filter',
                                    style: AppFonts.bodyMedium.copyWith(
                                        color: AppColors.textSecondary)),
                                const SizedBox(height: 12),
                                TextButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    logs.resetFilters();
                                  },
                                  child: const Text('Reset filters'),
                                ),
                              ],
                            ),
                          ),

                        for (final group in groups) ...[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8, top: 4),
                            child: Text(group, style: AppFonts.label),
                          ),
                          BorderedCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                for (final e in logs.forGroup(group)) ...[
                                  _LogRow(
                                    event: e,
                                    onTap: () => showLogDetailSheet(context, e),
                                  ),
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
                  .pushReplacementNamed(CardSecurityScreen.route);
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
      borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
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
  final VoidCallback onTap;

  const _LogRow({required this.event, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (event.type) {
      LogEventType.unlocked => (Icons.lock_open_rounded, AppColors.success),
      LogEventType.doorAlert => (Icons.sensors_rounded, AppColors.warning),
      LogEventType.denied => (Icons.gpp_maybe_outlined, AppColors.danger),
    };

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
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
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded,
                size: 16, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}
