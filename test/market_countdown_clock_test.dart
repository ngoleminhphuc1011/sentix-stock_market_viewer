import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentix/features/home/widgets/market_countdown_clock.dart';
import 'package:sentix/utils/market_session_helper.dart';

void main() {
  group('MarketSessionHelper Tests', () {
    test('calculates correct session during regular trading hours (Wednesday 14:00 ET)', () {
      // 2026-09-02 (Wed) 18:00 UTC = 14:00 EDT (Market Open)
      final wednesdayOpen = DateTime.utc(2026, 9, 2, 18, 0, 0);
      final data = MarketSessionHelper.getMarketCountdown(wednesdayOpen);

      expect(data.state, equals(MarketSessionState.open));
      expect(data.statusLabel, equals('MARKET OPEN'));
      expect(data.actionDescription, equals('Closes in'));
      expect(data.hours, equals(2)); // Closes at 16:00 ET -> 2 hours left
      expect(data.minutes, equals(0));
    });

    test('calculates correct session during pre-market (Wednesday 08:00 ET)', () {
      // 2026-09-02 (Wed) 12:00 UTC = 08:00 EDT (Pre-Market)
      final wednesdayPreMarket = DateTime.utc(2026, 9, 2, 12, 0, 0);
      final data = MarketSessionHelper.getMarketCountdown(wednesdayPreMarket);

      expect(data.state, equals(MarketSessionState.preMarket));
      expect(data.statusLabel, equals('PRE-MARKET'));
      expect(data.actionDescription, equals('Opens in'));
      expect(data.hours, equals(1)); // Opens at 09:30 ET -> 1h 30m left
      expect(data.minutes, equals(30));
    });

    test('calculates correct session during weekend (Saturday 12:00 ET)', () {
      // 2026-09-05 (Sat) 16:00 UTC = 12:00 EDT (Weekend Closed)
      final saturdayClosed = DateTime.utc(2026, 9, 5, 16, 0, 0);
      final data = MarketSessionHelper.getMarketCountdown(saturdayClosed);

      expect(data.state, equals(MarketSessionState.closed));
      expect(data.statusLabel, equals('MARKET CLOSED'));
      expect(data.actionDescription, equals('Opens in'));
      expect(data.days, equals(1));
      expect(data.hours, equals(21));
      expect(data.minutes, equals(30));
    });

    test('calculates correct session during Sunday night (Sunday 22:00 ET)', () {
      // 2026-09-06 (Sun) 02:00 UTC (+1 day) = 22:00 EDT Sunday
      final sundayNight = DateTime.utc(2026, 9, 7, 2, 0, 0);
      final data = MarketSessionHelper.getMarketCountdown(sundayNight);

      expect(data.state, equals(MarketSessionState.closed));
      expect(data.statusLabel, equals('MARKET CLOSED'));
      expect(data.actionDescription, equals('Opens in'));
      expect(data.days, equals(0));
      expect(data.hours, equals(11));
      expect(data.minutes, equals(30));
    });

    test('calculates correct session on Friday night after 20:00 ET (Weekend rollover)', () {
      // 2026-09-04 (Fri) 21:00 EDT = 2026-09-05 01:00 UTC
      final fridayNight = DateTime.utc(2026, 9, 5, 1, 0, 0);
      final data = MarketSessionHelper.getMarketCountdown(fridayNight);

      expect(data.state, equals(MarketSessionState.closed));
      expect(data.statusLabel, equals('MARKET CLOSED'));
      expect(data.actionDescription, equals('Opens in'));
      expect(data.days, equals(2));
      expect(data.hours, equals(12));
      expect(data.minutes, equals(30));
    });

    test('calculates correct session on Monday market open bell (Monday 09:30 ET)', () {
      // 2026-09-07 (Mon) 13:30 UTC = 09:30 EDT (Market Open Bell)
      final mondayBell = DateTime.utc(2026, 9, 7, 13, 30, 0);
      final data = MarketSessionHelper.getMarketCountdown(mondayBell);

      expect(data.state, equals(MarketSessionState.open));
      expect(data.statusLabel, equals('MARKET OPEN'));
      expect(data.actionDescription, equals('Closes in'));
      expect(data.days, equals(0));
      expect(data.hours, equals(6));
      expect(data.minutes, equals(30));
    });
  });

  group('MarketCountdownClock Widget Tests', () {
    testWidgets('renders all 4 tiles (DAYS, HOURS, MINUTES, SECONDS) and status row',
        (WidgetTester tester) async {
      final customTime = DateTime.utc(2026, 9, 2, 18, 0, 0); // Open

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarketCountdownClock(customNow: customTime),
          ),
        ),
      );

      expect(find.text('MARKET OPEN'), findsOneWidget);
      expect(find.text('Closes in'), findsOneWidget);
      expect(find.text('NYSE (ET)'), findsOneWidget);

      expect(find.text('D'), findsOneWidget);
      expect(find.text('H'), findsOneWidget);
      expect(find.text('M'), findsOneWidget);
      expect(find.text('S'), findsOneWidget);
    });
  });
}
