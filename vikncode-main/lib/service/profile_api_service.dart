// import 'dart:convert';
// import 'package:dummy/service/profile_auth_service.dart';
// import 'package:http/http.dart' as http;
//
//
// class ApiService {
//   static const String _baseUrl = 'https://www.viknbooks.com/api/v10/users';
//
//   static Future<Map<String, String>> _getHeaders() async {
//     final token = await ProfileAuthService.accessToken;
//     return {
//       'Content-Type': 'application/json',
//       'Authorization': 'token $token',
//     };
//   }
//
//   static Future<Map<String, dynamic>> getUserProfile(String username) async {
//     try {
//       final headers = await _getHeaders();
//       final response = await http.get(
//         Uri.parse('$_baseUrl/user-view/$username/'),
//         headers: headers,
//       );
//
//       if (response.statusCode == 200) {
//         return jsonDecode(response.body);
//       } else {
//         throw Exception('Failed to load profile: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Network error: $e');
//     }
//   }
// }