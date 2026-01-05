class DayHelper {
  /// Mapping from Indonesian day names to API format
  static const Map<String, String> dayToApiFormat = {
    'senin': 'SENIN',
    'selasa': 'SELASA',
    'rabu': 'RABU',
    'kamis': 'KAMIS',
    'jumat': 'JUMAT',
    'sabtu': 'SABTU',
    'minggu': 'MINGGU',
  };
  
  /// Mapping from DateTime weekday to Indonesian day name
  static const Map<int, String> weekdayToIndonesian = {
    DateTime.monday: 'SENIN',
    DateTime.tuesday: 'SELASA',
    DateTime.wednesday: 'RABU',
    DateTime.thursday: 'KAMIS',
    DateTime.friday: 'JUMAT',
    DateTime.saturday: 'SABTU',
    DateTime.sunday: 'MINGGU',
  };
  
  /// Get current day in API format (e.g., "SELASA")
  static String getCurrentDay() {
    final now = DateTime.now();
    return weekdayToIndonesian[now.weekday] ?? 'SENIN';
  }
  
  /// Extract day from WAKTU entity and convert to API format
  /// 
  /// Examples:
  /// - "selasa" -> "SELASA"
  /// - "hari rabu" -> "RABU"
  /// - "rabu" -> "RABU"
  /// - null or "" -> current day
  static String extractDay(String? waktuEntity) {
    if (waktuEntity == null || waktuEntity.isEmpty) {
      return getCurrentDay();
    }
    
    // Clean up the entity text
    final cleaned = waktuEntity.toLowerCase().trim();
    
    // Remove common prefixes and words
    String withoutPrefix = cleaned
        .replaceAll('hari ', '')
        .replaceAll('pada ', '')
        .replaceAll('di ', '')
        .replaceAll('hari', '')
        .trim();
    
    // Try to find matching day
    for (final entry in dayToApiFormat.entries) {
      if (withoutPrefix.contains(entry.key)) {
        return entry.value;
      }
    }
    
    // If no match found, return current day
    return getCurrentDay();
  }
  
  /// Get human-readable day name for display
  static String getDayDisplayName(String apiDay) {
    switch (apiDay) {
      case 'SENIN': return 'Senin';
      case 'SELASA': return 'Selasa';
      case 'RABU': return 'Rabu';
      case 'KAMIS': return 'Kamis';
      case 'JUMAT': return 'Jumat';
      case 'SABTU': return 'Sabtu';
      case 'MINGGU': return 'Minggu';
      default: return apiDay;
    }
  }
  
  /// Check if day string is valid
  static bool isValidDay(String day) {
    return dayToApiFormat.containsKey(day.toLowerCase()) ||
           weekdayToIndonesian.containsValue(day.toUpperCase());
  }
}
