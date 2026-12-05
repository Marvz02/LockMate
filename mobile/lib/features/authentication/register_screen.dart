import 'package:flutter/services.dart';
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
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  static const route = '/register';

  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _facultyIdController = TextEditingController();
  final _emailController = TextEditingController();
  final _rfidController = TextEditingController();
  final _pinController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _department;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _facultyIdController.dispose();
    _emailController.dispose();
    _rfidController.dispose();
    _pinController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  void _create() {
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();
    final ok = auth.signUp(
      fullName: _nameController.text.trim(),
      facultyId: _facultyIdController.text.trim(),
      department: _department ?? MockData.departments.first,
      email: _emailController.text.trim(),
      rfid: _rfidController.text.trim(),
      pin: _pinController.text.trim(),
      password: _passwordController.text,
    );
    if (!ok) {
      setState(() => _error =
          'Please fill in all fields. Security PIN must be exactly 4 digits.');
      return;
    }
    Navigator.of(context)
        .pushNamedAndRemoveUntil(DashboardScreen.route, (r) => false);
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Expanded(child: BrandMark(showSubtitle: false)),
                      TextButton(
                        onPressed: () => Navigator.of(context)
                            .pushReplacementNamed(LoginScreen.route),
                        child: Text(
                          'Sign In',
                          style: AppFonts.bodyText.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('Create Faculty Account',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 6),
                  const Text(
                    'Register your SMCTI faculty profile to start using smart lockers.',
                    style: AppFonts.bodyText,
                  ),
                  const SizedBox(height: 20),
                  BorderedCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'FACULTY PROFILE',
                          style: AppFonts.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 12),
                        AppTextField(
                          label: 'Full Name',
                          hint: 'Prof. Marco Villanueva',
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          onChanged: (_) => _clearError(),
                        ),
                        const SizedBox(height: 14),
                        AppTextField(
                          label: 'Faculty ID',
                          hint: 'SMCTI-FAC-0412',
                          controller: _facultyIdController,
                          textInputAction: TextInputAction.next,
                          onChanged: (_) => _clearError(),
                        ),
                        const SizedBox(height: 14),
                        AppDropdown<String>(
                          label: 'Department',
                          hint: 'Select your department',
                          value: _department,
                          items: MockData.departments,
                          onChanged: (v) {
                            setState(() {
                              _department = v;
                              _error = null;
                            });
                          },
                        ),
                        const SizedBox(height: 14),
                        AppTextField(
                          label: 'SMCTI Email',
                          hint: 'name@smcti.edu.ph',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          onChanged: (_) => _clearError(),
                        ),
                        const SizedBox(height: 18),
                        const Divider(),
                        const SizedBox(height: 16),
                        Text(
                          'LOCKER & SECURITY',
                          style: AppFonts.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: AppTextField(
                                label: 'RFID School ID',
                                hint: 'ID-8842',
                                controller: _rfidController,
                                textInputAction: TextInputAction.next,
                                onChanged: (_) => _clearError(),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: AppTextField(
                                label: '4-Digit PIN',
                                hint: '••••',
                                helperText: 'Digits only',
                                controller: _pinController,
                                keyboardType: TextInputType.number,
                                obscure: true,
                                maxLength: 4,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                textInputAction: TextInputAction.next,
                                onChanged: (_) => _clearError(),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        PasswordField(
                          label: 'Password',
                          hint: 'Create a password',
                          controller: _passwordController,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _create(),
                          onChanged: (_) => _clearError(),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.dangerSoft,
                              borderRadius: BorderRadius.circular(
                                  AppSpacing.inputRadius),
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
                        const SizedBox(height: 18),
                        PrimaryButton(
                          label: 'Create Faculty Account',
                          onPressed: _create,
                          icon: Icons.person_add_alt_1_rounded,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Flexible(
                        child: Text(
                          'Already have an account?',
                          style: AppFonts.bodyText,
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context)
                            .pushReplacementNamed(LoginScreen.route),
                        child: Text(
                          'Sign In',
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
