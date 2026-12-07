import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/notifications_provider.dart';
import '../../widgets/bottom_nav.dart';
import '../dashboard/dashboard_screen.dart';
import '../locker/locker_management_screen.dart';
import '../locker/pin_verification_screen.dart';
import '../notifications/notifications_screen.dart';
import '../profile/profile_screen.dart';
import 'shell_controller.dart';

/// 5-tab shell (Home · Lockers · PIN · Alerts · Account) with an
/// [IndexedStack] so each tab keeps its scroll position and state.
class AppShell extends StatefulWidget {
  final int initialTab;

  const AppShell({super.key, this.initialTab = 0});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ShellController>().syncIndex(widget.initialTab);
    });
  }

  @override
  Widget build(BuildContext context) {
    final shell = context.watch<ShellController>();
    final unreadAlerts = context.watch<NotificationsProvider>().unreadActive;
    final current = AppNavTabX.fromIndex(shell.index);

    void onTabChanged(AppNavTab tab) {
      context.read<ShellController>().goTo(tab);
    }

    return Scaffold(
      body: IndexedStack(
        index: shell.index,
        children: const [
          DashboardScreen(),
          LockerManagementScreen(),
          PinVerificationScreen(),
          NotificationsScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        current: current,
        unreadAlerts: unreadAlerts,
        onChanged: onTabChanged,
      ),
    );
  }
}
