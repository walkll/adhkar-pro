/// Calendar and time-of-day helper functions used across Adhkar Pro.

/// Returns today's local date normalized to midnight (`00:00:00`).
DateTime get todayMidnight {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

/// Returns `true` when [a] and [b] fall on the same local calendar day.
bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Returns `true` when the current hour is between 4:00 AM and 11:59 AM.
bool isMorning([DateTime? now]) {
  final hour = (now ?? DateTime.now()).hour;
  return hour >= 4 && hour < 12;
}

/// Returns `true` when the current hour is between 4:00 PM and 9:59 PM.
bool isEvening([DateTime? now]) {
  final hour = (now ?? DateTime.now()).hour;
  return hour >= 16 && hour < 22;
}

/// Returns a time-period key: `'morning' | 'afternoon' | 'evening' | 'night'`.
String getGreetingKey([DateTime? now]) {
  final hour = (now ?? DateTime.now()).hour;
  if (hour >= 4 && hour < 12) {
    return 'morning';
  }
  if (hour >= 12 && hour < 16) {
    return 'afternoon';
  }
  if (hour >= 16 && hour < 22) {
    return 'evening';
  }
  return 'night';
}

/// Returns a localized Arabic greeting matching [getGreetingKey].
String getArabicGreeting([DateTime? now]) {
  switch (getGreetingKey(now)) {
    case 'morning':
      return 'صباح الخير والبركة';
    case 'afternoon':
      return 'طاب يومك بذكر الله';
    case 'evening':
      return 'مساء الخير والسكينة';
    case 'night':
    default:
      return 'طابت ليلتك بذكر الله';
  }
}
