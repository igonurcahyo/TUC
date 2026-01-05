import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuc/models/user_profile.dart';

class AuthService {
  // Singleton pattern
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  // API configuration
  static const String baseUrl = 'https://mobile.telkomuniversity.ac.id';
  static const String loginEndpoint = '/v2/auth/login';
  static const String appVersion = '206'; // Hardcoded as per requirement
  
  // SharedPreferences keys
  static const String _userProfileKey = 'user_profile';
  static const String _loginTimestampKey = 'login_timestamp';
  
  // In-memory cache (to avoid repeated SharedPreferences reads)
  UserProfile? _cachedProfile;
  
  /// Login with credentials from .env file
  /// 
  /// Returns UserProfile on success
  /// Throws Exception on failure
  Future<UserProfile> login() async {
    try {
      // Get credentials from .env
      final username = dotenv.env['IGRACIAS_UNAME'];
      final password = dotenv.env['IGRACIAS_PW'];
      
      if (username == null || username.isEmpty) {
        throw Exception('IGRACIAS_UNAME tidak ditemukan di file .env');
      }
      
      if (password == null || password.isEmpty) {
        throw Exception('IGRACIAS_PW tidak ditemukan di file .env');
      }
      
      final url = '$baseUrl$loginEndpoint';
      
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'content-type': 'application/x-www-form-urlencoded',
          'host': 'mobile.telkomuniversity.ac.id',
          'user-agent': 'Dart/3.9 (dart:io)',
        },
        body: {
          'username': username,
          'password': password,
          'appVersion': appVersion,
        },
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw Exception('Timeout: Server tidak merespon dalam 15 detik');
        },
      );
      
      if (response.statusCode == 200) {
        final loginResponse = LoginResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>
        );
        
        if (!loginResponse.success) {
          throw Exception('Login gagal: ${loginResponse.message}');
        }
        
        final profile = loginResponse.data;
        
        // Validate critical fields
        if (profile.authToken.isEmpty) {
          throw Exception('authToken tidak ditemukan dalam response');
        }
        if (profile.numberid.isEmpty) {
          throw Exception('numberid tidak ditemukan dalam response');
        }
        
        // Cache the profile
        await _saveProfile(profile);
        _cachedProfile = profile;
        
        return profile;
        
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        throw Exception('Username atau password salah');
      } else {
        throw Exception(
          'Login gagal dengan status ${response.statusCode}: ${response.reasonPhrase}'
        );
      }
      
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Periksa koneksi Anda.');
    } on FormatException catch (e) {
      throw Exception('Format response tidak valid: $e');
    } catch (e) {
      if (e.toString().contains('IGRACIAS_')) {
        rethrow; // Re-throw .env errors as-is
      }
      throw Exception('Error saat login: $e');
    }
  }
  
  /// Get cached profile from SharedPreferences
  /// 
  /// Returns UserProfile if valid cache exists, null otherwise
  Future<UserProfile?> getCachedProfile() async {
    // Return in-memory cache if available
    if (_cachedProfile != null) {
      return _cachedProfile;
    }
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final profileJson = prefs.getString(_userProfileKey);
      
      if (profileJson == null || profileJson.isEmpty) {
        return null;
      }
      
      final profile = UserProfile.fromJson(
        jsonDecode(profileJson) as Map<String, dynamic>
      );
      
      _cachedProfile = profile;
      return profile;
      
    } catch (e) {
      print('Error loading cached profile: $e');
      // Clear corrupted cache
      await clearSession();
      return null;
    }
  }
  
  /// Ensure user is authenticated
  /// 
  /// Returns cached profile if available, otherwise performs login
  /// This is the main method to use throughout the app
  Future<UserProfile> ensureAuthenticated() async {
    // Try to get cached profile
    final cached = await getCachedProfile();
    if (cached != null) {
      return cached;
    }
    
    // No cache or expired - perform login
    return await login();
  }
  
  /// Save profile to SharedPreferences
  Future<void> _saveProfile(UserProfile profile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userProfileKey, jsonEncode(profile.toJson()));
      await prefs.setInt(_loginTimestampKey, DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      print('Error saving profile: $e');
      // Non-critical error, don't throw
    }
  }
  
  /// Clear session (logout)
  /// 
  /// Clears both in-memory cache and SharedPreferences
  Future<void> clearSession() async {
    _cachedProfile = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userProfileKey);
      await prefs.remove(_loginTimestampKey);
    } catch (e) {
      print('Error clearing session: $e');
    }
  }
  
  /// Check if user is currently authenticated (has cached session)
  Future<bool> isAuthenticated() async {
    final profile = await getCachedProfile();
    return profile != null;
  }
  
  /// Get login timestamp
  Future<DateTime?> getLoginTimestamp() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final timestamp = prefs.getInt(_loginTimestampKey);
      if (timestamp == null) return null;
      return DateTime.fromMillisecondsSinceEpoch(timestamp);
    } catch (e) {
      return null;
    }
  }
}
