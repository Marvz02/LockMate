import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../providers/locker_provider.dart';
import '../../widgets/buttons.dart';
import '../../widgets/form_fields.dart';
import '../../widgets/glass_header.dart';

class ReportProblemScreen extends StatefulWidget {
  static const route = '/report';

  const ReportProblemScreen({super.key});

  @override
  State<ReportProblemScreen> createState() => _ReportProblemScreenState();
}

class _ReportProblemScreenState extends State<ReportProblemScreen> {
  static const _categories = [
    'RFID Reader',
    'Jammed Latch',
    'Keypad',
    'Battery',
  ];

  static const _presets = <String, List<String>>{
    'RFID Reader': [
      'RFID card not detected on scan',
      'Reader beeped but failed to respond',
    ],
    'Jammed Latch': [
      'Latch jams when closing',
      'Lock does not release',
    ],
    'Keypad': [
      'Keypad keys not responding',
      'PIN accepted but door stayed locked',
    ],
    'Battery': [
      'Low battery warning shown',
      'Controller powers off unexpectedly',
    ],
  };

  late String _lockerId;
  late final TextEditingController _lockerController;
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
    _lockerController = TextEditingController(text: _lockerId);
  }

  @override
  void dispose() {
    _lockerController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (_lockerId.trim().isEmpty ||
        _category == null ||
        _descriptionController.text.trim().isEmpty) {
      setState(() => _error =
          'Enter a locker ID, choose a category, and describe the problem.');
      return;
    }
    final code =
        (DateTime.now().millisecondsSinceEpoch % 9000 + 1000).toString();
    setState(() {
      _error = null;
      _submitted = true;
      _ticketRef = 'TCK-${_lockerId.trim().toUpperCase()}-$code';
    });
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = _category == null
        ? const <String>[]
        : (_presets[_category] ?? const <String>[]);
    final topInset = MediaQuery.of(context).padding.top;
    final headerHeight = 60 + topInset;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screenH,
                  headerHeight + AppSpacing.md,
                  AppSpacing.screenH,
                  AppSpacing.xxl,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: _submitted
                      ? _SuccessView(
                          lockerId: _lockerId,
                          category: _category ?? '',
                          urgency: _urgency,
                          ticketRef: _ticketRef,
                          onDone: () => Navigator.of(context).pop(),
                        )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Report Locker Problem',
                              style: AppFonts.h2),
                          const SizedBox(height: 4),
                          const Text(
                            'Tell SMCTI staff what’s wrong with your locker. Tickets are reviewed by the ICT office.',
                            style: AppFonts.bodyText,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Container(
                            padding:
                                const EdgeInsets.all(AppSpacing.cardPadding),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(
                                  AppSpacing.cardRadius),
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppTextField(
                                  label: 'Locker ID',
                                  hint: 'LKR-014',
                                  controller: _lockerController,
                                  onChanged: (v) => _lockerId = v,
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                const Text('Issue Category',
                                    style: AppFonts.label),
                                const SizedBox(height: AppSpacing.sm),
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
                                const SizedBox(height: AppSpacing.lg),
                                const Text('Urgency',
                                    style: AppFonts.label),
                                const SizedBox(height: AppSpacing.sm),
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
                                  const SizedBox(height: AppSpacing.lg),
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
                                                      AppSpacing.pillRadius),
                                              border: Border.all(
                                                  color: AppColors.border),
                                            ),
                                            child: Text(
                                              s,
                                              style: AppFonts.caption
                                                  .copyWith(
                                                color:
                                                    AppColors.textPrimary,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                                const SizedBox(height: AppSpacing.lg),
                                AppTextField(
                                  label: 'Details',
                                  hint:
                                      'Describe what happened…',
                                  controller: _descriptionController,
                                  maxLines: 4,
                                  maxLength: 300,
                                  onChanged: (_) {
                                    if (_error != null) {
                                      setState(() => _error = null);
                                    }
                                  },
                                ),
                                if (_error != null) ...[
                                  const SizedBox(height: AppSpacing.md),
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
                                                    color:
                                                        AppColors.danger),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                const SizedBox(height: AppSpacing.xl),
                                PrimaryButton(
                                  label: 'Submit Ticket',
                                  icon: Icons.confirmation_num_outlined,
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
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: GlassHeader(
              title: 'Report Problem',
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
    return Container(
      margin: const EdgeInsets.only(top: 28),
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(
          color: AppColors.success.withValues(alpha: 0.4),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140F1B33),
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.successSoft,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.4),
                  width: 1.5,
                ),
              ),
              child: const Icon(Icons.check_rounded,
                  size: 32, color: AppColors.success),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text(
            'Ticket Submitted',
            textAlign: TextAlign.center,
            style: AppFonts.h2,
          ),
          const SizedBox(height: 8),
          Text(
            'Maintenance ticket for $lockerId ($category) was sent to SMCTI staff.',
            textAlign: TextAlign.center,
            style: AppFonts.bodyText,
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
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
                const Divider(height: 14),
                _SummaryRow(label: 'Status', value: 'Open · Under review'),
                const Divider(height: 14),
                _SummaryRow(label: 'Category', value: category),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(label: 'Back to App', onPressed: onDone),
        ],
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
