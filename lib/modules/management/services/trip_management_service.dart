
import 'dart:convert';

import 'package:http/http.dart' as http;

class TripManagementService {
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

  static Future<List<Map<String, dynamic>>> getTrips({
    required String role,
    required String accountId,
  }) async {
    final endpoint = role == 'owner'
        ? '/routes/owner/$accountId'
        : '/routes/driver/$accountId';

    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
    );

    final result = _decodeResponse(response);
    final routes = result['routes'] as List? ?? [];

    return routes
        .map((route) => Map<String, dynamic>.from(route as Map))
        .toList();
  }

  static Future<Map<String, dynamic>> createTrip({
    required Map<String, dynamic> data,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/routes/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );

    return _decodeResponse(response);
  }

  static Future<Map<String, dynamic>> updateTrip({
    required String routeId,
    required Map<String, dynamic> data,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/routes/$routeId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );

    return _decodeResponse(response);
  }

  static Future<Map<String, dynamic>> deleteTrip({
    required String routeId,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/routes/$routeId'),
    );

    return _decodeResponse(response);
  }
}
