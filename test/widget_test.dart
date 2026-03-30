import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ttfm_predictor/main.dart';

void main() {
  testWidgets('TTFMPredictorApp renders without crashing', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TTFMPredictorApp());

    // Verify that our app starts
    expect(find.text('TTFM Predictor'), findsOneWidget);
  });

  testWidgets('Calculator screen renders initially', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TTFMPredictorApp());

    // Should see calculator screen elements
    expect(find.text('TTFM Predictor'), findsOneWidget);
    expect(find.text('Risk-first Forex Calculator'), findsOneWidget);
    expect(find.text('Currency Pair'), findsOneWidget);
  });

  testWidgets('Navigation to settings works', (WidgetTester tester) async {
    await tester.pumpWidget(const TTFMPredictorApp());

    // Tap the settings icon
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();

    // Should see settings screen
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('ForexRateAPI.com Key'), findsOneWidget);
  });
}
