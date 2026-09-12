import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentix/core/models/stock_model.dart';
import 'package:sentix/features/home/widgets/stock_card.dart';
import 'package:sentix/repositories/stock_repository.dart';

void main() {
  group('StockCard Component Tests', () {
    testWidgets('renders StockCard widget correctly using StockRepository data',
        (WidgetTester tester) async {
      final List<StockModel> stocks =
          await StockRepository.instance.getStockList();
      final appleModel = stocks.first;
      final appleCardData = StockCardData.fromModel(appleModel);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StockCard(data: appleCardData),
          ),
        ),
      );

      expect(find.text(appleCardData.currentPrice), findsOneWidget);
      expect(find.text(appleCardData.dailyCombinedFormatted), findsOneWidget);
      expect(find.text(appleCardData.sentimentTextFormatted), findsOneWidget);
      expect(
        find.text('${appleCardData.companyName} / ${appleCardData.ticker}'),
        findsOneWidget,
      );
      expect(find.text('Forecast'), findsOneWidget);
    });

    testWidgets('triggers onPredictTap callback when Forecast button is pressed',
        (WidgetTester tester) async {
      bool predictTapped = false;
      final List<StockModel> stocks =
          await StockRepository.instance.getStockList();
      final appleCardData = StockCardData.fromModel(stocks.first);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StockCard(
              data: appleCardData,
              onPredictTap: () {
                predictTapped = true;
              },
            ),
          ),
        ),
      );

      final forecastFinder = find.text('Forecast');

      expect(forecastFinder, findsOneWidget);
      await tester.tap(forecastFinder);
      await tester.pump();

      expect(predictTapped, isTrue);
    });

    testWidgets('adapts data and isPositive status dynamically when switching to 5D (and 7D)',
        (WidgetTester tester) async {
      const testModel = StockModel(
        ticker: 'AAPL',
        companyName: 'Apple Inc',
        currentPrice: 189.84,
        dailyChange: -9.51,
        dailyChangePercent: -4.78,
        change5D: 14.20,
        changePercent5D: 7.85,
        change7D: 14.20,
        changePercent7D: 7.85,
        sentimentScore: -0.62,
        sentimentScore5D: 0.81,
        sentimentScore7D: 0.81,
        logoIcon: Icons.apple,
        timeframeSparklines: {
          '1D': [20.0, 5.0],
          '5D': [5.0, 24.0],
          '7D': [5.0, 24.0],
        },
      );

      final cardData1D = StockCardData.fromModel(testModel, selectedTimeframe: '1D');
      expect(cardData1D.isPositive, isFalse);
      expect(cardData1D.dailyCombinedFormatted, contains('-\$9.51 (-4.78%)'));
      expect(cardData1D.dailyCombinedFormatted, isNot(contains('--')));
      expect(cardData1D.sentimentTextFormatted, contains('-0.62 Bearish'));

      final cardData5D = StockCardData.fromModel(testModel, selectedTimeframe: '5D');
      expect(cardData5D.isPositive, isTrue);
      expect(cardData5D.dailyCombinedFormatted, contains('+\$14.20 (+7.85%)'));
      expect(cardData5D.sentimentTextFormatted, contains('+0.81 Bullish'));

      // Backward compatibility check for 7D
      final cardData7D = StockCardData.fromModel(testModel, selectedTimeframe: '7D');
      expect(cardData7D.isPositive, isTrue);
      expect(cardData7D.dailyCombinedFormatted, contains('+\$14.20 (+7.85%)'));
      expect(cardData7D.sentimentTextFormatted, contains('+0.81 Bullish'));
    });

    testWidgets('renders expanded sentiment box when graph is expanded',
        (WidgetTester tester) async {
      const testModel = StockModel(
        ticker: 'AAPL',
        companyName: 'Apple Inc',
        currentPrice: 189.84,
        dailyChange: -9.51,
        dailyChangePercent: -4.78,
        change5D: 14.20,
        changePercent5D: 7.85,
        sentimentScore: -0.62,
        sentimentScore5D: 0.81,
        logoIcon: Icons.apple,
        timeframeSparklines: {
          '1D': [20.0, 5.0],
          '5D': [5.0, 24.0],
        },
      );
      final appleCardData = StockCardData.fromModel(
        testModel,
        isGraphExpanded: true,
        selectedTimeframe: '5D',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StockCard(data: appleCardData),
          ),
        ),
      );

      expect(find.text('5D SENTIMENT'), findsOneWidget);
      expect(find.text('+0.81 Bullish'), findsOneWidget);
    });

    testWidgets('renders neutral unchanged stock card correctly',
        (WidgetTester tester) async {
      const neutralModel = StockModel(
        ticker: 'FLAT',
        companyName: 'Flat Corp',
        currentPrice: 100.00,
        dailyChange: 0.00,
        dailyChangePercent: 0.00,
        change5D: 18.40,
        changePercent5D: 4.52,
        sentimentScore: 0.00,
        sentimentScore5D: 0.65,
        logoIcon: Icons.show_chart_rounded,
        timeframeSparklines: {
          '1D': [100.0, 100.0],
          '5D': [12.0, 25.0],
        },
      );
      final neutralCardData = StockCardData.fromModel(neutralModel);

      expect(neutralCardData.trend, equals(StockTrend.neutral));
      expect(neutralCardData.dailyCombinedFormatted, contains('\$0.00 (0.00%)'));
      expect(neutralCardData.sentimentTextFormatted, contains('0.00 Neutral'));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StockCard(data: neutralCardData),
          ),
        ),
      );

      expect(find.text('Flat Corp / FLAT'), findsOneWidget);
      expect(find.text('0.00 Neutral'), findsOneWidget);

      final neutralCardData5D = StockCardData.fromModel(neutralModel, selectedTimeframe: '5D');
      expect(neutralCardData5D.trend, equals(StockTrend.bullish));
      expect(neutralCardData5D.dailyCombinedFormatted, contains('+\$18.40'));
      expect(neutralCardData5D.sentimentTextFormatted, contains('+0.65 Bullish'));
    });
  });
}
