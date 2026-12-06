
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ManagementAuthService {
  static const String baseUrl =
      'https://waygo-uoqs.onrender.com/api';

  static const String roleKey = 'managementRole';
  static const String idKey = 'managementId';
  static const String dataKey = 'managementData';

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    required String role,
  }) async {
    final endpoint = role == 'owner'
        ? '/owners/login'
        : '/drivers/login';

    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
      }),
    );

    final Map<String, dynamic> result =
    jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        result['success'] == true) {
      final accountKey = role == 'owner' ? 'owner' : 'driver';
      final account = Map<String, dynamic>.from(
        result[accountKey] as Map,
      );

      final idField = role == 'owner' ? 'ownerId' : 'driverId';

      // Fall back to MongoDB's _id if the custom ID is absent.
      final accountId =
          account[idField]?.toString() ?? account['_id']?.toString();

      if (accountId == null || accountId.isEmpty) {
        throw Exception('The server did not return a valid account ID.');
      }

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(roleKey, role);
      await prefs.setString(idKey, accountId);
      await prefs.setString(dataKey, jsonEncode(account));

      return {
        'success': true,
        'message': result['message'] ?? 'Login successful',
        'account': account,
        'role': role,
        'accountId': accountId,
      };
    }

    throw Exception(
      result['message'] ?? 'Login failed. Please try again.',
    );
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(roleKey);
    await prefs.remove(idKey);
    await prefs.remove(dataKey);
  }
}
