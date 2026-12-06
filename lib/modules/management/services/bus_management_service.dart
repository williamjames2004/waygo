
import 'dart:convert';

import 'package:http/http.dart' as http;

class BusManagementService {
  static const String baseUrl =
      'https://waygo-uoqs.onrender.com/api';

  static Map<String, dynamic> _decodeResponse(
      http.Response response,
      ) {
    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid response received from server.');
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded['success'] != true) {
      throw Exception(
        decoded['message'] ?? 'Something went wrong.',
      );
    }

    return decoded;
  }

  static Future<List<Map<String, dynamic>>> getBuses({
    required String role,
    required String accountId,
  }) async {
    final endpoint = role == 'owner'
        ? '/buses/owner/$accountId'
        : '/buses/driver/$accountId';

    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
    );

    final result = _decodeResponse(response);

    if (role == 'owner') {
      final buses = result['buses'] as List? ?? [];

      return buses
          .map((bus) => Map<String, dynamic>.from(bus as Map))
          .toList();
    }

    final bus = result['bus'];

    if (bus == null) return [];

    return [Map<String, dynamic>.from(bus as Map)];
  }

  static Future<Map<String, dynamic>> registerBus({
    required Map<String, dynamic> data,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/buses/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );

    return _decodeResponse(response);
  }

  static Future<Map<String, dynamic>> updateBus({
    required String busId,
    required Map<String, dynamic> data,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/buses/$busId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );

    return _decodeResponse(response);
  }

  static Future<Map<String, dynamic>> deleteBus({
    required String busId,
    required String ownerId,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/buses/$busId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'ownerId': ownerId}),
    );

    return _decodeResponse(response);
  }
}
