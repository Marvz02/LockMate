import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lockmate/features/access_logs/access_logs_screen.dart';
import 'package:lockmate/features/authentication/login_screen.dart';
import 'package:lockmate/features/locker/locker_management_screen.dart';
import 'package:lockmate/features/locker/pin_verification_screen.dart';
import 'package:lockmate/main.dart';
import 'package:lockmate/widgets/bottom_nav.dart';
import 'package:lockmate/widgets/inputs.dart';

void main() {
  void setMobileView(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> advance(WidgetTester tester, {int ms = 1200}) async {
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(Duration(milliseconds: ms));
    await tester.pumpAndSettle();
  }

  Future<void> signInDemo(WidgetTester tester) async {
    await tester.pumpWidget(const LockMateApp());
    await tester.tap(find.text('Need help?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fill Demo Credentials'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign In to LockMate'));
    await advance(tester);
  }

  testWidgets('Login renders, fills demo credentials, and reaches dashboard',
      (tester) async {
    setMobileView(tester);
    await tester.pumpWidget(const LockMateApp());

    expect(find.text('Faculty Sign In'), findsOneWidget);
    expect(find.text('Sign In to LockMate'), findsOneWidget);
    expect(find.text('LockMate'), findsWidgets);

    await signInDemo(tester);

    expect(find.text('Welcome back,'), findsOneWidget);
    expect(find.text('Dr. Elena Reyes'), findsWidgets);
    expect(find.text('Your Assigned Locker'), findsOneWidget);
    expect(find.text('LKR-014'), findsWidgets);
    expect(find.text('Unlock'), findsOneWidget);

    // 5-tab bottom navigation
    for (final key in [
      'nav-home',
      'nav-lockers',
      'nav-pin',
      'nav-alerts',
      'nav-account',
    ]) {
      expect(find.byKey(ValueKey(key)), findsOneWidget);
    }
    expect(find.byType(AppBottomNav), findsOneWidget);
  });

  testWidgets('Register screen opens from login', (tester) async {
    setMobileView(tester);
    await tester.pumpWidget(const LockMateApp());

    await tester.scrollUntilVisible(
      find.text('New here? Create Account'),
      50,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('New here? Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Create Faculty Account'), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('PIN verification unlocks locker with 6-digit PIN',
      (tester) async {
    setMobileView(tester);
    await signInDemo(tester);

    await tester.tap(find.text('Unlock with 6-digit PIN →'));
    await tester.pumpAndSettle();

    expect(find.byType(PinVerificationScreen), findsOneWidget);
    expect(find.text('Enter 6-Digit Faculty PIN'), findsOneWidget);
    expect(find.text('LKR-014'), findsWidgets);

    for (final digit in ['4', '8', '2', '1', '0', '9']) {
      await tester.tap(find.descendant(
        of: find.byType(NumericKeypad),
        matching: find.text(digit),
      ));
      await tester.pump();
    }

    await tester.tap(find.text('Verify & Unlock'));
    await tester.pumpAndSettle();

    expect(find.text('Unlocked'), findsOneWidget);
    expect(find.text('LKR-014 unlocked successfully'), findsWidgets);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    // Back on Home, the locker is now unlocked
    await tester.tap(find.byKey(const ValueKey('nav-home')));
    await tester.pumpAndSettle();
    expect(find.text('Lock Locker'), findsOneWidget);
  });

  testWidgets('Locker management search and lock toggle work',
      (tester) async {
    setMobileView(tester);
    await signInDemo(tester);

    await tester.tap(find.byKey(const ValueKey('nav-lockers')));
    await tester.pumpAndSettle();

    expect(find.text('Search locker ID or faculty name'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'LKR-007');
    await tester.pumpAndSettle();
    expect(find.text('1 locker'), findsOneWidget);
    expect(find.text('LKR-007'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No lockers found'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();

    await tester.tap(find
        .descendant(
          of: find.byType(LockerManagementScreen),
          matching: find.text('Available'),
        )
        .first);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(
      find.text('LKR-007 locked successfully'),
      findsOneWidget,
    );
  });

  testWidgets('Access logs filters and detail sheet work', (tester) async {
    setMobileView(tester);
    await signInDemo(tester);

    await tester.ensureVisible(find.text('View All'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View All'));
    await tester.pumpAndSettle();

    expect(find.text('Access Logs'), findsOneWidget);
    expect(find.text('7 events'), findsOneWidget);

    await tester.tap(find.descendant(
      of: find.byType(AccessLogsScreen),
      matching: find.text('Alerts'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('3 of 7 events'), findsOneWidget);

    await tester.tap(find.descendant(
      of: find.byType(AccessLogsScreen),
      matching: find.text('LKR-002 · Door Left Open'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Door Sensor Event'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('7 events'), findsOneWidget);

    await tester.tap(find.descendant(
      of: find.byType(AccessLogsScreen),
      matching: find.text('RFID'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('2 of 7 events'), findsOneWidget);
  });

  testWidgets('Security notifications resolve with undo', (tester) async {
    setMobileView(tester);
    await signInDemo(tester);

    await tester.tap(find.byKey(const ValueKey('nav-alerts')));
    await tester.pumpAndSettle();

    expect(find.text('Security Notifications'), findsOneWidget);
    expect(find.text('Active Alerts'), findsOneWidget);

    await tester.tap(find.text('Resolve').last);
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mark Read'));
    await tester.pumpAndSettle();
  });

  testWidgets('Report locker problem submits a ticket', (tester) async {
    setMobileView(tester);
    await signInDemo(tester);

    await tester.ensureVisible(find.text('Report Issue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Report Issue'));
    await tester.pumpAndSettle();

    expect(find.text('Report Locker Problem'), findsWidgets);

    await tester.tap(find.text('RFID Reader'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('RFID card not detected on scan'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Submit Ticket'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit Ticket'));
    await tester.pumpAndSettle();

    expect(find.text('Ticket Submitted'), findsOneWidget);
    expect(find.text('Back to App'), findsOneWidget);

    await tester.tap(find.text('Back to App'));
    await tester.pumpAndSettle();
  });

  testWidgets('Account screen shows profile and signs out', (tester) async {
    setMobileView(tester);
    await signInDemo(tester);

    await tester.tap(find.byKey(const ValueKey('nav-account')));
    await tester.pumpAndSettle();

    expect(find.text('Account Information'), findsOneWidget);
    expect(find.text('Sign Out'), findsOneWidget);
    expect(find.text('RFID Card & Emergency'), findsOneWidget);
    expect(find.text('Change 6-Digit PIN'), findsOneWidget);
    expect(find.text('Access History'), findsOneWidget);
    expect(find.text('Report Locker Problem'), findsWidgets);

    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign Out').last);
    await tester.pumpAndSettle();

    expect(find.text('Faculty Sign In'), findsOneWidget);
  });

  testWidgets('Login RFID mode switcher and dashboard summary jump work',
      (tester) async {
    setMobileView(tester);
    await tester.pumpWidget(const LockMateApp());

    await tester.tap(find.text('RFID Tap'));
    await tester.pumpAndSettle();
    expect(find.text('Tap to Simulate RFID'), findsOneWidget);

    await tester.tap(find.text('ID & PIN'));
    await tester.pumpAndSettle();
    await signInDemo(tester);

    await tester.tap(find.text('Available'));
    await tester.pumpAndSettle();
    expect(find.byType(LockerManagementScreen), findsOneWidget);
    expect(find.text('2 lockers'), findsOneWidget);
  });
}
