import 'package:tuc/models/intent_response.dart';
import 'package:tuc/constants/api_constants.dart';
import 'package:tuc/services/jadwal_cache_service.dart';
import 'package:tuc/services/jadwal_formatter.dart';
import 'package:tuc/services/lms_service.dart';
import 'package:tuc/services/ruangan_formatter.dart';
import 'package:tuc/services/tugas_formatter.dart';
import 'package:tuc/utils/day_helper.dart';
import 'package:tuc/utils/time_helper.dart';

class ResponseGenerator {
  // Singleton pattern
  static final ResponseGenerator _instance = ResponseGenerator._internal();
  factory ResponseGenerator() => _instance;
  ResponseGenerator._internal();

  /// Generate bot response based on intent and entities
  Future<String> generateResponse(IntentResponse intentResponse) async {
    // Check confidence level
    if (intentResponse.confidence < ApiConstants.confidenceThreshold) {
      return _generateLowConfidenceResponse();
    }

    // Generate response based on intent
    switch (intentResponse.intent) {
      case 'get_jadwal':
        return await _generateJadwalResponse(intentResponse.entities);
      case 'get_tugas_untuk_mata_kuliah':
        return await _generateTugasResponse(intentResponse.entities);
      case 'get_info_dosen':
        return _generateDosenResponse(intentResponse.entities);
      case 'get_ruangan':
        return await _generateRuanganResponse(intentResponse.entities);
      default:
        return _generateUnknownIntentResponse();
    }
  }

  /// Generate response for jadwal intent (with cache)
  Future<String> _generateJadwalResponse(List<Entity> entities) async {
    final matkul = _findEntity(entities, 'MATKUL');
    final waktu = _findEntity(entities, 'WAKTU');
    final dosen = _findEntity(entities, 'NAMA_DOSEN');

    int retryCount = 0;
    const maxRetries = 1; // Retry once on auth failure
    
    while (retryCount <= maxRetries) {
      try {
        // Extract day from WAKTU entity (or use today if not provided)
        final day = DayHelper.extractDay(waktu);
        
        // Fetch jadwal from CACHE (with auto-fetch if expired)
        final cacheService = JadwalCacheService();
        final jadwalItems = await cacheService.getJadwal(day);
        
        // Format and return response
        return JadwalFormatter.formatJadwal(
          items: jadwalItems,
          day: day,
          filterMatkul: matkul,
          filterDosen: dosen,
        );
        
      } catch (e) {
        // Check if it's an auth error and we haven't retried yet
        if (e.toString().contains('401') || 
            e.toString().contains('Token akses tidak valid')) {
          if (retryCount < maxRetries) {
            retryCount++;
            // Wait a bit before retry
            await Future.delayed(const Duration(milliseconds: 500));
            continue; // Retry the loop
          }
        }
        
        // Handle errors gracefully (no retry or retry exhausted)
        return JadwalFormatter.formatError(e);
      }
    }
    
    // Should never reach here, but just in case
    return JadwalFormatter.formatError(Exception('Gagal mengambil jadwal setelah retry'));
  }

  /// Generate response for tugas intent
  Future<String> _generateTugasResponse(List<Entity> entities) async {
    final matkul = _findEntity(entities, 'MATKUL');
    final waktu = _findEntity(entities, 'WAKTU');

    int retryCount = 0;
    const maxRetries = 1; // Retry once on network/timeout errors
    
    while (retryCount <= maxRetries) {
      try {
        // 1. Parse time range from WAKTU entity
        final timeRange = TimeHelper.parseWaktuToRange(waktu);
        
        // 2. Fetch tasks from LMS
        final lmsService = LMSService();
        final tugasItems = await lmsService.getTugas(
          timesortfrom: timeRange.from,
          timesortto: timeRange.to,
          limitnum: 50, // Fetch more than needed, filter later
        );
        
        // 3. Format and return response
        return TugasFormatter.formatTugas(
          items: tugasItems,
          filterMatkul: matkul,
          limitNum: 10, // Show max 10 when no filter
        );
        
      } catch (e) {
        // Check if it's a network/timeout error and we haven't retried yet
        if (e.toString().contains('Timeout') || 
            e.toString().contains('koneksi') ||
            e.toString().contains('network')) {
          if (retryCount < maxRetries) {
            retryCount++;
            // Wait a bit before retry
            await Future.delayed(const Duration(milliseconds: 500));
            continue; // Retry the loop
          }
        }
        
        // Handle errors gracefully (no retry or retry exhausted)
        return TugasFormatter.formatError(e);
      }
    }
    
    // Should never reach here, but just in case
    return TugasFormatter.formatError(Exception('Gagal mengambil tugas setelah retry'));
  }

  /// Generate response for dosen info intent
  String _generateDosenResponse(List<Entity> entities) {
    final dosen = _findEntity(entities, 'NAMA_DOSEN');
    final matkul = _findEntity(entities, 'MATKUL');

    String response = 'Baik, saya akan mencarikan informasi dosen';

    if (dosen != null) {
      response += ' $dosen';
    }

    if (matkul != null) {
      response += ' untuk mata kuliah $matkul';
    }

    response += '.\n\n';
    response += '👨‍🏫 [Fitur ini akan segera tersedia setelah integrasi dengan sistem LMS Telkom University]';

    // Add example of what will be shown later
    response += '\n\n';
    response += 'Nantinya Anda akan melihat informasi seperti:\n';
    response += '• Nama lengkap dosen\n';
    response += '• Email kontak\n';
    response += '• Mata kuliah yang diampu\n';
    response += '• Jadwal konsultasi';

    return response;
  }

  /// Generate response for ruangan info intent
  Future<String> _generateRuanganResponse(List<Entity> entities) async {
    final matkul = _findEntity(entities, 'MATKUL');
    final waktu = _findEntity(entities, 'WAKTU');
    
    // MATKUL is required for this intent
    if (matkul == null || matkul.isEmpty) {
      return '🏢 *Informasi Ruangan*\n\n'
             'Silakan sebutkan mata kuliah yang ingin Anda cari ruangannya.\n\n'
             'Contoh:\n'
             '• "dimana kuliah PBO?"\n'
             '• "ruangan pengolahan bahasa alami"\n'
             '• "kuliah machine learning di mana?"';
    }

    int retryCount = 0;
    const maxRetries = 1; // Retry once on errors
    
    while (retryCount <= maxRetries) {
      try {
        // Extract day filter if provided
        final day = waktu != null ? DayHelper.extractDay(waktu) : null;
        
        // Search jadwal by matkul from cache
        final cacheService = JadwalCacheService();
        final results = await cacheService.searchByMatkul(
          matkul,
          filterDay: day,
        );
        
        // Format and return response
        return RuanganFormatter.formatRuangan(
          results: results,
          matkul: matkul,
        );
        
      } catch (e) {
        // Check if it's an auth error and we haven't retried yet
        if (e.toString().contains('401') || 
            e.toString().contains('Token akses tidak valid')) {
          if (retryCount < maxRetries) {
            retryCount++;
            // Wait a bit before retry
            await Future.delayed(const Duration(milliseconds: 500));
            continue; // Retry the loop
          }
        }
        
        // Handle errors gracefully (no retry or retry exhausted)
        return RuanganFormatter.formatError(e, matkul);
      }
    }
    
    // Should never reach here, but just in case
    return RuanganFormatter.formatError(
      Exception('Gagal mencari ruangan setelah retry'),
      matkul,
    );
  }

  /// Generate response for low confidence
  String _generateLowConfidenceResponse() {
    return 'Maaf, saya kurang memahami pertanyaan Anda. 🤔\n\n'
        'Bisakah Anda menjelaskan lebih detail?\n\n'
        'Saya dapat membantu Anda dengan:\n'
        '• Jadwal kuliah\n'
        '• Tugas mata kuliah\n'
        '• Informasi dosen\n'
        '• Informasi ruangan';
  }

  /// Generate response for unknown intent
  String _generateUnknownIntentResponse() {
    return 'Maaf, saya hanya dapat membantu dengan informasi berikut:\n\n'
        '📚 Jadwal kuliah\n'
        '📝 Tugas mata kuliah\n'
        '👨‍🏫 Informasi dosen\n'
        '🏢 Informasi ruangan\n\n'
        'Silakan tanyakan salah satu dari topik di atas!';
  }

  /// Generate error response
  String generateErrorResponse(String error) {
    if (error.contains('koneksi') || error.contains('internet')) {
      return '❌ Maaf, terjadi kesalahan koneksi.\n\n'
          'Pastikan Anda terhubung dengan internet dan coba lagi.';
    }

    return '❌ Maaf, terjadi kesalahan saat memproses permintaan Anda.\n\n'
        'Silakan coba lagi dalam beberapa saat.';
  }

  /// Find entity by type from list of entities
  String? _findEntity(List<Entity> entities, String entityType) {
    try {
      return entities.firstWhere((e) => e.entity == entityType).text;
    } catch (e) {
      return null;
    }
  }
}
