import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/app.dart';

void main() {
  testWidgets('Dashboard opens and a manual feeding cycle completes', (
    tester,
  ) async {
    await tester.pumpWidget(const PondwatchApp());
    expect(find.text('—'), findsOneWidget);
    await tester.tap(find.text('Feeder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Feed once'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Feed once').last);
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Manual feed'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

