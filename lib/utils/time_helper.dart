/// Time range with Unix timestamps
class TimeRange {
  final int from;
  final int to;
  
  TimeRange({required this.from, required this.to});
}

/// Utility class for time/date operations
class TimeHelper {
  /// Parse Indonesian time expression to Unix timestamp range
  /// 
  /// Supported expressions:
  /// - "hari ini" → Today 00:00 to 23:59
  /// - "minggu ini" → This Monday to Sunday
  /// - "minggu depan" → Next Monday to Sunday
  /// - "bulan ini" → 1st to last day of month
  /// - "bulan depan" → 1st to last day of next month
  /// - "terlambat"/"overdue" → 6 months ago to now
  /// - null/empty → Today to 3 months future (default)
  static TimeRange parseWaktuToRange(String? waktu) {
    if (waktu == null || waktu.isEmpty) {
      // Default: today to 3 months future
      return TimeRange(from: todayStart, to: threeMonthsFuture);
    }
    
    final waktuLower = waktu.toLowerCase();
    
    // Today
    if (waktuLower.contains('hari ini')) {
      return TimeRange(from: todayStart, to: todayEnd);
    }
    
    // This week
    if (waktuLower.contains('minggu ini')) {
      return TimeRange(from: weekStart, to: weekEnd);
    }
    
    // Next week
    if (waktuLower.contains('minggu depan')) {
      return TimeRange(from: nextWeekStart, to: nextWeekEnd);
    }
    
    // This month
    if (waktuLower.contains('bulan ini')) {
      return TimeRange(from: monthStart, to: monthEnd);
    }
    
    // Next month
    if (waktuLower.contains('bulan depan')) {
      return TimeRange(from: nextMonthStart, to: nextMonthEnd);
    }
    
    // Overdue/late tasks
    if (waktuLower.contains('terlambat') || waktuLower.contains('overdue')) {
      // Past 6 months to now (to catch overdue tasks)
      return TimeRange(from: sixMonthsAgo, to: now);
    }
    
    // Default: today to 3 months
    return TimeRange(from: todayStart, to: threeMonthsFuture);
  }
  
  /// Format deadline as Indonesian readable string
  /// 
  /// Examples:
  /// - "Senin, 15 Januari 2025, 14:30"
  /// - "Rabu, 17 Desember 2024, 23:59 (TERLAMBAT)"
  /// - "Jumat, 10 Januari 2025, 16:00 (2 hari lagi)"
  static String formatDeadline(DateTime deadline, bool isOverdue) {
    final now = DateTime.now();
    final difference = deadline.difference(now);
    
    // Bahasa Indonesia day names
    const dayNames = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    const monthNames = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    
    final dayName = dayNames[deadline.weekday - 1];
    final monthName = monthNames[deadline.month - 1];
    
    // Format: "Rabu, 17 Desember 2024, 23:59"
    final formatted = '$dayName, ${deadline.day} $monthName ${deadline.year}, '
                     '${deadline.hour.toString().padLeft(2, '0')}:'
                     '${deadline.minute.toString().padLeft(2, '0')}';
    
    if (isOverdue) {
      return '$formatted (TERLAMBAT)';
    }
    
    // Add relative time for upcoming tasks
    if (difference.inHours < 24) {
      final hours = difference.inHours;
      if (hours <= 0) {
        return '$formatted (segera!)';
      }
      return '$formatted ($hours jam lagi)';
    } else if (difference.inDays < 7) {
      final days = difference.inDays;
      return '$formatted ($days hari lagi)';
    }
    
    return formatted;
  }
  
  // Helper getters for time ranges (all return Unix timestamps)
  
  /// Start of today (00:00:00)
  static int get todayStart {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    return start.millisecondsSinceEpoch ~/ 1000;
  }
  
  /// End of today (23:59:59)
  static int get todayEnd {
    final now = DateTime.now();
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return end.millisecondsSinceEpoch ~/ 1000;
  }
  
  /// Start of current week (Monday 00:00)
  static int get weekStart {
    final now = DateTime.now();
    final weekday = now.weekday; // 1 = Monday, 7 = Sunday
    final daysToMonday = weekday - 1;
    final monday = now.subtract(Duration(days: daysToMonday));
    final start = DateTime(monday.year, monday.month, monday.day);
    return start.millisecondsSinceEpoch ~/ 1000;
  }
  
  /// End of current week (Sunday 23:59)
  static int get weekEnd {
    final now = DateTime.now();
    final weekday = now.weekday;
    final daysToSunday = 7 - weekday;
    final sunday = now.add(Duration(days: daysToSunday));
    final end = DateTime(sunday.year, sunday.month, sunday.day, 23, 59, 59);
    return end.millisecondsSinceEpoch ~/ 1000;
  }
  
  /// Start of next week (Monday 00:00)
  static int get nextWeekStart {
    final now = DateTime.now();
    final weekday = now.weekday;
    final daysToNextMonday = 8 - weekday;
    final nextMonday = now.add(Duration(days: daysToNextMonday));
    final start = DateTime(nextMonday.year, nextMonday.month, nextMonday.day);
    return start.millisecondsSinceEpoch ~/ 1000;
  }
  
  /// End of next week (Sunday 23:59)
  static int get nextWeekEnd {
    final now = DateTime.now();
    final weekday = now.weekday;
    final daysToNextSunday = 14 - weekday;
    final nextSunday = now.add(Duration(days: daysToNextSunday));
    final end = DateTime(nextSunday.year, nextSunday.month, nextSunday.day, 23, 59, 59);
    return end.millisecondsSinceEpoch ~/ 1000;
  }
  
  /// Start of current month (1st 00:00)
  static int get monthStart {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    return start.millisecondsSinceEpoch ~/ 1000;
  }
  
  /// End of current month (last day 23:59)
  static int get monthEnd {
    final now = DateTime.now();
    final lastDay = DateTime(now.year, now.month + 1, 0);
    final end = DateTime(lastDay.year, lastDay.month, lastDay.day, 23, 59, 59);
    return end.millisecondsSinceEpoch ~/ 1000;
  }
  
  /// Start of next month (1st 00:00)
  static int get nextMonthStart {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month + 1, 1);
    return start.millisecondsSinceEpoch ~/ 1000;
  }
  
  /// End of next month (last day 23:59)
  static int get nextMonthEnd {
    final now = DateTime.now();
    final nextMonth = now.month + 1;
    final year = nextMonth > 12 ? now.year + 1 : now.year;
    final month = nextMonth > 12 ? 1 : nextMonth;
    final lastDay = DateTime(year, month + 1, 0);
    final end = DateTime(lastDay.year, lastDay.month, lastDay.day, 23, 59, 59);
    return end.millisecondsSinceEpoch ~/ 1000;
  }
  
  /// Three months from now
  static int get threeMonthsFuture {
    final now = DateTime.now();
    final future = DateTime(now.year, now.month + 3, now.day, 23, 59, 59);
    return future.millisecondsSinceEpoch ~/ 1000;
  }
  
  /// Six months ago
  static int get sixMonthsAgo {
    final now = DateTime.now();
    final past = DateTime(now.year, now.month - 6, now.day);
    return past.millisecondsSinceEpoch ~/ 1000;
  }
  
  /// Current Unix timestamp
  static int get now {
    return DateTime.now().millisecondsSinceEpoch ~/ 1000;
  }
}
