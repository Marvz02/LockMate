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
import 'register_screen.dart';

enum _SignInMode { idPin, rfid }

class LoginScreen extends StatefulWidget {
  static const route = '/';

  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  _SignInMode _mode = _SignInMode.idPin;
  final _idController = TextEditingController();
  final _pinController = TextEditingController();
  bool _pinVisible = false;
  bool _loading = false;
  String? _error;
  bool _verified = false;

  @override
  void dispose() {
    _idController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _error = null;
      _loading = true;
      _verified = false;
    });
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;

    final auth = context.read<AuthProvider>();
    final ok = _mode == _SignInMode.idPin
        ? auth.signIn(
            emailOrId: _idController.text,
            pin: _pinController.text,
          )
        : auth.signInWithRfid();

    if (!mounted) return;
    if (ok) {
      setState(() {
        _loading = false;
        _verified = true;
      });
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (!mounted) return;
      context.read<ShellController>().syncIndex(0);
      Navigator.of(context).pushNamedAndRemoveUntil('/dashboard', (_) => false);
    } else {
      setState(() {
        _loading = false;
        _error = _mode == _SignInMode.idPin
            ? 'Faculty ID or PIN not recognized. Try again.'
            : 'RFID badge not recognized. Try again.';
      });
    }
  }

  Future<void> _tapRfid() async {
    setState(() {
      _error = null;
      _loading = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    context.read<AuthProvider>().signInWithRfid();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _verified = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    context.read<ShellController>().syncIndex(0);
    Navigator.of(context).pushNamedAndRemoveUntil('/dashboard', (_) => false);
  }

  void _fillDemo() {
    setState(() {
      _mode = _SignInMode.idPin;
      _idController.text = MockData.faculty.facultyId;
      _pinController.text = MockData.faculty.pin;
      _error = null;
    });
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final headerHeight = topInset + 216;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Navy gradient brand header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: headerHeight,
              decoration: const BoxDecoration(gradient: AppColors.heroGradient),
              padding: EdgeInsets.only(top: topInset + 16),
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
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppColors.electricGradient.colors.first,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        AppColors.primary.withValues(alpha: 0.45),
                                    blurRadius: 14,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Icon(Icons.lock_rounded,
                                  size: 20, color: AppColors.onPrimary),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text('LockMate',
                                style: AppFonts.h2
                                    .copyWith(color: AppColors.textInverse)),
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
                        const SizedBox(height: 20),
                        Text('Faculty Sign In',
                            style: AppFonts.display
                                .copyWith(color: AppColors.textInverse)),
                        const SizedBox(height: 4),
                        Text(
                          'St. Mary’s College of Tagum, Inc. · Smart Locker Access',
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
          // Floating sign-in card
          Positioned.fill(
            child: Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  top: headerHeight - 28,
                  left: AppSpacing.screenH,
                  right: AppSpacing.screenH,
                  bottom: 32,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.cardRadius),
                          border:
                              Border.all(color: AppColors.border, width: 1),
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
                            _ModeSwitcher(
                              mode: _mode,
                              enabled: !_loading,
                              onChanged: (m) => setState(() {
                                _mode = m;
                                _error = null;
                              }),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            if (_mode == _SignInMode.idPin) ...[
                              AppTextField(
                                label: 'Faculty ID',
                                hint: 'SMCTI-FAC-0000',
                                controller: _idController,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.username],
                                onChanged: (_) {
                                  if (_error != null) {
                                    setState(() => _error = null);
                                  }
                                },
                              ),
                              const SizedBox(height: AppSpacing.fieldGap),
                              AppTextField(
                                label: '6-Digit PIN',
                                hint: '••••••',
                                controller: _pinController,
                                obscure: !_pinVisible,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.done,
                                maxLength: AuthProvider.pinLength,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                autofillHints: const [AutofillHints.password],
                                onSubmitted: (_) => _loading ? null : _submit(),
                                onChanged: (_) {
                                  if (_error != null) {
                                    setState(() => _error = null);
                                  }
                                },
                                suffix: IconButton(
                                  tooltip:
                                      _pinVisible ? 'Hide PIN' : 'Show PIN',
                                  onPressed: () => setState(
                                      () => _pinVisible = !_pinVisible),
                                  icon: Icon(
                                    _pinVisible
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    size: 20,
                                    color: AppColors.textTertiary,
                                  ),
                                ),
                              ),
                            ] else ...[
                              _RfidTapPanel(
                                loading: _loading,
                                onTap: _tapRfid,
                              ),
                            ],
                        if (_error != null) ...[
                          const SizedBox(height: AppSpacing.md),
                          _FeedbackBanner(
                            message: _error!,
                            tone: _FeedbackTone.error,
                          ),
                        ],
                        if (_verified) ...[
                          const SizedBox(height: AppSpacing.md),
                          _FeedbackBanner(
                            message: 'Verified — opening your dashboard',
                            tone: _FeedbackTone.success,
                          ),
                        ],
                        const SizedBox(height: AppSpacing.xl),
                        PrimaryButton(
                          label: _mode == _SignInMode.idPin
                              ? 'Sign In to LockMate'
                              : 'Verify RFID Badge',
                          loading: _loading,
                          onPressed:
                              _loading ? null : _submit,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Center(
                          child: TextButton(
                            onPressed: () => Navigator.of(context).pushNamed(
                              RegisterScreen.route,
                            ),
                            child: Text(
                              'New here? Create Account',
                              style: AppFonts.bodyMedium.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        Center(
                          child: TextButton(
                            onPressed: () => _showHelpSheet(context),
                            child: Text(
                              'Need help?',
                              style: AppFonts.caption
                                  .copyWith(color: AppColors.textTertiary),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Center(
                    child: Text(
                      'SMCTI Smart Faculty Locker System',
                      style: AppFonts.caption,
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
);
  }

  void _showHelpSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl, 8, AppSpacing.xl, AppSpacing.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Demo Credentials', style: AppFonts.h3),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Faculty ID: ${MockData.faculty.facultyId}\n'
              '6-Digit PIN: ${MockData.faculty.pin}',
              style: AppFonts.bodyText,
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: 'Fill Demo Credentials',
              onPressed: _fillDemo,
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeSwitcher extends StatelessWidget {
  final _SignInMode mode;
  final bool enabled;
  final ValueChanged<_SignInMode> onChanged;

  const _ModeSwitcher({
    required this.mode,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
      ),
      child: Row(
        children: [
          _Segment(
            label: 'ID & PIN',
            icon: Icons.pin_outlined,
            active: mode == _SignInMode.idPin,
            onTap: enabled ? () => onChanged(_SignInMode.idPin) : null,
          ),
          _Segment(
            label: 'RFID Tap',
            icon: Icons.nfc_rounded,
            active: mode == _SignInMode.rfid,
            onTap: enabled ? () => onChanged(_SignInMode.rfid) : null,
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback? onTap;

  const _Segment({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSpacing.pillRadius);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? AppColors.navy : Colors.transparent,
            borderRadius: radius,
            boxShadow: active
                ? [
                    BoxShadow(
                      color: AppColors.navy.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 15,
                  color:
                      active ? AppColors.textInverse : AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppFonts.label.copyWith(
                  color:
                      active ? AppColors.textInverse : AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RfidTapPanel extends StatelessWidget {
  final bool loading;
  final VoidCallback onTap;

  const _RfidTapPanel({required this.loading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.35),
                width: 1.5,
              ),
            ),
            child: Icon(
              Icons.nfc_rounded,
              size: 30,
              color: loading ? AppColors.primary : AppColors.navy,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Hold your SMCTI badge near the reader',
              style: AppFonts.title, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text('Faculty ID · RFID authentication',
              style: AppFonts.caption, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.lg),
          OutlinedAppButton(
            label: loading ? 'Reading badge…' : 'Tap to Simulate RFID',
            onPressed: loading ? null : onTap,
            icon: Icons.nfc_rounded,
          ),
        ],
      ),
    );
  }
}

enum _FeedbackTone { success, error }

class _FeedbackBanner extends StatelessWidget {
  final String message;
  final _FeedbackTone tone;

  const _FeedbackBanner({required this.message, required this.tone});

  @override
  Widget build(BuildContext context) {
    final isSuccess = tone == _FeedbackTone.success;
    final fg = isSuccess ? AppColors.success : AppColors.danger;
    final bg = isSuccess ? AppColors.successSoft : AppColors.dangerSoft;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
        border: Border.all(color: fg.withValues(alpha: 0.4), width: 1),
      ),
      child: Row(
        children: [
          Icon(
            isSuccess
                ? Icons.check_circle_rounded
                : Icons.error_outline_rounded,
            size: 18,
            color: fg,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppFonts.bodyText.copyWith(
                color: fg,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
