
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:hotel_reservation_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('LUMA STAY app and reservation form integration test',
      (tester) async {
    await app.main(isIntegrationTest: true);

    await tester.pumpAndSettle(
      const Duration(seconds: 10),
    );

    // Verify home screen.
    expect(find.text('LUMA STAY'), findsOneWidget);
    expect(find.text('Featured Rooms'), findsOneWidget);
    expect(find.text('Deluxe Garden Room'), findsOneWidget);
    expect(find.text('Premium Suite'), findsOneWidget);
    expect(find.text('Cozy Standard Room'), findsOneWidget);

    // Open reservation form.
    await tester.tap(find.text('Book Now').first);
    await tester.pumpAndSettle();

    // Verify reservation form.
    expect(find.text('Your Reservation'), findsOneWidget);
    expect(find.text('Confirm Reservation'), findsOneWidget);
  });
}
