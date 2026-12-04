import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/locker_provider.dart';
import '../../widgets/buttons.dart';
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

  String? _lockerId;
  String? _category;
  final _descriptionController = TextEditingController();
  String? _error;
  bool _submitted = false;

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
    if (_category == null || _descriptionController.text.trim().isEmpty) {
      setState(() => _error =
          'Choose a problem category and describe what happened.');
      return;
    }
    setState(() {
      _error = null;
      _submitted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lockers = context.watch<LockerProvider>();
    final lockerIds = lockers.lockers.map((l) => l.id).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const BackHeader(title: 'Report Problem'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 390),
                  child: _submitted
                      ? _SuccessView(
                          lockerId: _lockerId ?? '',
                          onDone: () => Navigator.of(context).pop(),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Found an issue with your locker? Submit a maintenance report to SMCTI staff.',
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.5,
                                color: Color(0xFF5C5E6B),
                              ),
                            ),
                            const SizedBox(height: 16),
                            AppDropdown<String>(
                              label: 'Affected Locker',
                              value: _lockerId,
                              items: lockerIds,
                              onChanged: (v) =>
                                  setState(() => _lockerId = v),
                            ),
                            const SizedBox(height: 16),
                            Text('Problem Category',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall),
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
                            Text('Describe What Happened',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _descriptionController,
                              maxLines: 5,
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.5,
                              ),
                              decoration: const InputDecoration(
                                hintText:
                                    'e.g. Lock does not respond after RFID scan; door sensor shows open when closed…',
                                alignLabelWithHint: true,
                              ),
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 10),
                              Text(
                                _error!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFFB33A3A),
                                ),
                              ),
                            ],
                            const SizedBox(height: 20),
                            PrimaryButton(
                              label: 'Submit Maintenance Report',
                              icon: Icons.build_rounded,
                              onPressed: _submit,
                            ),
                          ],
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
  final VoidCallback onDone;

  const _SuccessView({required this.lockerId, required this.onDone});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFFE8F4ED),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded,
                size: 28, color: Color(0xFF2E7D4F)),
          ),
          const SizedBox(height: 16),
          const Text(
            'Report Submitted',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Outfit',
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Maintenance report for $lockerId was sent to SMCTI staff. You will be notified when it is reviewed.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: Color(0xFF5C5E6B),
            ),
          ),
          const SizedBox(height: 24),
          PrimaryButton(label: 'Done', onPressed: onDone),
        ],
      ),
    );
  }
}
