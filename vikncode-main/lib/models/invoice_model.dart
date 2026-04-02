import 'package:flutter/material.dart';

class Invoice {
  final String invoiceNo;
  final String customerName;
  final double amount;
  final String status;
  final Color color;

  Invoice({
    required this.invoiceNo,
    required this.customerName,
    required this.amount,
    required this.status,
    required this.color,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) {
    String status = json['Status'] ?? 'Pending';
    Color statusColor;
    switch (status) {
      case 'Pending':
        statusColor = Colors.red;
        break;
      case 'Invoiced':
        statusColor = Colors.blue;
        break;
      case 'Cancelled':
        statusColor = Colors.grey;
        break;
      default:
        statusColor = Colors.white;
    }

    return Invoice(
      invoiceNo: json['VoucherNo'] ?? '#Unknown',
      customerName: json['CustomerName'] ?? 'Unknown Customer',
      amount: double.tryParse(json['GrandTotal'].toString()) ?? 0.0,
      status: status,
      color: statusColor,
    );
  }
}