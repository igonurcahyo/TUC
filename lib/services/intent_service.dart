import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:tuc/constants/api_constants.dart';
import 'package:tuc/models/intent_response.dart';

class IntentService {
  // Singleton pattern
  static final IntentService _instance = IntentService._internal();
  factory IntentService() => _instance;
  IntentService._internal();

  // HTTP Client with custom configurations
  late http.Client _client;

  void _initClient() {
    _client = http.Client();
  }

  /// Predict intent and entities from user text
  /// 
  /// Throws:
  /// - [SocketException] if network is unavailable
  /// - [TimeoutException] if request times out
  /// - [FormatException] if response is invalid JSON
  /// - [Exception] for other errors
  Future<IntentResponse> predictIntent(String text) async {
    try {
      _initClient();

      final response = await _client
          .post(
            Uri.parse(ApiConstants.predictUrl),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'text': text}),
          )
          .timeout(ApiConstants.requestTimeout);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
        return IntentResponse.fromJson(jsonData);
      } else {
        throw Exception(
          'Failed to predict intent: ${response.statusCode} - ${response.body}',
        );
      }
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Periksa koneksi Anda.');
    } on http.ClientException catch (e) {
      throw Exception('Gagal terhubung ke server: $e');
    } on FormatException catch (e) {
      throw Exception('Format response tidak valid: $e');
    } catch (e) {
      throw Exception('Error: $e');
    } finally {
      _client.close();
    }
  }

  /// Test connection to API
  Future<bool> testConnection() async {
    try {
      _initClient();
      final response = await _client
          .get(Uri.parse(ApiConstants.baseUrl))
          .timeout(const Duration(seconds: 5));
      _client.close();
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
