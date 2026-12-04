import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lockmate/features/authentication/login_screen.dart';
import 'package:lockmate/main.dart';

void main() {
  void setMobileView(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('Login screen renders and reaches dashboard', (tester) async {
    setMobileView(tester);
    await tester.pumpWidget(const LockMateApp());

    expect(find.text('Faculty Sign In'), findsOneWidget);
    expect(find.text('Sign In to LockMate'), findsOneWidget);
    expect(find.text('LockMate'), findsOneWidget);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'm.villanueva@smcti.edu.ph');
    await tester.pump();
    await tester.enterText(fields.at(1), 'password123');
    await tester.pump();

    await tester.tap(find.text('Sign In to LockMate'));
    await tester.pumpAndSettle();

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
}
