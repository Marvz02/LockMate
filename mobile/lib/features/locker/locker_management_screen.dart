import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../models/access_log_event.dart';
import '../../models/locker.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locker_provider.dart';
import '../../providers/logs_provider.dart';
import '../../services/mock_data.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/buttons.dart';
import '../../widgets/glass_header.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/toast.dart';
import '../shell/shell_controller.dart';

class LockerManagementScreen extends StatefulWidget {
  static const route = '/lockers';

  const LockerManagementScreen({super.key});

  @override
  State<LockerManagementScreen> createState() =>
      _LockerManagementScreenState();
}

class _LockerManagementScreenState extends State<LockerManagementScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Locker> _apply(List<Locker> lockers, LockerTabFilter filter) {
    final q = _query.trim().toLowerCase();
    return lockers.where((l) {
      final matchesFilter = switch (filter) {
        LockerTabFilter.all => true,
        LockerTabFilter.available => !l.isLocked,
        LockerTabFilter.occupied => l.isOccupied,
        LockerTabFilter.locked => l.isLocked,
      };
      final matchesQuery = q.isEmpty ||
          l.id.toLowerCase().contains(q) ||
          l.location.toLowerCase().contains(q) ||
          (l.assignedTo ?? '').toLowerCase().contains(q);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  void _resetFilters(ShellController shell) {
    _searchController.clear();
    setState(() => _query = '');
    shell.setLockerFilter(LockerTabFilter.all);
  }

  @override
  Widget build(BuildContext context) {
    final lockers = context.watch<LockerProvider>();
    final shell = context.watch<ShellController>();
    final filter = shell.lockerFilter;
    final visible = _apply(lockers.lockers, filter);
    final topInset = MediaQuery.of(context).padding.top;
    final headerHeight = 60 + topInset;
    final hasFilter = _query.isNotEmpty || filter != LockerTabFilter.all;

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
                showToast(context, 'Lockers list synced');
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
                        // Search bar
                        TextField(
                          controller: _searchController,
                          onChanged: (v) => setState(() => _query = v),
                          style: AppFonts.bodyMedium,
                          decoration: InputDecoration(
                            hintText: 'Search locker ID or faculty name',
                            prefixIcon: const Icon(Icons.search_rounded,
                                size: 20, color: AppColors.textTertiary),
                            suffixIcon: _query.isEmpty
                                ? null
                                : IconButton(
                                    icon: const Icon(Icons.close_rounded,
                                        size: 18, color: AppColors.textTertiary),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _query = '');
                                    },
                                  ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        // Status filter pills
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _FilterPill(
                                label: 'All',
                                active: filter == LockerTabFilter.all,
                                onTap: () => shell
                                    .setLockerFilter(LockerTabFilter.all),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              _FilterPill(
                                label: 'Available',
                                color: AppColors.success,
                                active: filter == LockerTabFilter.available,
                                onTap: () => shell.setLockerFilter(
                                    LockerTabFilter.available),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              _FilterPill(
                                label: 'Occupied',
                                color: AppColors.sky,
                                active: filter == LockerTabFilter.occupied,
                                onTap: () => shell.setLockerFilter(
                                    LockerTabFilter.occupied),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              _FilterPill(
                                label: 'Locked',
                                color: AppColors.navy,
                                active: filter == LockerTabFilter.locked,
                                onTap: () => shell
                                    .setLockerFilter(LockerTabFilter.locked),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          children: [
                            Text(
                              '${visible.length} locker${visible.length == 1 ? '' : 's'}',
                              style: AppFonts.label,
                            ),
                            const Spacer(),
                            if (hasFilter)
                              TextButton(
                                onPressed: () => _resetFilters(shell),
                                child: const Text('Reset',
                                    style: TextStyle(fontSize: 12)),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        if (visible.isEmpty)
                          _EmptyState(
                            query: _query,
                            onReset: () => _resetFilters(shell),
                          )
                        else
                          for (final locker in visible) ...[
                            _LockerCard(
                              locker: locker,
                              isPrimary: locker.id == lockers.selected.id,
                              onToggle: () => _toggle(locker),
                              onDetails: () => _showDetails(locker),
                            ),
                            const SizedBox(height: AppSpacing.md),
                          ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: GlassHeader(title: 'Lockers'),
          ),
        ],
      ),
    );
  }

  void _toggle(Locker locker) {
    final provider = context.read<LockerProvider>();
    final logs = context.read<LogsProvider>();
    final faculty = context.read<AuthProvider>().faculty ?? MockData.faculty;

    provider.toggleLock(locker.id);
    final nowLocked = provider.byId(locker.id)?.isLocked ?? false;
    logs.addEvent(AccessLogEvent(
      id: 'e${DateTime.now().millisecondsSinceEpoch}',
      lockerId: locker.id,
      title: nowLocked ? 'Locker Locked' : 'Locker Unlocked',
      detail: 'Mobile · Locker management switch',
      timestamp: provider.currentTimeLabel,
      dayGroup: 'Today',
      type: LogEventType.unlocked,
      facultyName: faculty.fullName,
      method: LogMethod.pin,
    ));
    showToast(
      context,
      '${locker.id} ${nowLocked ? 'locked' : 'unlocked'} successfully',
      success: true,
    );
  }

  void _showDetails(Locker locker) {
    final lockers = context.read<LockerProvider>();
    final isPrimary = lockers.selected.id == locker.id;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl, 4, AppSpacing.xl, AppSpacing.xxl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(locker.id, style: AppFonts.h2),
                  const SizedBox(width: AppSpacing.sm),
                  _StatusBadgeFor(locker: locker),
                ],
              ),
              const SizedBox(height: 4),
              Text(locker.location, style: AppFonts.bodyText),
              const SizedBox(height: AppSpacing.lg),
              _DetailRow(
                label: 'Assigned To',
                value: locker.assignedTo ?? 'Unassigned',
              ),
              _DetailRow(
                label: 'Last Access',
                value: locker.lastAccess,
              ),
              _DetailRow(
                label: 'State',
                value: locker.isOpen
                    ? 'Door open${locker.openAlertSeconds > 0 ? ' · ${locker.openAlertLabel}' : ''}'
                    : (locker.isLocked ? 'Locked' : 'Unlocked'),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (!isPrimary) ...[
                OutlinedAppButton(
                  label: 'Set as Home Locker',
                  icon: Icons.home_outlined,
                  onPressed: () {
                    lockers.select(locker.id);
                    Navigator.of(sheetContext).pop();
                    showToast(context, '${locker.id} selected on Home',
                        success: true);
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              PrimaryButton(
                label: 'Verify PIN for this locker',
                icon: Icons.pin_outlined,
                onPressed: () {
                  lockers.select(locker.id);
                  Navigator.of(sheetContext).pop();
                  context.read<ShellController>().goTo(AppNavTab.pin);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(label, style: AppFonts.caption),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              style: AppFonts.monoSmall,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  final Color? color;

  const _FilterPill({
    required this.label,
    required this.active,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final accent = color ?? AppColors.primary;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      child: Material(
        color: active ? accent : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
              border: Border.all(
                color: active ? accent : AppColors.border,
                width: 1,
              ),
            ),
            child: Text(
              label,
              style: AppFonts.label.copyWith(
                color: active ? AppColors.onPrimary : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadgeFor extends StatelessWidget {
  final Locker locker;

  const _StatusBadgeFor({required this.locker});

  @override
  Widget build(BuildContext context) {
    if (locker.isOpen) {
      return const StatusBadge(
          label: 'Door Ajar', tone: BadgeTone.warning, icon: Icons.sensors_rounded);
    }
    if (locker.isLocked) {
      return StatusBadge(
        label: locker.isOccupied ? 'Occupied' : 'Locked',
        tone: locker.isOccupied ? BadgeTone.primary : BadgeTone.neutral,
        icon: Icons.lock_rounded,
      );
    }
    return const StatusBadge(
        label: 'Available',
        tone: BadgeTone.success,
        icon: Icons.check_circle_rounded);
  }
}

class _LockerCard extends StatelessWidget {
  final Locker locker;
  final bool isPrimary;
  final VoidCallback onToggle;
  final VoidCallback onDetails;

  const _LockerCard({
    required this.locker,
    required this.isPrimary,
    required this.onToggle,
    required this.onDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      child: InkWell(
        onTap: onDetails,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            border: Border.all(
              color: isPrimary
                  ? AppColors.primary.withValues(alpha: 0.45)
                  : AppColors.border,
              width: 1,
            ),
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
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: locker.isLocked
                          ? AppColors.primarySoft
                          : AppColors.successSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      locker.isLocked
                          ? Icons.lock_rounded
                          : Icons.lock_open_rounded,
                      size: 20,
                      color: locker.isLocked
                          ? AppColors.primary
                          : AppColors.success,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                locker.id,
                                style: AppFonts.mono,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isPrimary) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: AppColors.primarySoft,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'Primary',
                                  style: AppFonts.caption.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Text(
                          locker.location,
                          style: AppFonts.caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          locker.assignedTo ?? 'Unassigned',
                          style: AppFonts.caption.copyWith(
                            color: locker.isOccupied
                                ? AppColors.textSecondary
                                : AppColors.textTertiary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  _StatusBadgeFor(locker: locker),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Text('Locked', style: AppFonts.label),
                  const Spacer(),
                  Switch(
                    value: locker.isLocked,
                    onChanged: (_) => onToggle(),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  TextButton(
                    onPressed: onDetails,
                    child: Text(
                      'Details',
                      style: AppFonts.label.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String query;
  final VoidCallback onReset;

  const _EmptyState({required this.query, required this.onReset});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded,
              size: 36, color: AppColors.textTertiary),
          const SizedBox(height: AppSpacing.sm),
          Text('No lockers found', style: AppFonts.title),
          const SizedBox(height: 4),
          Text(
            query.isEmpty
                ? 'Try a different status filter.'
                : 'No results for “$query”.',
            style: AppFonts.caption,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          TextButton(
            onPressed: onReset,
            child: const Text('Reset filters'),
          ),
        ],
      ),
    );
  }
}
