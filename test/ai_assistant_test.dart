
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hotel_reservation_app/ai_assistant.dart';

void main() {
  group('LUMA AI Assistant Tests', () {
    testWidgets('AI assistant displays its main interface', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: AiAssistantPage(
            onAsk: (question) async => 'Test response',
          ),
        ),
      );

      expect(find.text('LUMA AI Assistant'), findsOneWidget);
      expect(find.text('How can I help you today?'), findsOneWidget);
      expect(find.text('Ask me anything about LUMA STAY.'), findsOneWidget);
      expect(find.text('Ask Gemini'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('AI assistant displays a response', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: AiAssistantPage(
            onAsk: (question) async {
              return 'The cheapest room is RM180.';
            },
          ),
        ),
      );

      await tester.enterText(
        find.byType(TextField),
        'Which room is cheapest?',
      );

      await tester.tap(find.text('Ask Gemini'));
      await tester.pumpAndSettle();

      expect(
        find.text('The cheapest room is RM180.'),
        findsOneWidget,
      );
    });

    testWidgets('Empty question does not trigger a request', (tester) async {
      bool requestCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: AiAssistantPage(
            onAsk: (question) async {
              requestCalled = true;
              return 'Test response';
            },
          ),
        ),
      );

      await tester.tap(find.text('Ask Gemini'));
      await tester.pump();

      expect(requestCalled, false);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('AI assistant displays error when request fails',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: AiAssistantPage(
            onAsk: (question) async {
              throw Exception('Test connection error');
            },
          ),
        ),
      );

      await tester.enterText(
        find.byType(TextField),
        'Tell me about the hotel',
      );

      await tester.tap(find.text('Ask Gemini'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Gemini Error:'),
        findsOneWidget,
      );
    });
  });
}
