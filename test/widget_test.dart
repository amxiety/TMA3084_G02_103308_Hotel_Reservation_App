// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'package:hotel_reservation_app/main.dart';

void main() {
  testWidgets('LUMA STAY app loads successfully', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await mockNetworkImagesFor(() async {
      await tester.pumpWidget(const LumaStayApp());
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(find.text('Find your next escape.'), findsOneWidget);
      expect(find.text('Featured Rooms'), findsOneWidget);
    });
  });

  testWidgets('Empty reservation form shows validation errors', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await mockNetworkImagesFor(() async {
      await tester.pumpWidget(const LumaStayApp());
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final bookNowButton = find.text('Book Now').first;
      await tester.ensureVisible(bookNowButton);
      await tester.pumpAndSettle();

      await tester.tap(bookNowButton);
      await tester.pumpAndSettle();

      final confirmButton = find.text('Confirm Reservation');
      await tester.ensureVisible(confirmButton);
      await tester.pumpAndSettle();

      await tester.tap(confirmButton);
      await tester.pumpAndSettle();

      expect(find.text('Name must have at least 3 characters'), findsOneWidget);
    });
  });
}