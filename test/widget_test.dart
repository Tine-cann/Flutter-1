import 'package:calculator/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart' show Text, ValueKey;

Future<void> tapButtons(WidgetTester tester, List<String> labels) async {
  for (final label in labels) {
    await tester.tap(find.byKey(ValueKey('button_$label')));
    await tester.pump();
  }
}

void main() {
  testWidgets('calculates decimal multiplication', (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tapButtons(tester, ['2', '.', '5', '×', '4', '=']);

    expect(find.text('10'), findsOneWidget);
  });

  testWidgets('calculates chained operations in sequence', (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tapButtons(tester, ['2', '+', '3', '×', '4', '=']);

    expect(find.text('20'), findsOneWidget);
  });

  testWidgets('shows an error when dividing by zero and recovers', (
    tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    await tapButtons(tester, ['8', '÷', '0', '=']);
    expect(find.text('Error'), findsOneWidget);

    await tapButtons(tester, ['9']);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('display'))).data,
      '9',
    );
  });
}
