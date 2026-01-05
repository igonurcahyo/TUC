import 'package:tuc/models/tugas_item.dart';
import 'package:tuc/utils/time_helper.dart';

/// Formats LMS task data into readable chat messages
class TugasFormatter {
  /// Main formatting method for task list
  /// 
  /// Groups tasks by status (Overdue/Upcoming) and formats them
  /// into a user-friendly message with emojis and markdown links.
  /// 
  /// [items] - List of tasks to format
  /// [filterMatkul] - Optional course filter (MATKUL entity from intent)
  /// [limitNum] - Max tasks to show when no filter applied (default: 10)
  static String formatTugas({
    required List<TugasItem> items,
    String? filterMatkul,
    int limitNum = 10,
  }) {
    // 1. Filter by course if MATKUL provided
    var filteredItems = items;
    if (filterMatkul != null && filterMatkul.isNotEmpty) {
      filteredItems = items.where((item) {
        final fullname = item.course.fullname.toLowerCase();
        final shortname = item.course.shortname.toLowerCase();
        final matkul = filterMatkul.toLowerCase();
        return fullname.contains(matkul) || shortname.contains(matkul);
      }).toList();
    }

    // 2. Check if empty
    if (filteredItems.isEmpty) {
      return _formatNoTasks(filterMatkul);
    }

    // 3. Separate overdue vs upcoming tasks
    final overdueTasks = filteredItems.where((t) => t.overdue).toList();
    final upcomingTasks = filteredItems.where((t) => !t.overdue).toList();

    // 4. Sort both groups by deadline (earliest first)
    overdueTasks.sort((a, b) => a.timestart.compareTo(b.timestart));
    upcomingTasks.sort((a, b) => a.timestart.compareTo(b.timestart));

    // 5. Apply limit if no course filter (only for upcoming tasks)
    if (filterMatkul == null || filterMatkul.isEmpty) {
      // Always show all overdue tasks, but limit upcoming ones
      if (upcomingTasks.length > limitNum) {
        upcomingTasks.removeRange(limitNum, upcomingTasks.length);
      }
    }

    // 6. Build response in Option B format (grouped by status)
    final totalTasks = overdueTasks.length + upcomingTasks.length;
    String response = '📋 *Daftar Tugas*\n';
    response += 'Total: $totalTasks tugas\n\n';

    // Add overdue section if any
    if (overdueTasks.isNotEmpty) {
      response += '⚠️ *TUGAS TERLAMBAT* (${overdueTasks.length})\n\n';
      for (final task in overdueTasks) {
        response += _formatSingleTask(task, isOverdue: true);
        response += '\n';
      }
    }

    // Add upcoming section if any
    if (upcomingTasks.isNotEmpty) {
      // Add separator if there were overdue tasks
      if (overdueTasks.isNotEmpty) {
        response += '━━━━━━━━━━━━━━━\n\n';
      }
      response += '📅 *TUGAS MENDATANG* (${upcomingTasks.length})\n\n';
      for (final task in upcomingTasks) {
        response += _formatSingleTask(task, isOverdue: false);
        response += '\n';
      }
    }

    return response.trim();
  }

  /// Format a single task item with emoji, course, name, deadline, and link
  static String _formatSingleTask(TugasItem task, {required bool isOverdue}) {
    final emoji = isOverdue ? '⚠️' : '✅';
    String result = '$emoji *${task.courseName}*\n';
    result += '   📝 ${task.displayName}\n';
    result += '   📅 Deadline: ${TimeHelper.formatDeadline(task.deadline, isOverdue)}\n';

    // Add action link if available
    if (task.action != null && task.action!.url.isNotEmpty) {
      result += '   🔗 [${task.action!.name}](${task.action!.url})\n';
    }

    return result;
  }

  /// Format empty state message
  /// 
  /// Different messages for filtered vs unfiltered queries
  static String _formatNoTasks(String? filterMatkul) {
    if (filterMatkul != null && filterMatkul.isNotEmpty) {
      return '📋 Tidak ada tugas untuk mata kuliah *$filterMatkul*.';
    }
    return '✨ *Tidak ada tugas yang akan datang!*\n\nKamu sedang bebas tugas! 🎉';
  }

  /// Format error messages in user-friendly way
  /// 
  /// Handles different error types:
  /// - Invalid/missing LMS token
  /// - Network/connection errors
  /// - Timeout errors
  /// - Generic errors
  static String formatError(dynamic error) {
    final errorStr = error.toString().toLowerCase();

    // Check for specific error types
    if (errorStr.contains('lms_priv_key') || errorStr.contains('invalid token')) {
      return '❌ *Token LMS Tidak Valid*\n\n'
          'Token tidak ditemukan atau tidak valid. '
          'Silakan periksa konfigurasi .env file.';
    }

    if (errorStr.contains('koneksi') || errorStr.contains('connection') || 
        errorStr.contains('network')) {
      return '❌ *Tidak Ada Koneksi Internet*\n\n'
          'Pastikan Anda terhubung dengan internet dan coba lagi.';
    }

    if (errorStr.contains('timeout') || errorStr.contains('timed out')) {
      return '❌ *LMS Tidak Merespons*\n\n'
          'Server LMS sedang sibuk atau tidak merespons. '
          'Silakan coba lagi dalam beberapa saat.';
    }

    if (errorStr.contains('moodle') && errorStr.contains('error')) {
      return '❌ *Kesalahan Server LMS*\n\n'
          'Server LMS mengembalikan error. Silakan coba lagi nanti.';
    }

    // Generic error
    return '❌ *Terjadi Kesalahan*\n\n'
        'Maaf, terjadi kesalahan saat mengambil daftar tugas. '
        'Silakan coba lagi.';
  }
}
