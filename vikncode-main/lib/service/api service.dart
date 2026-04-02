import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class ApiService {
  static const String _baseUrl = 'https://www.viknbooks.com/api/v10/users';

  static Future<Map<String, String>> _getHeaders() async {
    final token = await AuthService.accessToken;
    return {
      'Content-Type': 'application/json',
      'Authorization': 'token $token',
    };
  }

  static Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(Uri.parse('$_baseUrl/$endpoint'), headers: headers);
      return jsonDecode(response.body);
    } catch (e) {
      return {'error': 'Network error'};
    }
  }
}