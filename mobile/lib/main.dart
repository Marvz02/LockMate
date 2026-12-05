import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/access_logs/access_logs_screen.dart';
import 'features/authentication/login_screen.dart';
import 'features/authentication/register_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/emergency/card_security_screen.dart';
import 'features/locker/pin_verification_screen.dart';
import 'features/locker/report_problem_screen.dart';
import 'features/notifications/notifications_screen.dart';
import 'features/profile/profile_screen.dart';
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
      ],
      child: MaterialApp(
        title: 'LockMate',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: LoginScreen.route,
        onGenerateRoute: (settings) {
          final routes = <String, WidgetBuilder>{
            LoginScreen.route: (_) => const LoginScreen(),
            RegisterScreen.route: (_) => const RegisterScreen(),
            DashboardScreen.route: (_) => const DashboardScreen(),
            PinVerificationScreen.route: (_) => const PinVerificationScreen(),
            AccessLogsScreen.route: (_) => const AccessLogsScreen(),
            NotificationsScreen.route: (_) => const NotificationsScreen(),
            CardSecurityScreen.route: (_) => const CardSecurityScreen(),
            ReportProblemScreen.route: (_) => const ReportProblemScreen(),
            ProfileScreen.route: (_) => const ProfileScreen(),
          };
          final builder = routes[settings.name];
          if (builder == null) return null;

          // Use a subtle fade transition for primary bottom-nav destinations
          // so tab switches feel native without horizontal slide jank.
          const fadeRoutes = {
            DashboardScreen.route,
            AccessLogsScreen.route,
            CardSecurityScreen.route,
          };
          if (fadeRoutes.contains(settings.name)) {
            return PageRouteBuilder<void>(
              settings: settings,
              transitionDuration: const Duration(milliseconds: 140),
              reverseTransitionDuration: const Duration(milliseconds: 140),
              pageBuilder: (context, _, _) => builder(context),
              transitionsBuilder: (_, animation, _, child) => FadeTransition(
                opacity: animation,
                child: child,
              ),
            );
          }

          return MaterialPageRoute<void>(
            settings: settings,
            builder: builder,
          );
        },
      ),
    );
  }
}
