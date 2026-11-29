import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:network_image_mock/network_image_mock.dart';

import 'package:hotel_reservation_app/main.dart';

void main() {
  testWidgets('LUMA STAY app loads successfully', (WidgetTester tester) async {
    await mockNetworkImagesFor(() async {
      await tester.pumpWidget(const LumaStayApp());

      // Allow delayed room card animations to start and finish.
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(find.text('Find your next escape.'), findsOneWidget);
      expect(find.text('Featured Rooms'), findsOneWidget);
    });
  });

  testWidgets('Empty reservation form shows validation errors', (
    WidgetTester tester,
  ) async {
    await mockNetworkImagesFor(() async {
      await tester.pumpWidget(const LumaStayApp());
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      // Scroll to the first room's booking button
      final bookNowButton = find.text('Book Now').first;
      await tester.ensureVisible(bookNowButton);
      await tester.pumpAndSettle();

      // Open reservation form
      await tester.tap(bookNowButton);
      await tester.pumpAndSettle();

      // Submit without filling anything
      await tester.tap(find.text('Confirm Reservation'));
      await tester.pumpAndSettle();

      // Verify all 4 validation errors
      expect(find.text('Please enter your full name'), findsOneWidget);
      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Please select check-in date'), findsOneWidget);
      expect(find.text('Please select check-out date'), findsOneWidget);
    });
  });
}
