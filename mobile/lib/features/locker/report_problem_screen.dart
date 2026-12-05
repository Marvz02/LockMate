import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../providers/locker_provider.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/form_fields.dart';
import '../../widgets/inputs.dart';

class ReportProblemScreen extends StatefulWidget {
  static const route = '/report';

  const ReportProblemScreen({super.key});

  @override
  State<ReportProblemScreen> createState() => _ReportProblemScreenState();
}

class _ReportProblemScreenState extends State<ReportProblemScreen> {
  static const _categories = [
    'Electronic Lock',
    'RFID Reader',
    'Door Sensor',
    'Power / Network',
  ];

  static const _presets = <String, List<String>>{
    'Electronic Lock': [
      'Lock solenoid did not release',
      'Latch jams when closing',
    ],
    'RFID Reader': [
      'RFID card not detected on scan',
      'Reader beeped but failed to respond',
    ],
    'Door Sensor': [
      'Shows open when door is closed',
      'Alert triggers immediately',
    ],
    'Power / Network': [
      'Controller appears offline',
      'LED indicator is off',
    ],
  };

  String? _lockerId;
  String? _category;
  String _urgency = 'Normal';
  final _descriptionController = TextEditingController();
  String? _error;
  bool _submitted = false;
  String _ticketRef = '';

  @override
  void initState() {
    super.initState();
    _lockerId = context.read<LockerProvider>().selected.id;
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (_category == null || _descriptionController.text.trim().isEmpty) {
      setState(() => _error =
          'Choose a problem category and describe what happened.');
      return;
    }
    final code =
        (DateTime.now().millisecondsSinceEpoch % 9000 + 1000).toString();
    setState(() {
      _error = null;
      _submitted = true;
      _ticketRef = 'REQ-${_lockerId ?? "LKR"}-$code';
    });
  }

  @override
  Widget build(BuildContext context) {
    final lockers = context.watch<LockerProvider>();
    final lockerIds = lockers.lockers.map((l) => l.id).toList();
    final suggestions = _category == null
        ? const <String>[]
        : (_presets[_category] ?? const <String>[]);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const BackHeader(title: 'Report Problem'),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: _submitted
                        ? _SuccessView(
                            lockerId: _lockerId ?? '',
                            category: _category ?? '',
                            urgency: _urgency,
                            ticketRef: _ticketRef,
                            onDone: () => Navigator.of(context).pop(),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Found an issue with your locker? Submit a maintenance report to SMCTI staff.',
                                style: AppFonts.bodyText,
                              ),
                              const SizedBox(height: 16),
                              BorderedCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppDropdown<String>(
                                      label: 'Affected Locker',
                                      value: _lockerId,
                                      items: lockerIds,
                                      onChanged: (v) =>
                                          setState(() => _lockerId = v),
                                    ),
                                    const SizedBox(height: 16),
                                    const Text('Problem Category',
                                        style: AppFonts.label),
                                    const SizedBox(height: 8),
                                    ChoiceChipGroup(
                                      options: _categories,
                                      selected: _category,
                                      onSelected: (c) {
                                        setState(() {
                                          _category = c;
                                          _error = null;
                                        });
                                      },
                                    ),
                                    const SizedBox(height: 16),
                                    const Text('Urgency',
                                        style: AppFonts.label),
                                    const SizedBox(height: 8),
                                    ChoiceChipGroup(
                                      options: const [
                                        'Normal',
                                        'Urgent · Locked Out',
                                      ],
                                      selected: _urgency,
                                      onSelected: (u) =>
                                          setState(() => _urgency = u),
                                    ),
                                    if (suggestions.isNotEmpty) ...[
                                      const SizedBox(height: 16),
                                      const Text('Quick Suggestions',
                                          style: AppFonts.label),
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: [
                                          for (final s in suggestions)
                                            InkWell(
                                              onTap: () {
                                                _descriptionController.text = s;
                                                setState(() => _error = null);
                                              },
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      AppSpacing.pillRadius),
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                        vertical: 7),
                                                decoration: BoxDecoration(
                                                  color: AppColors.background,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          AppSpacing
                                                              .pillRadius),
                                                  border: Border.all(
                                                      color: AppColors.border),
                                                ),
                                                child: Text(
                                                  s,
                                                  style:
                                                      AppFonts.caption.copyWith(
                                                    color:
                                                        AppColors.textPrimary,
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                    const SizedBox(height: 16),
                                    const Text('Describe What Happened',
                                        style: AppFonts.label),
                                    const SizedBox(height: 8),
                                    TextField(
                                      controller: _descriptionController,
                                      maxLines: 4,
                                      maxLength: 300,
                                      style: AppFonts.bodyMedium,
                                      onChanged: (_) {
                                        if (_error != null) {
                                          setState(() => _error = null);
                                        }
                                      },
                                      decoration: const InputDecoration(
                                        hintText:
                                            'e.g. Lock does not respond after RFID scan; door sensor shows open when closed…',
                                        alignLabelWithHint: true,
                                      ),
                                    ),
                                    if (_error != null) ...[
                                      const SizedBox(height: 10),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 10),
                                        decoration: BoxDecoration(
                                          color: AppColors.dangerSoft,
                                          borderRadius: BorderRadius.circular(
                                              AppSpacing.inputRadius),
                                          border: Border.all(
                                              color: AppColors.danger
                                                  .withValues(alpha: 0.35)),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                                Icons.error_outline_rounded,
                                                size: 16,
                                                color: AppColors.danger),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                _error!,
                                                style: AppFonts.caption
                                                    .copyWith(
                                                        color: AppColors.danger),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 18),
                                    PrimaryButton(
                                      label: 'Submit Maintenance Report',
                                      icon: Icons.build_rounded,
                                      onPressed: _submit,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  final String lockerId;
  final String category;
  final String urgency;
  final String ticketRef;
  final VoidCallback onDone;

  const _SuccessView({
    required this.lockerId,
    required this.category,
    required this.urgency,
    required this.ticketRef,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: BorderedCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 60,
                height: 60,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.successSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded,
                    size: 30, color: AppColors.success),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Report Submitted',
              textAlign: TextAlign.center,
              style: AppFonts.h2,
            ),
            const SizedBox(height: 8),
            Text(
              'Maintenance report for $lockerId ($category) was sent to SMCTI staff.',
              textAlign: TextAlign.center,
              style: AppFonts.bodyText,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _SummaryRow(label: 'Ticket Ref', value: ticketRef),
                  const Divider(height: 14),
                  _SummaryRow(label: 'Priority', value: urgency),
                ],
              ),
            ),
            const SizedBox(height: 24),
            PrimaryButton(label: 'Back to App', onPressed: onDone),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: AppFonts.caption),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
            style: AppFonts.monoSmall.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
