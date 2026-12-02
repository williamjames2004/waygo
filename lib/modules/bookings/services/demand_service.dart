
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/booking_constants.dart';
import '../models/demanded_trip_model.dart';

class DemandService {
  final String _baseUrl = BookingConstants.baseUrl;

  // --------------------------------------------------
  // SEARCH DEMANDED TRIPS BY BUS STANDS
  // --------------------------------------------------

  Future<List<DemandedTripModel>> searchDemandedTrips({
    required String startingBusstandId,
    required String endingBusstandId,
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/demanded-trips/busstands/search',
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
        return (data['demandedTrips'] as List)
            .map(
              (item) => DemandedTripModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
            .toList();
      }

      throw Exception(
        data['message'] ?? 'Failed to search demanded trips',
      );
    }

    throw Exception('Unable to search demanded trips');
  }

  // --------------------------------------------------
  // GET ALL DEMANDED TRIPS
  // --------------------------------------------------

  Future<List<DemandedTripModel>> getDemandedTrips() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/demanded-trips'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        return (data['demandedTrips'] as List)
            .map(
              (item) => DemandedTripModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
            .toList();
      }

      throw Exception(
        data['message'] ?? 'Failed to load demanded trips',
      );
    }

    throw Exception('Unable to load demanded trips');
  }

  // --------------------------------------------------
  // CREATE DEMANDED TRIP
  // --------------------------------------------------

  Future<DemandedTripModel> createDemandedTrip({
    required String startingBusstandId,
    required String endingBusstandId,
    required String requestedDate,
    required String requestedDepartureTime,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/demanded-trips'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'startingBusstandId': startingBusstandId,
        'endingBusstandId': endingBusstandId,
        'requestedDate': requestedDate,
        'requestedDepartureTime': requestedDepartureTime,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      if (data['success'] == true) {
        return DemandedTripModel.fromJson(
          Map<String, dynamic>.from(data['demandedTrip']),
        );
      }

      throw Exception(
        data['message'] ?? 'Failed to create demanded trip',
      );
    }

    throw Exception(
      data['message'] ?? 'Unable to create demanded trip',
    );
  }

  // --------------------------------------------------
  // CREATE DEMAND RESERVATION
  // --------------------------------------------------

  Future<Map<String, dynamic>> createDemandReservation({
    required String demandTripId,
    required String passengerId,
    required String startingBusstopId,
    required String endingBusstopId,
    required int passengerCount,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/demand-reservations'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'demandTripId': demandTripId,
        'passengerId': passengerId,
        'startingBusstopId': startingBusstopId,
        'endingBusstopId': endingBusstopId,
        'passengerCount': passengerCount,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      if (data['success'] == true) {
        return Map<String, dynamic>.from(data);
      }

      throw Exception(
        data['message'] ?? 'Failed to submit demand reservation',
      );
    }

    throw Exception(
      data['message'] ?? 'Unable to submit demand reservation',
    );
  }
}
