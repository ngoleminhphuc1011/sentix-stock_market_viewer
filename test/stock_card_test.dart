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

    testWidgets('adapts data and isPositive status dynamically when switching to 7D',
        (WidgetTester tester) async {
      final List<StockModel> stocks =
          await StockRepository.instance.getStockList();
      final appleModel = stocks.first; // 1D is negative (-4.78%), 7D is positive (+7.85%)

      final cardData1D = StockCardData.fromModel(appleModel, selectedTimeframe: '1D');
      expect(cardData1D.isPositive, isFalse);
      expect(cardData1D.dailyCombinedFormatted, contains('-\$9.51 (-4.78%)'));
      expect(cardData1D.dailyCombinedFormatted, isNot(contains('--')));
      expect(cardData1D.sentimentTextFormatted, contains('-0.62 Bearish'));

      final cardData7D = StockCardData.fromModel(appleModel, selectedTimeframe: '7D');
      expect(cardData7D.isPositive, isTrue);
      expect(cardData7D.dailyCombinedFormatted, contains('+\$14.20 (+7.85%)'));
      expect(cardData7D.sentimentTextFormatted, contains('+0.81 Bullish'));
    });

    testWidgets('renders expanded sentiment box when graph is expanded',
        (WidgetTester tester) async {
      final List<StockModel> stocks =
          await StockRepository.instance.getStockList();
      final appleCardData = StockCardData.fromModel(
        stocks.first,
        isGraphExpanded: true,
        selectedTimeframe: '7D',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StockCard(data: appleCardData),
          ),
        ),
      );

      expect(find.text('7D SENTIMENT'), findsOneWidget);
      expect(find.text('+0.81 Bullish'), findsOneWidget);
    });

    testWidgets('renders neutral unchanged stock card (MSFT) correctly',
        (WidgetTester tester) async {
      final List<StockModel> stocks =
          await StockRepository.instance.getStockList();
      final msftModel = stocks.firstWhere((s) => s.ticker == 'MSFT');
      final msftCardData = StockCardData.fromModel(msftModel);

      expect(msftCardData.trend, equals(StockTrend.neutral));
      expect(msftCardData.dailyCombinedFormatted, contains('\$0.00 (0.00%)'));
      expect(msftCardData.sentimentTextFormatted, contains('0.00 Neutral'));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StockCard(data: msftCardData),
          ),
        ),
      );

      expect(find.text('MSFT'), findsOneWidget);
      expect(find.text('Microsoft Corp / MSFT'), findsOneWidget);
      expect(find.text('0.00 Neutral'), findsOneWidget);

      final msftCardData7D = StockCardData.fromModel(msftModel, selectedTimeframe: '7D');
      expect(msftCardData7D.trend, equals(StockTrend.bullish));
      expect(msftCardData7D.dailyCombinedFormatted, contains('+\$18.40'));
      expect(msftCardData7D.sentimentTextFormatted, contains('+0.65 Bullish'));
    });
  });
}
