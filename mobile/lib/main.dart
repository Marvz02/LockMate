import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/access_logs/access_logs_screen.dart';
import 'features/authentication/login_screen.dart';
import 'features/authentication/register_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/emergency/card_security_screen.dart';
import 'features/locker/locker_management_screen.dart';
import 'features/locker/pin_verification_screen.dart';
import 'features/locker/report_problem_screen.dart';
import 'features/notifications/notifications_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/shell/app_shell.dart';
import 'features/shell/shell_controller.dart';
import 'providers/auth_provider.dart';
import 'providers/locker_provider.dart';
import 'providers/logs_provider.dart';
import 'providers/notifications_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LockMateApp());
}

class LockMateApp extends StatelessWidget {
  const LockMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => LockerProvider()),
        ChangeNotifierProvider(create: (_) => LogsProvider()),
        ChangeNotifierProvider(create: (_) => NotificationsProvider()),
        ChangeNotifierProvider(create: (_) => ShellController()),
      ],
      child: MaterialApp(
        title: 'LockMate',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: LoginScreen.route,
        onGenerateRoute: (settings) {
          // Tab destinations render inside the persistent 5-tab shell so
          // switching tabs preserves each screen's state.
          const shellTabs = <String, int>{
            DashboardScreen.route: 0,
            LockerManagementScreen.route: 1,
            PinVerificationScreen.route: 2,
            NotificationsScreen.route: 3,
            ProfileScreen.route: 4,
          };

          final routes = <String, WidgetBuilder>{
            LoginScreen.route: (_) => const LoginScreen(),
            RegisterScreen.route: (_) => const RegisterScreen(),
            AccessLogsScreen.route: (_) => const AccessLogsScreen(),
            CardSecurityScreen.route: (_) => const CardSecurityScreen(),
            ReportProblemScreen.route: (_) => const ReportProblemScreen(),
          };

          final builder = routes[settings.name];
          if (builder != null) {
            return MaterialPageRoute<void>(
              settings: settings,
              builder: builder,
            );
          }

          final tabIndex = shellTabs[settings.name];
          if (tabIndex != null) {
            return PageRouteBuilder<void>(
              settings: settings,
              transitionDuration: const Duration(milliseconds: 140),
              reverseTransitionDuration: const Duration(milliseconds: 140),
              pageBuilder: (context, _, _) =>
                  AppShell(initialTab: tabIndex),
              transitionsBuilder: (_, animation, _, child) =>
                  FadeTransition(
                opacity: animation,
                child: child,
              ),
            );
          }

          return null;
        },
      ),
    );
  }
}
