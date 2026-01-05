import 'package:tuc/models/jadwal_item.dart';
import 'package:tuc/utils/day_helper.dart';

class JadwalFormatter {
  /// Format list of jadwal items into readable chat message
  /// 
  /// [items] - List of jadwal items to format
  /// [day] - Day in API format (e.g., "SELASA")
  /// [filterMatkul] - Optional: filter by course name/code
  /// [filterDosen] - Optional: filter by lecturer code
  static String formatJadwal({
    required List<JadwalItem> items,
    required String day,
    String? filterMatkul,
    String? filterDosen,
  }) {
    // Apply filters if provided
    var filteredItems = items;
    
    if (filterMatkul != null && filterMatkul.isNotEmpty) {
      filteredItems = filteredItems.where((item) {
        final subject = item.subject?.toLowerCase() ?? '';
        final matkul = filterMatkul.toLowerCase();
        return subject.contains(matkul);
      }).toList();
    }
    
    if (filterDosen != null && filterDosen.isNotEmpty) {
      filteredItems = filteredItems.where((item) {
        final lecturer = item.lecturerCode?.toLowerCase() ?? '';
        final dosen = filterDosen.toLowerCase();
        return lecturer.contains(dosen);
      }).toList();
    }
    
    // Check if no items after filtering
    if (filteredItems.isEmpty) {
      return _formatNoSchedule(day, filterMatkul, filterDosen);
    }
    
    // Build response message
    final dayName = DayHelper.getDayDisplayName(day);
    String response = '📅 *Jadwal Kuliah Hari $dayName*\n\n';
    
    // Sort by start time
    filteredItems.sort((a, b) {
      final timeA = a.startHour ?? '';
      final timeB = b.startHour ?? '';
      return timeA.compareTo(timeB);
    });
    
    for (int i = 0; i < filteredItems.length; i++) {
      final item = filteredItems[i];
      response += _formatSingleJadwal(item, i + 1);
      
      // Add separator between items (except for last item)
      if (i < filteredItems.length - 1) {
        response += '━━━━━━━━━━━━━━━\n\n';
      }
    }
    
    return response;
  }
  
  /// Format single jadwal item
  static String _formatSingleJadwal(JadwalItem item, int index) {
    String result = '';
    
    // Course name
    if (item.courseName != null) {
      result += '📚 *${item.courseName}*\n';
    }
    
    // Course code
    if (item.courseCode != null) {
      result += '   🔖 ${item.courseCode}\n';
    }
    
    // Time
    if (item.formattedStartTime != null && item.formattedEndTime != null) {
      result += '⏰ ${item.formattedStartTime} - ${item.formattedEndTime}\n';
    }
    
    // Room
    if (item.roomName != null) {
      result += '🏢 Ruangan: ${item.roomName}\n';
    }
    
    // Class
    if (item.className != null) {
      result += '👥 Kelas: ${item.className}\n';
    }
    
    // Lecturer
    if (item.lecturerCode != null) {
      result += '👨‍🏫 Dosen: ${item.lecturerCode}\n';
    }
    
    // Status
    if (item.scheduleStatus != null) {
      final statusEmoji = item.scheduleStatus == 'TETAP' ? '✅' : '⚠️';
      result += '$statusEmoji Status: ${item.scheduleStatus}\n';
    }
    
    result += '\n';
    return result;
  }
  
  /// Format message when no schedule found
  static String _formatNoSchedule(
    String day,
    String? filterMatkul,
    String? filterDosen,
  ) {
    final dayName = DayHelper.getDayDisplayName(day);
    
    String message = '📅 Jadwal Hari $dayName\n\n';
    
    if (filterMatkul != null || filterDosen != null) {
      message += '❌ Tidak ada jadwal ditemukan untuk kriteria:\n';
      if (filterMatkul != null) {
        message += '• Mata kuliah: $filterMatkul\n';
      }
      if (filterDosen != null) {
        message += '• Dosen: $filterDosen\n';
      }
      message += '\nCoba periksa ejaan atau gunakan kata kunci yang berbeda.';
    } else {
      message += '✨ Tidak ada jadwal kuliah pada hari ini.\n\n';
      message += 'Sepertinya Anda sedang libur atau tidak ada kelas yang dijadwalkan.';
    }
    
    return message;
  }
  
  /// Format error message based on exception type
  static String formatError(dynamic error) {
    final errorStr = error.toString();
    
    // Login/credentials errors
    if (errorStr.contains('Username atau password') ||
        errorStr.contains('IGRACIAS_UNAME') ||
        errorStr.contains('IGRACIAS_PW')) {
      return '❌ *Gagal Login*\n\n'
             'Username atau password tidak valid. '
             'Silakan periksa file konfigurasi (.env).';
    }
    
    // Token/session errors
    if (errorStr.contains('Token akses tidak valid') || 
        errorStr.contains('401')) {
      return '❌ *Sesi Berakhir*\n\n'
             'Sesi Anda telah berakhir. Sedang mencoba login ulang...\n\n'
             'Silakan coba query Anda lagi.';
    }
    
    // Network errors
    if (errorStr.contains('koneksi') || errorStr.contains('internet')) {
      return '❌ *Tidak Ada Koneksi Internet*\n\n'
             'Pastikan Anda terhubung dengan internet dan coba lagi.';
    }
    
    // Timeout errors
    if (errorStr.contains('Timeout')) {
      return '❌ *Server Tidak Merespon*\n\n'
             'Server iGracias sedang sibuk atau tidak merespon. '
             'Silakan coba beberapa saat lagi.';
    }
    
    // Config errors
    if (errorStr.contains('.env')) {
      return '❌ *Konfigurasi Tidak Lengkap*\n\n'
             'File konfigurasi tidak lengkap. Silakan hubungi administrator.';
    }
    
    // Generic error
    return '❌ *Terjadi Kesalahan*\n\n'
           'Maaf, terjadi kesalahan saat mengambil jadwal kuliah. '
           'Silakan coba lagi dalam beberapa saat.\n\n'
           'Detail: ${errorStr.length > 100 ? errorStr.substring(0, 100) + "..." : errorStr}';
  }
}
