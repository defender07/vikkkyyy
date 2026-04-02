import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ProfileAuthService {
  static Future<Map<String, dynamic>> getProfile(String userID) async {
    try {
      // Get the auth token from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      if (token == null) {
        return {
          'success': false,
          'message': 'No authentication token found',
          'error_code': 401,
        };
      }

      final response = await http.get(
        Uri.parse('https://www.api.viknbooks.com/api/v10/users/user-view/$userID/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      ).timeout(Duration(seconds: 10));

      print('API Response Status: ${response.statusCode}');
      print('API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['StatusCode'] == 6000) {
          return {
            'success': true,
            'data': data['data'],
          };
        } else {
          return {
            'success': false,
            'message': data['message'] ?? 'Failed to load profile',
            'error_code': data['StatusCode'],
          };
        }
      } else if (response.statusCode == 401) {
        return {
          'success': false,
          'message': 'Authentication failed. Please login again.',
          'error_code': response.statusCode,
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to load profile: ${response.reasonPhrase}',
          'error_code': response.statusCode,
        };
      }
    } catch (e) {
      print('Error in getProfile: $e');
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
        'error_code': 500,
      };
    }
  }
}