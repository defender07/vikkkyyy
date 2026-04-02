import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/invoice_model.dart';
import 'package:dummy/service/auth_service.dart';

Future<List<Invoice>> fetchInvoices({
  String? searchQuery,
  int pageNumber = 1,
}) async {
  final url = Uri.parse('https://www.api.viknbooks.com/api/v10/sales/sale-list-page/');

  // Retrieve auth data
  final String? token = await AuthService.accessToken;
  final String? storedUserId = await AuthService.userId;
  final int userID = int.tryParse(storedUserId ?? '') ?? 0;

  if (token == null) {
    throw Exception('No authentication token found. Please login again.');
  }

  final response = await http.post(
    url,
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
    body: jsonEncode({
      "BranchID": 1,
      "CompanyID": "1901b825-fe6f-418d-b5f0-7223d0040d08",
      "CreatedUserID": userID,
      "PriceRounding": 2,
      "page_no": pageNumber,
      "items_per_page": 10,
      "type": "Sales",
      "WarehouseID": 1,
      if (searchQuery != null && searchQuery.isNotEmpty) "Search": searchQuery,
    }),
  );

  print('Invoice API Response Status: ${response.statusCode}');
  print('Invoice API Response Body: ${response.body}');

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    // ViknBooks API returns 6000 for success in StatusCode
    if (data['StatusCode'] == 6000) {
      final results = data['data'] ?? [];
      return List<Invoice>.from(results.map((item) => Invoice.fromJson(item)));
    } else {
      throw Exception(data['message'] ?? 'Failed to load invoices');
    }
  } else if (response.statusCode == 401) {
    throw Exception('Unauthorized. Token might have expired.');
  } else {
    throw Exception('Failed to load invoices: Server returned ${response.statusCode}');
  }
}