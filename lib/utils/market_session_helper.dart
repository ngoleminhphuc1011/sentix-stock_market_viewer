import 'package:flutter/material.dart';
import 'app_color_locker.dart';

/// Market session states for US Equities (NYSE / NASDAQ)
enum MarketSessionState {
  open,
  preMarket,
  afterHours,
  closed,
}

/// Immutable data snapshot holding countdown components and market state
class MarketCountdownData {
  final MarketSessionState state;
  final String statusLabel;
  final String actionDescription;
  final Color statusColor;
  final int days;
  final int hours;
  final int minutes;
  final int seconds;
  final DateTime easternTime;

  const MarketCountdownData({
    required this.state,
    required this.statusLabel,
    required this.actionDescription,
    required this.statusColor,
    required this.days,
    required this.hours,
    required this.minutes,
    required this.seconds,
    required this.easternTime,
  });

  String get formattedDays => days.toString().padLeft(2, '0');
  String get formattedHours => hours.toString().padLeft(2, '0');
  String get formattedMinutes => minutes.toString().padLeft(2, '0');
  String get formattedSeconds => seconds.toString().padLeft(2, '0');
}

/// Helper calculating real-time US Eastern Time (ET) session state & countdown to next bell
class MarketSessionHelper {
  MarketSessionHelper._();

  /// Calculates US Eastern Time (ET/EDT) from UTC
  static DateTime getEasternTime([DateTime? customUtc]) {
    final utc = customUtc ?? DateTime.now().toUtc();
    final bool isDst = _isUsDaylightSavingTime(utc);
    final int offsetHours = isDst ? -4 : -5;
    return utc.add(Duration(hours: offsetHours));
  }

  /// Calculates the current market session state and remaining time to the next transition
  static MarketCountdownData getMarketCountdown([DateTime? nowLocal]) {
    final utc = (nowLocal ?? DateTime.now()).toUtc();
    final et = getEasternTime(utc);

    final int weekday = et.weekday; // 1 = Monday, 7 = Sunday
    final int currentMinuteOfDay = et.hour * 60 + et.minute;

    // Standard US Trading Hours (in minutes from midnight ET)
    const int preMarketStart = 4 * 60; // 04:00 AM ET (240)
    const int marketOpen = 9 * 60 + 30; // 09:30 AM ET (570)
    const int marketClose = 16 * 60; // 04:00 PM ET (960)
    const int afterHoursEnd = 20 * 60; // 08:00 PM ET (1200)

    final bool isWeekend = (weekday == DateTime.saturday || weekday == DateTime.sunday);

    if (isWeekend) {
      // Calculate target to Monday 09:30 AM ET (570 mins)
      final int daysUntilMonday = (weekday == DateTime.saturday) ? 2 : 1;
      final int totalMinutesLeft = (daysUntilMonday * 24 * 60) + (marketOpen - currentMinuteOfDay);
      final int totalSecondsLeft = (totalMinutesLeft * 60) - et.second;
      final diff = Duration(seconds: totalSecondsLeft);

      return _createSnapshot(
        state: MarketSessionState.closed,
        statusLabel: 'MARKET CLOSED',
        actionDescription: 'Opens in',
        statusColor: AppColorLocker.charcoalRed,
        difference: diff,
        easternTime: et,
      );
    }

    // Weekday: Monday through Friday
    if (currentMinuteOfDay < preMarketStart) {
      // Overnight (00:00 - 04:00 ET) -> Target 04:00 AM Pre-Market (240 mins)
      final int totalSecondsLeft = ((preMarketStart - currentMinuteOfDay) * 60) - et.second;
      final diff = Duration(seconds: totalSecondsLeft);
      return _createSnapshot(
        state: MarketSessionState.closed,
        statusLabel: 'MARKET CLOSED',
        actionDescription: 'Pre-Market in',
        statusColor: AppColorLocker.charcoalRed,
        difference: diff,
        easternTime: et,
      );
    } else if (currentMinuteOfDay < marketOpen) {
      // Pre-Market (04:00 - 09:30 ET) -> Target 09:30 AM Regular Open (570 mins)
      final int totalSecondsLeft = ((marketOpen - currentMinuteOfDay) * 60) - et.second;
      final diff = Duration(seconds: totalSecondsLeft);
      return _createSnapshot(
        state: MarketSessionState.preMarket,
        statusLabel: 'PRE-MARKET',
        actionDescription: 'Opens in',
        statusColor: AppColorLocker.paleGold,
        difference: diff,
        easternTime: et,
      );
    } else if (currentMinuteOfDay < marketClose) {
      // Regular Trading Session (09:30 - 16:00 ET) -> Target 16:00 PM Regular Close (960 mins)
      final int totalSecondsLeft = ((marketClose - currentMinuteOfDay) * 60) - et.second;
      final diff = Duration(seconds: totalSecondsLeft);
      return _createSnapshot(
        state: MarketSessionState.open,
        statusLabel: 'MARKET OPEN',
        actionDescription: 'Closes in',
        statusColor: AppColorLocker.neonGreen,
        difference: diff,
        easternTime: et,
      );
    } else if (currentMinuteOfDay < afterHoursEnd) {
      // After-Hours (16:00 - 20:00 ET) -> Target 20:00 PM After-Hours End (1200 mins)
      final int totalSecondsLeft = ((afterHoursEnd - currentMinuteOfDay) * 60) - et.second;
      final diff = Duration(seconds: totalSecondsLeft);
      return _createSnapshot(
        state: MarketSessionState.afterHours,
        statusLabel: 'AFTER-HOURS',
        actionDescription: 'Session ends in',
        statusColor: AppColorLocker.titaniumGrey,
        difference: diff,
        easternTime: et,
      );
    } else {
      // Night (20:00 - 24:00 ET)
      if (weekday == DateTime.friday) {
        // Friday night -> Target Monday 09:30 AM ET
        final int totalMinutesLeft = (2 * 24 * 60) + (24 * 60 - currentMinuteOfDay) + marketOpen;
        final int totalSecondsLeft = (totalMinutesLeft * 60) - et.second;
        final diff = Duration(seconds: totalSecondsLeft);
        return _createSnapshot(
          state: MarketSessionState.closed,
          statusLabel: 'MARKET CLOSED',
          actionDescription: 'Opens in',
          statusColor: AppColorLocker.charcoalRed,
          difference: diff,
          easternTime: et,
        );
      } else {
        // Target Next Day 04:00 AM ET
        final int totalMinutesLeft = (24 * 60 - currentMinuteOfDay) + preMarketStart;
        final int totalSecondsLeft = (totalMinutesLeft * 60) - et.second;
        final diff = Duration(seconds: totalSecondsLeft);
        return _createSnapshot(
          state: MarketSessionState.closed,
          statusLabel: 'MARKET CLOSED',
          actionDescription: 'Pre-Market in',
          statusColor: AppColorLocker.charcoalRed,
          difference: diff,
          easternTime: et,
        );
      }
    }
  }

  static MarketCountdownData _createSnapshot({
    required MarketSessionState state,
    required String statusLabel,
    required String actionDescription,
    required Color statusColor,
    required Duration difference,
    required DateTime easternTime,
  }) {
    final Duration safeDiff = difference.isNegative ? Duration.zero : difference;
    final int days = safeDiff.inDays;
    final int hours = safeDiff.inHours % 24;
    final int minutes = safeDiff.inMinutes % 60;
    final int seconds = safeDiff.inSeconds % 60;

    return MarketCountdownData(
      state: state,
      statusLabel: statusLabel,
      actionDescription: actionDescription,
      statusColor: statusColor,
      days: days,
      hours: hours,
      minutes: minutes,
      seconds: seconds,
      easternTime: easternTime,
    );
  }

  /// US Daylight Saving Time Rule: 2nd Sunday in March to 1st Sunday in November
  static bool _isUsDaylightSavingTime(DateTime utc) {
    final int month = utc.month;
    if (month < 3 || month > 11) return false;
    if (month > 3 && month < 11) return true;

    if (month == 3) {
      // Second Sunday in March (after 07:00 UTC)
      final int secondSunday = 14 - ((DateTime.utc(utc.year, 3, 1).weekday % 7) + 6) % 7;
      if (utc.day < secondSunday) return false;
      if (utc.day > secondSunday) return true;
      return utc.hour >= 7;
    } else {
      // First Sunday in November (before 06:00 UTC)
      final int firstSunday = 7 - ((DateTime.utc(utc.year, 11, 1).weekday % 7) + 6) % 7;
      if (utc.day < firstSunday) return true;
      if (utc.day > firstSunday) return false;
      return utc.hour < 6;
    }
  }
}
