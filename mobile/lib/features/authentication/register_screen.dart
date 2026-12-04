import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../services/mock_data.dart';
import '../../widgets/brand_mark.dart';
import '../../widgets/buttons.dart';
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

  void _create() {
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
          'Fill all fields. PIN must be exactly 4 digits.');
      return;
    }
    Navigator.of(context)
        .pushNamedAndRemoveUntil(DashboardScreen.route, (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(child: BrandMark(showSubtitle: false)),
                    TextButton(
                      onPressed: () => Navigator.of(context)
                          .pushReplacementNamed(LoginScreen.route),
                      child: const Text('Sign In'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text('Create Faculty Account',
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 6),
                const Text(
                  'Register your SMCTI faculty profile to start using smart lockers.',
                  style: TextStyle(
                      fontSize: 13, height: 1.5, color: Color(0xFF5C5E6B)),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE4E2DC)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppTextField(
                        label: 'Full Name',
                        hint: 'Prof. Marco Villanueva',
                        controller: _nameController,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              label: 'Faculty ID',
                              hint: 'SMCTI-FAC-0412',
                              controller: _facultyIdController,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AppDropdown<String>(
                              label: 'Department',
                              hint: 'Select',
                              value: _department,
                              items: MockData.departments,
                              onChanged: (v) =>
                                  setState(() => _department = v),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      AppTextField(
                        label: 'SMCTI Email',
                        hint: 'name@smcti.edu.ph',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              label: 'RFID School ID',
                              hint: 'ID-8842',
                              controller: _rfidController,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AppTextField(
                              label: '4-Digit PIN',
                              hint: '••••',
                              controller: _pinController,
                              keyboardType: TextInputType.number,
                              obscure: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      PasswordField(
                        label: 'Password',
                        hint: 'Create a password',
                        controller: _passwordController,
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _error!,
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFFB33A3A)),
                        ),
                      ],
                      const SizedBox(height: 16),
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
                        style: TextStyle(
                            fontSize: 13, color: Color(0xFF5C5E6B)),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context)
                          .pushReplacementNamed(LoginScreen.route),
                      child: const Text('Sign In',
                          style: TextStyle(fontSize: 13)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
