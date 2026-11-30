
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../bookings/constants/booking_constants.dart';
import '../models/ticket_model.dart';

class TicketService {
  Future<List<TicketModel>> getPassengerTickets(
      String passengerId,
      ) async {
    final url = Uri.parse(
      '${BookingConstants.baseUrl}/passengers/reservations/'
          '${Uri.encodeComponent(passengerId)}',
    );

    final response = await http.get(url);
    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      final reservations = data['reservations'] as List? ?? [];

      return reservations
          .map(
            (item) => TicketModel.fromJson(
          Map<String, dynamic>.from(item),
        ),
      )
          .toList();
    }

    throw Exception(
      data['message'] ?? 'Unable to load passenger tickets.',
    );
  }
}