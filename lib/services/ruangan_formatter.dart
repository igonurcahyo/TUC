import 'package:tuc/models/jadwal_item.dart';
import 'package:tuc/utils/day_helper.dart';

/// Formatter untuk intent get_ruangan
/// 
/// Menampilkan lokasi ruangan untuk mata kuliah tertentu
class RuanganFormatter {
  /// Format ruangan response from search results
  /// 
  /// [results] - Map of Day to List of JadwalItem
  /// [matkul] - Mata kuliah yang dicari (untuk display)
  static String formatRuangan({
    required Map<String, List<JadwalItem>> results,
    required String matkul,
  }) {
    // Check if no results
    if (results.isEmpty) {
      return _formatNoRuangan(matkul);
    }
    
    // Count total schedules
    int totalSchedules = 0;
    for (final items in results.values) {
      totalSchedules += items.length;
    }
    
    // Build response header
    String response = '🏢 *Lokasi Kuliah: ${matkul.toUpperCase()}*\n';
    response += 'Total: $totalSchedules jadwal\n\n';
    
    // Sort days by weekday order
    final sortedDays = results.keys.toList()
      ..sort((a, b) {
        final orderA = _getDayOrder(a);
        final orderB = _getDayOrder(b);
        return orderA.compareTo(orderB);
      });
    
    // Format each day
    for (int i = 0; i < sortedDays.length; i++) {
      final day = sortedDays[i];
      final items = results[day]!;
      
      response += _formatDaySection(day, items);
      
      // Add separator between days (except last)
      if (i < sortedDays.length - 1) {
        response += '━━━━━━━━━━━━━━━\n\n';
      }
    }
    
    return response.trim();
  }

  /// Format single day section
  static String _formatDaySection(String day, List<JadwalItem> items) {
    final dayName = DayHelper.getDayDisplayName(day);
    String result = '📅 *Hari $dayName*\n\n';
    
    // Sort items by start time
    items.sort((a, b) {
      final timeA = a.startHour ?? '';
      final timeB = b.startHour ?? '';
      return timeA.compareTo(timeB);
    });
    
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      result += _formatSingleItem(item);
      
      // Add spacing between items in same day (except last)
      if (i < items.length - 1) {
        result += '\n';
      }
    }
    
    result += '\n';
    return result;
  }

  /// Format single jadwal item with focus on room info
  static String _formatSingleItem(JadwalItem item) {
    String result = '';
    
    // Time (prominent)
    if (item.formattedStartTime != null && item.formattedEndTime != null) {
      result += '⏰ *${item.formattedStartTime} - ${item.formattedEndTime}*\n';
    }
    
    // Room (most important for this intent)
    if (item.roomName != null && item.roomName!.isNotEmpty) {
      result += '🏢 Ruangan: *${item.roomName}*\n';
    } else {
      result += '🏢 Ruangan: *(Belum ditentukan)*\n';
    }
    
    // Course name (for context)
    if (item.courseName != null) {
      result += '📚 ${item.courseName}\n';
    }
    
    // Class
    if (item.className != null) {
      result += '👥 Kelas: ${item.className}\n';
    }
    
    // Lecturer
    if (item.lecturerCode != null) {
      result += '👨‍🏫 Dosen: ${item.lecturerCode}\n';
    }
    
    // Status (if not TETAP, show warning)
    if (item.scheduleStatus != null && item.scheduleStatus != 'TETAP') {
      result += '⚠️ Status: ${item.scheduleStatus}\n';
    }
    
    return result;
  }

  /// Format message when no room info found
  static String _formatNoRuangan(String matkul) {
    return '🏢 *Lokasi Kuliah: ${matkul.toUpperCase()}*\n\n'
           '❌ Tidak ditemukan jadwal untuk mata kuliah ini.\n\n'
           'Kemungkinan:\n'
           '• Nama mata kuliah tidak cocok (coba gunakan kata kunci lain)\n'
           '• Mata kuliah tidak ada dalam jadwal Anda\n'
           '• Cache jadwal belum terisi (coba query jadwal dulu)';
  }

  /// Format error message
  static String formatError(dynamic error, String matkul) {
    final errorStr = error.toString().toLowerCase();
    
    // Network errors
    if (errorStr.contains('koneksi') || errorStr.contains('internet')) {
      return '❌ *Tidak Ada Koneksi Internet*\n\n'
             'Tidak dapat mengambil informasi ruangan untuk *$matkul*.\n'
             'Pastikan Anda terhubung dengan internet dan coba lagi.';
    }
    
    // Timeout errors
    if (errorStr.contains('timeout')) {
      return '❌ *Server Tidak Merespon*\n\n'
             'Server iGracias sedang sibuk. '
             'Silakan coba lagi dalam beberapa saat.';
    }
    
    // Auth errors
    if (errorStr.contains('401') || errorStr.contains('token')) {
      return '❌ *Sesi Berakhir*\n\n'
             'Sesi Anda telah berakhir. Sedang mencoba login ulang...\n\n'
             'Silakan coba query Anda lagi.';
    }
    
    // Generic error
    return '❌ *Terjadi Kesalahan*\n\n'
           'Maaf, terjadi kesalahan saat mencari informasi ruangan untuk *$matkul*.\n\n'
           'Silakan coba lagi.';
  }

  // Helper: Get day order for sorting (SENIN=0, MINGGU=6)
  static int _getDayOrder(String day) {
    const days = ['SENIN', 'SELASA', 'RABU', 'KAMIS', 'JUMAT', 'SABTU', 'MINGGU'];
    final index = days.indexOf(day.toUpperCase());
    return index >= 0 ? index : 999; // Unknown days go to end
  }
}
