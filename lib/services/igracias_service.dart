import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:tuc/models/jadwal_item.dart';
import 'package:tuc/services/auth_service.dart';

class IGraciasService {
  static const String baseUrl = 'https://mobile.telkomuniversity.ac.id';
  static const String jadwalEndpoint = '/students-auth/jadwal';
  
  final String bearerToken;
  final String studentId;
  
  IGraciasService({
    required this.bearerToken,
    required this.studentId,
  });
  
  /// Factory constructor to create service with authentication
  /// 
  /// This will automatically handle login if needed
  static Future<IGraciasService> create() async {
    final authService = AuthService();
    final profile = await authService.ensureAuthenticated();
    
    return IGraciasService(
      bearerToken: profile.authToken,
      studentId: profile.numberid,
    );
  }
  
  /// Fetch jadwal untuk hari tertentu
  /// 
  /// [day] format: SENIN, SELASA, RABU, etc. (uppercase)
  /// 
  /// Returns list of JadwalItem
  /// 
  /// Throws:
  /// - [SocketException] if network unavailable
  /// - [HttpException] if API returns error status
  /// - [FormatException] if response format invalid
  Future<List<JadwalItem>> getJadwal({required String day}) async {
    try {
      final url = '$baseUrl$jadwalEndpoint';
      
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'authorization': 'Bearer $bearerToken',
          'content-type': 'application/x-www-form-urlencoded',
          'host': 'mobile.telkomuniversity.ac.id',
          'user-agent': 'Dart/3.9 (dart:io)',
        },
        body: {
          'studentID': studentId,
          'day': day,
        },
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw Exception('Timeout: Server tidak merespon dalam 15 detik');
        },
      );
      
      if (response.statusCode == 200) {
        final dynamic jsonData = jsonDecode(response.body);
        
        // Check if response is the "Data tidak ditemukan" format
        if (jsonData is Map<String, dynamic> && jsonData.containsKey('message')) {
          // Empty schedule - return empty list
          return [];
        }
        
        // Normal response - list of jadwal items
        if (jsonData is List) {
          return jsonData
              .map((json) => JadwalItem.fromJson(json as Map<String, dynamic>))
              .toList();
        }
        
        // Unexpected format
        throw FormatException('Format response tidak dikenali: $jsonData');
            
      } else if (response.statusCode == 401) {
        // Clear auth cache and throw specific error for retry logic
        await AuthService().clearSession();
        throw HttpException('Token akses tidak valid atau telah kadaluarsa. Silakan login ulang.');
      } else if (response.statusCode == 404) {
        throw HttpException('Endpoint tidak ditemukan');
      } else {
        throw HttpException(
          'Error ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
      
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Periksa koneksi Anda.');
    } on FormatException catch (e) {
      throw Exception('Format response tidak valid: $e');
    } on HttpException {
      rethrow;
    } catch (e) {
      throw Exception('Error saat mengambil jadwal: $e');
    }
  }
  
  /// Test connection to iGracias API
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
