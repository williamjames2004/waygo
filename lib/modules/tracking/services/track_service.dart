
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../bookings/constants/booking_constants.dart';
import '../models/track_busstand_model.dart';
import '../models/track_busstop_model.dart';
import '../models/track_route_model.dart';

class TrackService {
  final String _baseUrl = BookingConstants.baseUrl;

  Future<List<TrackBusStandModel>> getBusStands() async {
    final url = Uri.parse('$_baseUrl/busstands/');

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to load bus stands');
    }

    final data = jsonDecode(response.body);

    if (data['success'] != true) {
      throw Exception(data['message'] ?? 'Unable to load bus stands');
    }

    final List<dynamic> busStands = data['busStands'] ?? [];

    return busStands
        .map(
          (item) => TrackBusStandModel.fromJson(
        Map<String, dynamic>.from(item),
      ),
    )
        .where((stand) =>
    stand.status.toLowerCase() == 'active' &&
        stand.busstandId.isNotEmpty)
        .toList();
  }

  Future<List<TrackBusStopModel>> getBusStops() async {
    final url = Uri.parse('$_baseUrl/busstops/');

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to load bus stops');
    }

    final data = jsonDecode(response.body);

    if (data['success'] != true) {
      throw Exception(data['message'] ?? 'Unable to load bus stops');
    }

    final List<dynamic> busStops = data['busStops'] ?? [];

    return busStops
        .map(
          (item) => TrackBusStopModel.fromJson(
        Map<String, dynamic>.from(item),
      ),
    )
        .where((stop) =>
    stop.status.toLowerCase() == 'active' &&
        stop.busstopId.isNotEmpty)
        .toList();
  }

  Future<List<TrackRouteModel>> searchRoutes({
    required String startingBusstandId,
    required String endingBusstandId,
  }) async {
    final url = Uri.parse('$_baseUrl/routes/busstands/search').replace(
      queryParameters: {
        'startingBusstandId': startingBusstandId,
        'endingBusstandId': endingBusstandId,
      },
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to search buses');
    }

    final data = jsonDecode(response.body);

    if (data['success'] != true) {
      throw Exception(data['message'] ?? 'Unable to search buses');
    }

    final List<dynamic> routes = data['routes'] ?? [];

    return routes
        .map(
          (item) => TrackRouteModel.fromJson(
        Map<String, dynamic>.from(item),
      ),
    )
        .toList();
  }

  Future<TrackRouteModel> getRouteById(String routeId) async {
    final url = Uri.parse('$_baseUrl/routes/$routeId');

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch tracking information');
    }

    final data = jsonDecode(response.body);

    if (data['success'] != true || data['route'] == null) {
      throw Exception(
        data['message'] ?? 'Unable to fetch tracking information',
      );
    }

    return TrackRouteModel.fromJson(
      Map<String, dynamic>.from(data['route']),
    );
  }
}