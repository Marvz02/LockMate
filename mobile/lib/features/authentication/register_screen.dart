import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../providers/auth_provider.dart';
import '../../services/mock_data.dart';
import '../../widgets/buttons.dart';
import '../../widgets/form_fields.dart';
import '../shell/shell_controller.dart';

class RegisterScreen extends StatefulWidget {
  static const route = '/register';

  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _idController = TextEditingController();
  final _pinController = TextEditingController();
  String _department = MockData.departments.first;
  bool _pinVisible = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _idController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  bool get _pinReady => _pinController.text.length == AuthProvider.pinLength;

  Future<void> _submit() async {
    setState(() {
      _error = null;
      _loading = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;

    final ok = context.read<AuthProvider>().signUp(
          fullName: _nameController.text.trim(),
          facultyId: _idController.text.trim(),
          department: _department,
          pin: _pinController.text,
        );
    if (!mounted) return;

    if (ok) {
      context.read<ShellController>().syncIndex(0);
      Navigator.of(context).pushNamedAndRemoveUntil('/dashboard', (_) => false);
    } else {
      setState(() {
        _loading = false;
        _error = 'Complete all fields and set a 6-digit PIN.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final headerHeight = topInset + 176;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: headerHeight,
              decoration: const BoxDecoration(gradient: AppColors.heroGradient),
              padding: EdgeInsets.only(top: topInset + 12),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenH),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Semantics(
                              label: 'Back',
                              button: true,
                              child: InkWell(
                                onTap: () => Navigator.of(context).maybePop(),
                                borderRadius: BorderRadius.circular(10),
                                child: const SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: Icon(Icons.arrow_back_rounded,
                                      size: 22, color: AppColors.textInverse),
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text('Back to Sign In',
                                style: AppFonts.bodyMedium
                                    .copyWith(color: Colors.white70)),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                borderRadius:
                                    BorderRadius.circular(AppSpacing.pillRadius),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.35),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                'SMCTI',
                                style: AppFonts.monoSmall.copyWith(
                                  color: AppColors.textInverse,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text('Create Account',
                            style: AppFonts.h1
                                .copyWith(color: AppColors.textInverse)),
                        const SizedBox(height: 2),
                        Text(
                          'Register your faculty locker credentials',
                          style: AppFonts.caption
                              .copyWith(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  top: headerHeight - 24,
                  left: AppSpacing.screenH,
                  right: AppSpacing.screenH,
                  bottom: 32,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                      border: Border.all(color: AppColors.border, width: 1),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x140F1B33),
                          blurRadius: 24,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('FACULTY PROFILE', style: AppFonts.label),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          label: 'Full Name',
                          hint: 'Dr. Juan Dela Cruz',
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          onChanged: (_) {
                            if (_error != null) setState(() => _error = null);
                          },
                        ),
                        const SizedBox(height: AppSpacing.fieldGap),
                        AppTextField(
                          label: 'Faculty ID',
                          hint: 'SMCTI-FAC-0000',
                          controller: _idController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          onChanged: (_) {
                            if (_error != null) setState(() => _error = null);
                          },
                        ),
                        const SizedBox(height: AppSpacing.fieldGap),
                        AppDropdown<String>(
                          label: 'Department',
                          value: _department,
                          items: MockData.departments,
                          onChanged: (v) =>
                              setState(() => _department = v ?? _department),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text('LOCKER & SECURITY', style: AppFonts.label),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          label: '6-Digit PIN Setup',
                          hint: 'Choose a secure 6-digit PIN',
                          controller: _pinController,
                          obscure: !_pinVisible,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          maxLength: AuthProvider.pinLength,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          onSubmitted: (_) => _loading ? null : _submit(),
                          onChanged: (_) => setState(() => _error = null),
                          suffix: IconButton(
                            tooltip: _pinVisible ? 'Hide PIN' : 'Show PIN',
                            onPressed: () =>
                                setState(() => _pinVisible = !_pinVisible),
                            icon: Icon(
                              _pinVisible
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 20,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ),
                    const SizedBox(height: AppSpacing.md),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: _pinReady
                          ? Container(
                              key: const ValueKey('pin-ready'),
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                color: AppColors.successSoft,
                                borderRadius:
                                    BorderRadius.circular(AppSpacing.buttonRadius),
                                border: Border.all(
                                  color:
                                      AppColors.success.withValues(alpha: 0.4),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.check_circle_rounded,
                                      size: 18, color: AppColors.success),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Text(
                                      '6-digit PIN confirmed — you’ll use it to unlock LKR-014',
                                      style: AppFonts.bodyText.copyWith(
                                        color: AppColors.success,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.dangerSoft,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.buttonRadius),
                          border: Border.all(
                            color: AppColors.danger.withValues(alpha: 0.4),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline_rounded,
                                size: 18, color: AppColors.danger),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                _error!,
                                style: AppFonts.bodyText
                                    .copyWith(color: AppColors.danger),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    PrimaryButton(
                      label: 'Create Faculty Account',
                      loading: _loading,
                      onPressed: _loading ? null : _submit,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(
                          'Already have an account? Sign In',
                          style: AppFonts.bodyMedium.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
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
