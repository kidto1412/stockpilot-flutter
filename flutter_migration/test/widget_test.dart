import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stock_pilot_flutter/main.dart';

void main() {
  testWidgets('StockPilotApp renders title shell', (WidgetTester tester) async {
    await tester.pumpWidget(const StockPilotApp());

    expect(find.byType(MaterialApp), findsNothing);
    expect(find.text('StockPilot Analyzer'), findsOneWidget);
  });
}
