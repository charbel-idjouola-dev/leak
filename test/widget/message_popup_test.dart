import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak/features/messaging/presentation/widgets/message_popup.dart';

void main() {
  group('EphemeralMessagePopup', () {
    late List<MethodCall> screenSecurityCalls;

    setUp(() {
      screenSecurityCalls = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('leak/screen_security'),
            (call) async {
              screenSecurityCalls.add(call);
              return null;
            },
          );
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('leak/screen_security'),
            null,
          );
    });

    testWidgets('displays the plaintext message', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: EphemeralMessagePopup(
            plainText: 'hello ephemeral world',
            onClosed: () {},
          ),
        ),
      );

      expect(find.text('hello ephemeral world'), findsOneWidget);
    });

    testWidgets('enables screen security on mount and disables it on unmount', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: EphemeralMessagePopup(plainText: 'secret', onClosed: () {}),
        ),
      );
      await tester.pump();

      expect(screenSecurityCalls.map((c) => c.method), contains('enable'));

      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await tester.pump();

      expect(screenSecurityCalls.map((c) => c.method), contains('disable'));
    });

    testWidgets('tapping "Fermer" calls onClosed exactly once', (tester) async {
      var closedCount = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: EphemeralMessagePopup(
            plainText: 'tap to close',
            onClosed: () => closedCount++,
          ),
        ),
      );

      await tester.tap(find.text('Fermer'));
      await tester.pump();
      await tester.tap(find.text('Fermer'));
      await tester.pump();

      expect(closedCount, 1);
    });

    testWidgets('shows a visible countdown', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: EphemeralMessagePopup(
            plainText: 'timed',
            onClosed: () {},
            timeoutDuration: const Duration(seconds: 5),
          ),
        ),
      );

      expect(find.text('5s'), findsOneWidget);

      await tester.pump(const Duration(seconds: 1));
      expect(find.text('4s'), findsOneWidget);
    });

    testWidgets('onClosed fires automatically once the timer expires', (
      tester,
    ) async {
      var closedCount = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: EphemeralMessagePopup(
            plainText: 'will expire',
            onClosed: () => closedCount++,
            timeoutDuration: const Duration(seconds: 2),
          ),
        ),
      );

      await tester.pump(const Duration(seconds: 3));

      expect(closedCount, 1);
    });
  });
}
