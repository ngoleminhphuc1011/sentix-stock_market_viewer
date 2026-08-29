import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentix/features/home/widgets/stock_card.dart';

void main() {
  group('StockCard Component Tests', () {
    testWidgets('renders Apple Red Bearish stock card correctly', (WidgetTester tester) async {
      const appleData = StockCardData(
        ticker: 'AAPL',
        companyName: 'Apple Inc',
        currentPrice: '\$ 182.50',
        totalValue: '\$13,590.00',
        valueChange: '-2.5K',
        changePercent: '-10.35%',
        isPositive: false,
        logoIcon: Icons.apple,
        sparklinePoints: [20, 15, 10, 5],
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StockCard(data: appleData),
          ),
        ),
      );

      expect(find.text('-10.35%'), findsOneWidget);
      expect(find.text('\$ 182.50'), findsOneWidget);
      expect(find.text('\$13,590.00'), findsOneWidget);
      expect(find.text('-2.5K'), findsOneWidget);
      expect(find.text('Apple Inc / AAPL'), findsOneWidget);
      expect(find.text('Predict'), findsOneWidget);
    });

    testWidgets('triggers onPredictTap callback when Predict icon is pressed', (WidgetTester tester) async {
      bool predictTapped = false;
      const appleData = StockCardData(
        ticker: 'AAPL',
        companyName: 'Apple Inc',
        currentPrice: '\$ 182.50',
        totalValue: '\$13,590.00',
        valueChange: '-2.5K',
        changePercent: '-10.35%',
        isPositive: false,
        logoIcon: Icons.apple,
        sparklinePoints: [20, 15, 10, 5],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StockCard(
              data: appleData,
              onPredictTap: () {
                predictTapped = true;
              },
            ),
          ),
        ),
      );

      final predictFinder = find.text('Predict');

      expect(predictFinder, findsOneWidget);
      await tester.tap(predictFinder);
      await tester.pump();

      expect(predictTapped, isTrue);
    });
  });
}
