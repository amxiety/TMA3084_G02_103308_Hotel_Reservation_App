// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/auth_dialog.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;

void main() {
  Future<void> openAuthDialog(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          flutter_localizations.GlobalMaterialLocalizations.delegate,
          flutter_localizations.GlobalWidgetsLocalizations.delegate,
          flutter_localizations.GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('en'),
        ],
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => const AuthDialog(),
                );
              },
              child: const Text('Open Login'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Login'));
    await tester.pumpAndSettle();
  }

  testWidgets('AUTH1 - Login dialog displays correctly',
      (WidgetTester tester) async {
    await openAuthDialog(tester);

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });

  testWidgets('AUTH2 - Empty login form displays validation errors',
      (WidgetTester tester) async {
    await openAuthDialog(tester);

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(
      find.text('Password must be at least 6 characters'),
      findsOneWidget,
    );
  });

  testWidgets('AUTH3 - Switch between login and signup',
      (WidgetTester tester) async {
    await openAuthDialog(tester);

    await tester.tap(find.text("Don't have an account? Sign Up"));
    await tester.pumpAndSettle();

    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);
    expect(
      find.text('Join LUMA STAY for a more comfortable stay.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Already have an account? Login'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
  });

testWidgets('AUTH4 - Invalid email displays validation error',
    (WidgetTester tester) async {
  await openAuthDialog(tester);

  final emailField = find.byType(TextFormField).first;

  await tester.enterText(emailField, 'invalid-email');

  await tester.tap(find.text('Login'));
  await tester.pumpAndSettle();

  expect(find.text('Enter a valid email address'), findsOneWidget);
});
}