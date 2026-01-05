import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:tuc/models/tugas_item.dart';

class LMSService {
  // Singleton pattern
  static final LMSService _instance = LMSService._internal();
  factory LMSService() => _instance;
  LMSService._internal();

  static const String baseUrl = 'https://lms.telkomuniversity.ac.id';
  static const String endpoint = '/webservice/rest/server.php';
  static const String wsFunction = 'core_calendar_get_action_events_by_timesort';
  
  /// Get LMS token from .env
  String get _token {
    final token = dotenv.env['LMS_PRIV_KEY'];
    if (token == null || token.isEmpty) {
      throw Exception('LMS_PRIV_KEY tidak ditemukan di file .env');
    }
    return token;
  }
  
  /// Fetch tasks/assignments from LMS
  /// 
  /// [timesortfrom] - Start timestamp (Unix)
  /// [timesortto] - End timestamp (Unix)
  /// [limitnum] - Max number of results (default: 50)
  /// 
  /// Returns list of TugasItem
  Future<List<TugasItem>> getTugas({
    required int timesortfrom,
    required int timesortto,
    int limitnum = 50,
  }) async {
    try {
      final url = '$baseUrl$endpoint';
      
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'content-type': 'application/x-www-form-urlencoded',
        },
        body: {
          'wstoken': _token,
          'wsfunction': wsFunction,
          'timesortfrom': timesortfrom.toString(),
          'timesortto': timesortto.toString(),
          'limitnum': limitnum.toString(),
          'moodlewsrestformat': 'json',
        },
      ).timeout(
        const Duration(seconds: 20),
        onTimeout: () {
          throw Exception('Timeout: LMS tidak merespon dalam 20 detik');
        },
      );
      
      if (response.statusCode == 200) {
        final dynamic jsonData = jsonDecode(response.body);
        
        // Check for error response from Moodle
        if (jsonData is Map && jsonData.containsKey('errorcode')) {
          throw Exception('LMS Error: ${jsonData['message'] ?? jsonData['errorcode']}');
        }
        
        // Parse response
        final lmsResponse = LMSTaskResponse.fromJson(jsonData as Map<String, dynamic>);
        
        return lmsResponse.events;
        
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        throw HttpException('Token LMS tidak valid atau telah kadaluarsa');
      } else {
        throw HttpException(
          'Error ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
      
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Periksa koneksi Anda.');
    } on FormatException catch (e) {
      throw Exception('Format response LMS tidak valid: $e');
    } on HttpException {
      rethrow;
    } catch (e) {
      throw Exception('Error saat mengambil tugas dari LMS: $e');
    }
  }
  
  /// Test connection to LMS API
  Future<bool> testConnection() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
      ).timeout(const Duration(seconds: 5));
      
      return response.statusCode < 500;
    } catch (e) {
      return false;
    }
  }
}
