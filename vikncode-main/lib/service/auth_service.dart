import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const _storage = FlutterSecureStorage();
  static const _baseUrl = 'https://api.accounts.vikncodes.com/api/v1';

  // Getters for stored data
  static Future<String?> get userId async => await _storage.read(key: 'user_id');
  static Future<String?> get username async => await _storage.read(key: 'username');
  static Future<String?> get refreshToken async => await _storage.read(key: 'refresh_token');
  static Future<String?> get accessToken async => await _storage.read(key: 'access_token');

  static Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/users/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "username": username,
          "password": password,
          "is_mobile": true
        }),
      );

      final data = jsonDecode(response.body);
      print('Login API Response Status: ${response.statusCode}');
      print('Login API Response Body: ${response.body}');

      if (response.statusCode == 200 && data['success'] == 6000) {
        print('Access Token: ${data['data']['access']}');
        await _saveAuthData(data['data']);
        return {'success': true, 'data': data['data']};
      }
      return {'success': false, 'message': data['error'] ?? 'Login failed'};
    } catch (e) {
      return {'success': false, 'message': 'Network error'};
    }
  }

  static Future<void> _saveAuthData(Map<String, dynamic> data) async {
    // Save to Secure Storage
    await _storage.write(key: 'access_token', value: data['access']);
    await _storage.write(key: 'refresh_token', value: data['refresh']);
    await _storage.write(key: 'user_id', value: data['user_id'].toString());
    await _storage.write(key: 'username', value: data['username']);

    // Save to SharedPreferences for compatibility with other services
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', data['access']);
    await prefs.setString('user_id', data['user_id'].toString());
    await prefs.setString('username', data['username']);
  }

  static Future<bool> isLoggedIn() async => await _storage.containsKey(key: 'access_token');

  static Future<void> logout() async {
    await _storage.deleteAll();
  }

  static Future<bool> refreshAccessToken() async {
    try {
      final refreshToken = await _storage.read(key: 'refresh_token');
      if (refreshToken == null) return false;

      final response = await http.post(
        Uri.parse('$_baseUrl/token/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refresh': refreshToken}),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['access'] != null) {
        await _storage.write(key: 'access_token', value: data['access']);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}