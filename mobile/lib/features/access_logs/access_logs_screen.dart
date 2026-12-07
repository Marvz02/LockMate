import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../models/access_log_event.dart';
import '../../providers/locker_provider.dart';
import '../../providers/logs_provider.dart';
import '../../widgets/glass_header.dart';
import '../../widgets/log_detail_sheet.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/toast.dart';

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
    final isFiltered = logs.filter != LogFilter.all ||
        logs.lockerFilter != null ||
        logs.searchQuery.isNotEmpty;
    final topInset = MediaQuery.of(context).padding.top;
    final headerHeight = 60 + topInset;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async {
                await Future<void>.delayed(const Duration(milliseconds: 350));
                if (!context.mounted) return;
                showToast(context, 'Access logs refreshed');
              },
              child: Align(
                alignment: Alignment.topCenter,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.screenH,
                    headerHeight + AppSpacing.md,
                    AppSpacing.screenH,
                    AppSpacing.xxl,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              isFiltered
                                  ? '${logs.filtered.length} of ${logs.total} events'
                                  : '${logs.total} events',
                              style: AppFonts.caption,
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
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _searchController,
                        style: AppFonts.bodyMedium,
                        onChanged: logs.setSearchQuery,
                        decoration: InputDecoration(
                          hintText: 'Search locker, faculty, or event…',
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
                      const SizedBox(height: AppSpacing.md),
                      // Filter chips: All, RFID, PIN, Alerts
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _FilterChip(
                            label: 'All',
                            selected: logs.filter == LogFilter.all,
                            onTap: () => logs.setFilter(LogFilter.all),
                          ),
                          _FilterChip(
                            label: 'RFID',
                            selected: logs.filter == LogFilter.rfid,
                            onTap: () => logs.setFilter(LogFilter.rfid),
                          ),
                          _FilterChip(
                            label: 'PIN',
                            selected: logs.filter == LogFilter.pin,
                            onTap: () => logs.setFilter(LogFilter.pin),
                          ),
                          _FilterChip(
                            label: 'Alerts',
                            selected: logs.filter == LogFilter.alerts,
                            onTap: () => logs.setFilter(LogFilter.alerts),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Locker filter pills
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _FilterChip(
                              label: 'All Lockers',
                              selected: logs.lockerFilter == null,
                              onTap: () => logs.setLockerFilter(null),
                            ),
                            for (final l in lockers.lockers) ...[
                              const SizedBox(width: 8),
                              _FilterChip(
                                label: l.id,
                                selected: logs.lockerFilter == l.id,
                                onTap: () => logs.setLockerFilter(l.id),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      if (groups.isEmpty)
                        _EmptyCard(onReset: () {
                          _searchController.clear();
                          logs.resetFilters();
                        }),

                      for (final group in groups) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8, top: 4),
                          child: Text(group, style: AppFonts.label),
                        ),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.cardRadius),
                            border: Border.all(
                                color: AppColors.border, width: 1),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x0A0F1B33),
                                blurRadius: 12,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              for (final e in logs.forGroup(group)) ...[
                                _TimelineRow(
                                  event: e,
                                  isLast: e == logs.forGroup(group).last,
                                  onTap: () =>
                                      showLogDetailSheet(context, e),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                    ],
                  ),
                ),
              ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: GlassHeader(
              title: 'Access Logs',
              leading: Semantics(
                label: 'Back',
                button: true,
                child: InkWell(
                  onTap: () => Navigator.of(context).maybePop(),
                  borderRadius: BorderRadius.circular(10),
                  child: const SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(Icons.arrow_back_rounded,
                        size: 22, color: AppColors.textPrimary),
                  ),
                ),
              ),
            ),
          ),
        ],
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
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
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final AccessLogEvent event;
  final bool isLast;
  final VoidCallback onTap;

  const _TimelineRow({
    required this.event,
    required this.isLast,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final status = event.status;
    final (icon, color) = switch (status) {
      LogStatus.success => (Icons.check_rounded, AppColors.success),
      LogStatus.alert => (Icons.warning_amber_rounded, AppColors.warning),
      LogStatus.blocked => (Icons.block_rounded, AppColors.danger),
    };
    final statusLabel = switch (status) {
      LogStatus.success => 'Success',
      LogStatus.alert => 'Alert',
      LogStatus.blocked => 'Blocked',
    };
    final tone = switch (status) {
      LogStatus.success => BadgeTone.success,
      LogStatus.alert => BadgeTone.warning,
      LogStatus.blocked => BadgeTone.danger,
    };

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Timeline rail
            Column(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: color.withValues(alpha: 0.35),
                      width: 1,
                    ),
                  ),
                  child: Icon(icon, size: 16, color: color),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 34,
                    margin: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${event.lockerId} · ${event.title}',
                          style: AppFonts.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      StatusBadge(label: statusLabel, tone: tone),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${event.methodLabel} · ${event.facultyName}',
                    style: AppFonts.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(event.timestamp, style: AppFonts.monoSmall),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          event.detail,
                          style: AppFonts.caption.copyWith(fontSize: 11),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded,
                size: 16, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final VoidCallback onReset;

  const _EmptyCard({required this.onReset});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded,
              size: 28, color: AppColors.textTertiary),
          const SizedBox(height: 8),
          Text('No events match this filter',
              style: AppFonts.bodyMedium
                  .copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          TextButton(onPressed: onReset, child: const Text('Reset filters')),
        ],
      ),
    );
  }
}
