
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/booking_constants.dart';

class PaymentService {
  String get _baseUrl => BookingConstants.baseUrl;

  // Get passenger details
  Future<Map<String, dynamic>> getPassengerById(
      String passengerId,
      ) async {
    final url = Uri.parse(
      '$_baseUrl/passengers/id/${Uri.encodeComponent(passengerId)}',
    );

    final response = await http.get(url);
    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return Map<String, dynamic>.from(data['passenger']);
    }

    throw Exception(
      data['message'] ?? 'Unable to load passenger details.',
    );
  }

  // Get bus details
  Future<Map<String, dynamic>> getBusById(
      String busId,
      ) async {
    final url = Uri.parse(
      '$_baseUrl/buses/${Uri.encodeComponent(busId)}',
    );

    final response = await http.get(url);
    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return Map<String, dynamic>.from(data['bus']);
    }

    throw Exception(
      data['message'] ?? 'Unable to load bus details.',
    );
  }

  // Create payment
  Future<Map<String, dynamic>> createPayment({
    required String passengerId,
    required String reservationId,
    required String busId,
    required String routeId,
    required double amount,
    required String transactionId,
  }) async {
    final url = Uri.parse('$_baseUrl/payments/');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'passengerId': passengerId,
        'reservationId': reservationId,
        'busId': busId,
        'routeId': routeId,
        'amount': amount,
        'transactionId': transactionId,
      }),
    );

    final data = jsonDecode(response.body);

    if ((response.statusCode == 200 ||
        response.statusCode == 201) &&
        data['success'] == true) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(
      data['message'] ?? 'Payment submission failed.',
    );
  }

  // Verify payment using transaction ID
  Future<Map<String, dynamic>> getPaymentByTransactionId(
      String transactionId,
      ) async {
    final url = Uri.parse(
      '$_baseUrl/payments/${Uri.encodeComponent(transactionId)}',
    );

    final response = await http.get(url);
    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return Map<String, dynamic>.from(data['payment']);
    }

    throw Exception(
      data['message'] ?? 'Unable to retrieve payment details.',
    );
  }
}