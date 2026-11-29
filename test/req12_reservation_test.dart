
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'package:hotel_reservation_app/main.dart';

void main() {
  Future<void> openReservationForm(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await mockNetworkImagesFor(() async {
      await tester.pumpWidget(const LumaStayApp());
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final bookButton = find.text('Book Now').first;
      await tester.ensureVisible(bookButton);
      await tester.tap(bookButton);
      await tester.pumpAndSettle();
    });
  }

  testWidgets('AC1 - Empty form displays validation errors',
      (WidgetTester tester) async {
    await openReservationForm(tester);

    await tester.tap(find.text('Confirm Reservation'));
    await tester.pumpAndSettle();

    expect(find.text('Name must have at least 3 characters'), findsOneWidget);
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Use 10 or 11 digits, numbers only'), findsOneWidget);
    expect(find.text('Please select check-in date'), findsOneWidget);
    expect(find.text('Please select check-out date'), findsOneWidget);
    expect(find.text('Please accept the reservation policy'), findsOneWidget);
  });

  testWidgets('AC2 - Invalid phone number displays error',
      (WidgetTester tester) async {
    await openReservationForm(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '12345',
    );

    await tester.tap(find.text('Confirm Reservation'));
    await tester.pumpAndSettle();

    expect(find.text('Use 10 or 11 digits, numbers only'), findsOneWidget);
  });

  testWidgets('AC3 - Name shorter than 3 characters displays error',
      (WidgetTester tester) async {
    await openReservationForm(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'AB',
    );

    await tester.tap(find.text('Confirm Reservation'));
    await tester.pumpAndSettle();

    expect(find.text('Name must have at least 3 characters'), findsOneWidget);
  });

  testWidgets('AC4 - Valid details allow reservation submission',
      (WidgetTester tester) async {
    await openReservationForm(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Amreen Mustaqeem',
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email Address'),
      'amreen@example.com',
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '0123456789',
    );

    // Select check-in date
    await tester.tap(find.widgetWithText(TextFormField, 'Check-in Date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // Select check-out date
    await tester.tap(find.widgetWithText(TextFormField, 'Check-out Date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // Accept reservation policy
    await tester.tap(find.text('I accept the reservation policy'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Confirm Reservation'));
    await tester.pumpAndSettle();

    expect(
      find.text('Reservation submitted for Deluxe Garden Room!'),
      findsOneWidget,
    );
  });

  testWidgets('AC5 - Name error disappears after entering valid name',
      (WidgetTester tester) async {
    await openReservationForm(tester);

    await tester.tap(find.text('Confirm Reservation'));
    await tester.pumpAndSettle();

    expect(find.text('Name must have at least 3 characters'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Amreen',
    );

    await tester.pumpAndSettle();

    expect(find.text('Name must have at least 3 characters'), findsNothing);
  });
}
