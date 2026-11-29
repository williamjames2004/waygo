import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:waygo/modules/bookings/models/reservation_model.dart';
import '../constants/booking_constants.dart';
import '../models/route_model.dart';

class BookingService {
  Future<List<RouteModel>> searchRoutes({
    required String startingBusstandId,
    required String endingBusstandId,
  }) async {
    final uri = Uri.parse(
      '${BookingConstants.baseUrl}/routes/busstands/search',
    ).replace(
      queryParameters: {
        'startingBusstandId': startingBusstandId,
        'endingBusstandId': endingBusstandId,
      },
    );

    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        return (data['routes'] as List? ?? []).map(
              (item) => RouteModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        ).toList();
      }
      throw Exception(data['message'] ?? 'Failed to search routes');
    }
    throw Exception('Unable to search routes');
  }

  // Get individual route details
  Future<RouteModel> getRoute(String routeId) async {
    final uri = Uri.parse(
      '${BookingConstants.baseUrl}/routes/${Uri.encodeComponent(routeId)}',
    );

    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        return RouteModel.fromJson(
          Map<String, dynamic>.from(data['route']),
        );
      }
      throw Exception(data['message'] ?? 'Failed to load route details');
    }
    throw Exception('Unable to load route details');
  }

  // Get all reservations belonging to a bus.
  Future<List<ReservationModel>> getBusReservations(String busId) async {
    final uri = Uri.parse(
      '${BookingConstants.baseUrl}/reservations/bus/${Uri.encodeComponent(busId)}',
    );
    debugPrint("API: $uri");
    final response = await http.get(uri);
    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      return (data['reservations'] as List? ?? []).map(
            (item) => ReservationModel.fromJson(
          Map<String, dynamic>.from(item),
        ),
      ).toList();
    }
    throw Exception(
      data['message'] ?? 'Unable to load bus reservations',
    );
  }

  // Create a new reservation.
  Future<ReservationModel> createReservation({
    required String passengerId,
    required String busId,
    required String routeId,
    required String startingBusstandId,
    required String endingBusstandId,
    required String startingBusstopId,
    required String endingBusstopId,
    required List<int> seatNumbers,
    required double amount,
  }) async {
    final uri = Uri.parse(
      '${BookingConstants.baseUrl}/reservations/',
    );

    final requestBody = {
      'passengerId': passengerId,
      'busId': busId,
      'routeId': routeId,
      'startingBusstandId': startingBusstandId,
      'endingBusstandId': endingBusstandId,
      'startingBusstopId': startingBusstopId,
      'endingBusstopId': endingBusstopId,
      'seatNumbers': seatNumbers,
      'amount': amount,
    };

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(requestBody),
    );
    final data = jsonDecode(response.body);
    if ((response.statusCode == 200 ||
        response.statusCode == 201) &&
        data['success'] == true) {
      return ReservationModel.fromJson(
        Map<String, dynamic>.from(data['reservation']),
      );
    }

    throw Exception(
      data['message'] ?? 'Unable to create reservation',
    );
  }
}
