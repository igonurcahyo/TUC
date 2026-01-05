import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuc/models/jadwal_item.dart';
import 'package:tuc/services/igracias_service.dart';

/// Service untuk caching jadwal kuliah dengan TTL 1 minggu
/// 
/// Cache structure in SharedPreferences:
/// - "jadwal_cache_{DAY}" : JSON list of JadwalItem
/// - "jadwal_cache_timestamp_{DAY}" : Unix timestamp (seconds)
class JadwalCacheService {
  // Singleton pattern
  static final JadwalCacheService _instance = JadwalCacheService._internal();
  factory JadwalCacheService() => _instance;
  JadwalCacheService._internal();

  static const String _cacheKeyPrefix = 'jadwal_cache_';
  static const String _timestampKeyPrefix = 'jadwal_cache_timestamp_';
  
  // TTL: 1 minggu = 7 hari = 604800 detik
  static const int _cacheTTLSeconds = 7 * 24 * 60 * 60; // 604800 seconds
  
  // List of valid days
  static const List<String> _allDays = [
    'SENIN', 'SELASA', 'RABU', 'KAMIS', 'JUMAT', 'SABTU', 'MINGGU'
  ];

  /// Get jadwal for specific day with cache
  /// 
  /// Flow:
  /// 1. Check cache validity (exists + not expired)
  /// 2. If valid, return cached data
  /// 3. If invalid/missing, fetch from API and cache it
  Future<List<JadwalItem>> getJadwal(String day) async {
    // Normalize day to uppercase
    final normalizedDay = day.toUpperCase();
    
    // Check if cache is valid
    final cachedData = await _getCachedJadwal(normalizedDay);
    if (cachedData != null) {
      return cachedData;
    }
    
    // Cache miss or expired - fetch from API
    return await _fetchAndCacheJadwal(normalizedDay);
  }

  /// Search jadwal by mata kuliah across all cached days
  /// 
  /// Used for get_ruangan intent
  /// Returns map: Day to List of JadwalItem
  Future<Map<String, List<JadwalItem>>> searchByMatkul(
    String matkul, {
    String? filterDay,
  }) async {
    final result = <String, List<JadwalItem>>{};
    
    // Determine which days to search
    final daysToSearch = filterDay != null 
        ? [filterDay.toUpperCase()] 
        : _allDays;
    
    for (final day in daysToSearch) {
      try {
        final jadwalItems = await getJadwal(day);
        
        // Filter by matkul
        final filtered = jadwalItems.where((item) {
          final subject = item.subject?.toLowerCase() ?? '';
          final matkulLower = matkul.toLowerCase();
          return subject.contains(matkulLower);
        }).toList();
        
        if (filtered.isNotEmpty) {
          result[day] = filtered;
        }
      } catch (e) {
        // Skip this day if error
        continue;
      }
    }
    
    return result;
  }

  /// Get all cached jadwal for all days (without fetching)
  /// 
  /// Used for offline scenarios or quick lookups
  Future<Map<String, List<JadwalItem>>> getAllCachedJadwal() async {
    final result = <String, List<JadwalItem>>{};
    
    for (final day in _allDays) {
      final cached = await _getCachedJadwal(day);
      if (cached != null) {
        result[day] = cached;
      }
    }
    
    return result;
  }

  /// Background warmup: fetch and cache commonly accessed days
  /// 
  /// Called on app startup to pre-populate cache
  /// Only fetches if cache is expired or missing
  Future<void> warmup() async {
    // Warmup today and tomorrow (based on current day)
    final now = DateTime.now();
    final todayIndex = now.weekday - 1; // Monday = 0
    final tomorrowIndex = (todayIndex + 1) % 7;
    
    final todayDay = _allDays[todayIndex];
    final tomorrowDay = _allDays[tomorrowIndex];
    
    // Fire and forget - don't await
    _fetchAndCacheJadwal(todayDay).catchError((_) => <JadwalItem>[]);
    _fetchAndCacheJadwal(tomorrowDay).catchError((_) => <JadwalItem>[]);
  }

  /// Clear all cached jadwal
  /// 
  /// Used for manual refresh or debugging
  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    
    for (final day in _allDays) {
      await prefs.remove('$_cacheKeyPrefix$day');
      await prefs.remove('$_timestampKeyPrefix$day');
    }
  }

  /// Clear cache for specific day
  Future<void> clearCacheForDay(String day) async {
    final prefs = await SharedPreferences.getInstance();
    final normalizedDay = day.toUpperCase();
    
    await prefs.remove('$_cacheKeyPrefix$normalizedDay');
    await prefs.remove('$_timestampKeyPrefix$normalizedDay');
  }

  // ==================== Private Methods ====================

  /// Get cached jadwal if exists and not expired
  Future<List<JadwalItem>?> _getCachedJadwal(String day) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Check if cache exists
      final cacheKey = '$_cacheKeyPrefix$day';
      final timestampKey = '$_timestampKeyPrefix$day';
      
      final cachedJson = prefs.getString(cacheKey);
      final timestamp = prefs.getInt(timestampKey);
      
      if (cachedJson == null || timestamp == null) {
        return null; // Cache doesn't exist
      }
      
      // Check if expired
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final age = now - timestamp;
      
      if (age > _cacheTTLSeconds) {
        // Expired - clear it
        await prefs.remove(cacheKey);
        await prefs.remove(timestampKey);
        return null;
      }
      
      // Valid cache - parse and return
      final List<dynamic> jsonList = jsonDecode(cachedJson);
      return jsonList
          .map((json) => JadwalItem.fromJson(json as Map<String, dynamic>))
          .toList();
          
    } catch (e) {
      // Error reading cache - treat as cache miss
      return null;
    }
  }

  /// Fetch jadwal from API and cache it
  Future<List<JadwalItem>> _fetchAndCacheJadwal(String day) async {
    // Fetch from API
    final igraciasSvc = await IGraciasService.create();
    final jadwalItems = await igraciasSvc.getJadwal(day: day);
    
    // Cache the result
    await _saveToCache(day, jadwalItems);
    
    return jadwalItems;
  }

  /// Save jadwal to cache with current timestamp
  Future<void> _saveToCache(String day, List<JadwalItem> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Convert to JSON
      final jsonList = items.map((item) => item.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      
      // Save data and timestamp
      final cacheKey = '$_cacheKeyPrefix$day';
      final timestampKey = '$_timestampKeyPrefix$day';
      final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      
      await prefs.setString(cacheKey, jsonString);
      await prefs.setInt(timestampKey, timestamp);
      
    } catch (e) {
      // Ignore cache save errors - not critical
    }
  }

  /// Check if cache exists and is valid for a specific day
  Future<bool> isCacheValid(String day) async {
    final cached = await _getCachedJadwal(day);
    return cached != null;
  }

  /// Get cache age in seconds for a specific day
  /// Returns null if cache doesn't exist
  Future<int?> getCacheAge(String day) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final timestampKey = '$_timestampKeyPrefix$day';
      final timestamp = prefs.getInt(timestampKey);
      
      if (timestamp == null) return null;
      
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      return now - timestamp;
      
    } catch (e) {
      return null;
    }
  }
}
