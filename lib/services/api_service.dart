

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // Points to your DigitalOcean backend server
  
  static const String baseUrl = "http://167.172.175.190:9733";
  

  /// Fetches the CR Number from the backend using the Deriv auth token
  static Future<String> fetchCrNumber(String token) async {
    final body = jsonEncode({'token': token});
    debugPrint("SENDING JSON BODY: $body");

    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/token'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: body,
    );

    if (response.statusCode == 200) {
      // Assuming your backend returns {"crNumber": "CR12345"}
      return jsonDecode(response.body)['crNumber'];
    } else {
      debugPrint("Server Error Response: ${response.body}");
      throw Exception('Failed to fetch CR Number: ${response.statusCode}');
    }
  }

  /// Initiates the M-Pesa STK Push for deposits
  static Future<Map<String, dynamic>> initiateDeposit(
      String userId, String crNumber, double amount, String phone) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/deposit'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'userId': userId,
        'crNumber': crNumber,
        'amount': amount,
        'phone': phone
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Deposit initiation failed: ${response.statusCode}');
    }
  }

  /// Handles admin withdrawal approvals
  static Future<void> approveWithdrawal(String id, String phone, double amount) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/admin/approve-withdrawal'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'withdrawalId': id,
        'phone': phone,
        'amount': amount
      }),
    );

    if (response.statusCode != 200) {
      debugPrint("Server Error Response: ${response.body}");
      throw Exception('Failed to approve withdrawal: ${response.statusCode} - ${response.body}');
    }
  }
}