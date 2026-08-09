import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak/features/pairing/presentation/widgets/qr_code_display.dart';
import 'package:qr_flutter/qr_flutter.dart';

void main() {
  group('QrCodeDisplay', () {
    testWidgets('renders a QrImageView for the given data without throwing', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: QrCodeDisplay(data: '{"id":"abc"}')),
      );

      expect(find.byType(QrImageView), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('honors a custom size', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: QrCodeDisplay(data: 'x', size: 120)),
      );

      final qrWidget = tester.widget<QrImageView>(find.byType(QrImageView));
      expect(qrWidget.size, 120);
    });

    testWidgets('defaults to a 240 size', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: QrCodeDisplay(data: 'x')),
      );

      final qrWidget = tester.widget<QrImageView>(find.byType(QrImageView));
      expect(qrWidget.size, 240);
    });
  });
}
