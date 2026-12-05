import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lockmate/features/authentication/login_screen.dart';
import 'package:lockmate/main.dart';

void main() {
  void setMobileView(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> signInDemo(WidgetTester tester) async {
    await tester.pumpWidget(const LockMateApp());
    await tester.tap(find.text('Need help?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fill Demo Credentials'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign In to LockMate'));
    await tester.pumpAndSettle();
  }

  testWidgets('Login screen renders, fills demo credentials, and reaches dashboard',
      (tester) async {
    setMobileView(tester);
    await tester.pumpWidget(const LockMateApp());

    expect(find.text('Faculty Sign In'), findsOneWidget);
    expect(find.text('Sign In to LockMate'), findsOneWidget);
    expect(find.text('LockMate'), findsOneWidget);

    await signInDemo(tester);

    expect(find.text('Prof. Marco Villanueva'), findsOneWidget);
    expect(find.text('Unlock with PIN'), findsOneWidget);
  });

  testWidgets('Register screen opens from login', (tester) async {
    setMobileView(tester);
    await tester.pumpWidget(const LockMateApp());

    await tester.scrollUntilVisible(
      find.text('Create Account'),
      50,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Create Faculty Account'), findsWidgets);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('PIN verification unlocks locker and logs event', (tester) async {
    setMobileView(tester);
    await signInDemo(tester);

    await tester.tap(find.text('Unlock with PIN'));
    await tester.pumpAndSettle();

    expect(find.text('Enter 4-Digit Faculty PIN'), findsOneWidget);
    for (final digit in ['4', '8', '2', '1']) {
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    await tester.tap(find.text('Verify & Unlock Locker'));
    await tester.pumpAndSettle();

    expect(find.text('Lock Locker'), findsOneWidget);
    expect(find.text('LKR-001 unlocked successfully'), findsOneWidget);
  });

  testWidgets('Access logs search, filter, detail sheet, and card security work',
      (tester) async {
    setMobileView(tester);
    await signInDemo(tester);

    await tester.tap(find.text('Logs'));
    await tester.pumpAndSettle();
    expect(find.text('Access Logs'), findsOneWidget);
    expect(find.text('All Lockers'), findsOneWidget);

    await tester.tap(find.text('Denied'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 6 events'), findsOneWidget);

    // Open log detail bottom sheet
    await tester.tap(find.text('LKR-001 · Failed PIN Attempt'));
    await tester.pumpAndSettle();
    expect(find.text('Access Denied'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    // Reset and search
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'LKR-002');
    await tester.pumpAndSettle();
    expect(find.text('2 of 6 events'), findsOneWidget);

    await tester.tap(find.text('Card & Help'));
    await tester.pumpAndSettle();
    expect(find.text('Card & Security'), findsOneWidget);
    expect(find.text('Deactivate Lost RFID Card'), findsOneWidget);
  });

  testWidgets('Security alerts resolve with undo, report problem, and profile render',
      (tester) async {
    setMobileView(tester);
    await signInDemo(tester);

    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Security Alerts'), findsOneWidget);
    expect(find.text('Active Alerts'), findsOneWidget);

    await tester.tap(find.text('Resolve').first);
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Report Issue'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Report Issue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('RFID Reader'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('RFID card not detected on scan'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Submit Maintenance Report'),
      50,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Submit Maintenance Report'));
    await tester.pumpAndSettle();
    expect(find.text('Report Submitted'), findsOneWidget);
    await tester.tap(find.text('Back to App'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Profile'),
      -100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Account Information'), findsOneWidget);
    expect(find.text('Sign Out'), findsOneWidget);
  });
}
