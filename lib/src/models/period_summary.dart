import 'dhikr.dart';

enum HistoryPeriod { daily, weekly, monthly, yearly }

class PeriodSummary {
  const PeriodSummary({required this.dhikr, required this.count});

  final Dhikr dhikr;
  final int count;
}

class DateRange {
  const DateRange({required this.start, required this.end});

  final DateTime start;
  final DateTime end;
}

int targetForPeriod(Dhikr dhikr, HistoryPeriod period, DateTime anchor) {
  final multiplier = switch (period) {
    HistoryPeriod.daily => 1,
    HistoryPeriod.weekly => 7,
    HistoryPeriod.monthly => DateTime(anchor.year, anchor.month + 1, 0).day,
    HistoryPeriod.yearly => DateTime(
      anchor.year + 1,
    ).difference(DateTime(anchor.year)).inDays,
  };
  return dhikr.targetCount * multiplier;
}
