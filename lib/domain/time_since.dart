/// How long ago a day was, in the units it is said in.
sealed class TimeSince {
  const TimeSince();
}

final class SinceToday extends TimeSince {
  const SinceToday();
}

final class SinceYesterday extends TimeSince {
  const SinceYesterday();
}

final class SinceDays extends TimeSince {
  const SinceDays(this.days);

  final int days;

  @override
  bool operator ==(Object other) => other is SinceDays && other.days == days;

  @override
  int get hashCode => days.hashCode;
}

final class SinceWeeks extends TimeSince {
  const SinceWeeks(this.weeks);

  final int weeks;

  @override
  bool operator ==(Object other) => other is SinceWeeks && other.weeks == weeks;

  @override
  int get hashCode => weeks.hashCode;
}

/// So long ago that the date is said.
final class SinceDate extends TimeSince {
  const SinceDate(this.date);

  final DateTime date;

  @override
  bool operator ==(Object other) => other is SinceDate && other.date == date;

  @override
  int get hashCode => date.hashCode;
}

/// Measures how long before [today], a moment in the phone's own time, the day
/// [date] was.
TimeSince measureTimeSince(DateTime date, DateTime today) {
  final days = DateTime.utc(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime.utc(date.year, date.month, date.day)).inDays;
  if (days <= 0) return const SinceToday();
  if (days == 1) return const SinceYesterday();
  if (days < 14) return SinceDays(days);
  if (days < 60) return SinceWeeks(days ~/ 7);
  return SinceDate(date);
}
