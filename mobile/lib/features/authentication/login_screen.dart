import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../providers/auth_provider.dart';
import '../../services/mock_data.dart';
import '../../widgets/brand_mark.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/form_fields.dart';
import '../dashboard/dashboard_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  static const route = '/';

  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _idController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _keepSignedIn = false;
  String? _error;

  @override
  void dispose() {
    _idController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _signIn() {
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();
    final ok = auth.signIn(
      emailOrId: _idController.text,
      password: _passwordController.text,
    );
    if (!ok) {
      setState(() => _error =
          'Invalid credentials. Enter your SMCTI faculty email or ID and password.');
      return;
    }
    auth.setKeepSignedIn(_keepSignedIn);
    Navigator.of(context).pushReplacementNamed(DashboardScreen.route);
  }

  void _showHelpSheet() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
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
              Text('Sign-In Help', style: AppFonts.h3),
              const SizedBox(height: 8),
              const Text(
                'Use your registered SMCTI faculty email (e.g. m.villanueva@smcti.edu.ph) or Faculty ID (SMCTI-FAC-0412). Contact SMCTI IT Support if your account is not yet activated.',
                style: AppFonts.bodyText,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                  border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.25)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Demo Faculty Account',
                      style: AppFonts.label.copyWith(color: AppColors.primary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Email: ${MockData.faculty.email}',
                      style: AppFonts.monoSmall,
                    ),
                    Text(
                      'Faculty ID: ${MockData.faculty.facultyId}',
                      style: AppFonts.monoSmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Fill Demo Credentials',
                icon: Icons.auto_fix_high_rounded,
                onPressed: () {
                  _idController.text = MockData.faculty.email;
                  _passwordController.text = 'faculty123';
                  setState(() => _error = null);
                  Navigator.of(ctx).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const BrandMark(),
                  const SizedBox(height: 28),
                  Text('Faculty Sign In',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 6),
                  const Text(
                    'Sign in with your registered SMCTI faculty account to manage your assigned lockers.',
                    style: AppFonts.bodyText,
                  ),
                  const SizedBox(height: 20),
                  BorderedCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppTextField(
                          label: 'Faculty Email or ID',
                          hint: 'm.villanueva@smcti.edu.ph',
                          controller: _idController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          onChanged: (_) {
                            if (_error != null) setState(() => _error = null);
                          },
                        ),
                        const SizedBox(height: 14),
                        PasswordField(
                          label: 'Password',
                          hint: 'Enter your password',
                          controller: _passwordController,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _signIn(),
                          onChanged: (_) {
                            if (_error != null) setState(() => _error = null);
                          },
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.dangerSoft,
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.inputRadius),
                              border: Border.all(
                                  color:
                                      AppColors.danger.withValues(alpha: 0.35)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline_rounded,
                                    size: 16, color: AppColors.danger),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _error!,
                                    style: AppFonts.caption
                                        .copyWith(color: AppColors.danger),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => setState(
                                    () => _keepSignedIn = !_keepSignedIn),
                                borderRadius: BorderRadius.circular(6),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: Checkbox(
                                          value: _keepSignedIn,
                                          onChanged: (v) => setState(
                                              () => _keepSignedIn = v ?? false),
                                          materialTapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Flexible(
                                        child: Text(
                                          'Keep me signed in',
                                          overflow: TextOverflow.ellipsis,
                                          style: AppFonts.bodyText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: _showHelpSheet,
                              child: Text(
                                'Need help?',
                                style: AppFonts.bodyText.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        PrimaryButton(
                          label: 'Sign In to LockMate',
                          onPressed: _signIn,
                          icon: Icons.arrow_forward_rounded,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Registered SMCTI Faculty Teachers only. Staff & Admin controls are managed on the LockMate Web Portal.',
                    textAlign: TextAlign.center,
                    style: AppFonts.caption,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Flexible(
                        child: Text(
                          'New faculty member?',
                          style: AppFonts.bodyText,
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            Navigator.of(context).pushNamed(RegisterScreen.route),
                        child: Text(
                          'Create Account',
                          style: AppFonts.bodyText.copyWith(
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
        ),
      ),
    );
  }
}
