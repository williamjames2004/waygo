
class TicketSeatModel {
  final int seatNo;
  final String startingBusstopId;
  final String endingBusstopId;

  const TicketSeatModel({
    required this.seatNo,
    required this.startingBusstopId,
    required this.endingBusstopId,
  });

  factory TicketSeatModel.fromJson(Map<String, dynamic> json) {
    return TicketSeatModel(
      seatNo: int.tryParse(json['seatNo']?.toString() ?? '') ?? 0,
      startingBusstopId:
      json['startingBusstopId']?.toString() ?? '',
      endingBusstopId:
      json['endingBusstopId']?.toString() ?? '',
    );
  }
}

class TicketModel {
  final String reservationId;
  final String passengerId;
  final String busId;
  final String routeId;
  final String startingBusstandId;
  final String endingBusstandId;
  final String startingBusstopId;
  final String endingBusstopId;
  final List<TicketSeatModel> seats;
  final int totalSeats;
  final double amount;
  final String paymentStatus;
  final String bookingStatus;
  final DateTime? createdAt;

  const TicketModel({
    required this.reservationId,
    required this.passengerId,
    required this.busId,
    required this.routeId,
    required this.startingBusstandId,
    required this.endingBusstandId,
    required this.startingBusstopId,
    required this.endingBusstopId,
    required this.seats,
    required this.totalSeats,
    required this.amount,
    required this.paymentStatus,
    required this.bookingStatus,
    this.createdAt,
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    return TicketModel(
      reservationId: json['reservationId']?.toString() ?? '',
      passengerId: json['passengerId']?.toString() ?? '',
      busId: json['busId']?.toString() ?? '',
      routeId: json['routeId']?.toString() ?? '',
      startingBusstandId:
      json['startingBusstandId']?.toString() ?? '',
      endingBusstandId:
      json['endingBusstandId']?.toString() ?? '',
      startingBusstopId:
      json['startingBusstopId']?.toString() ?? '',
      endingBusstopId:
      json['endingBusstopId']?.toString() ?? '',
      seats: (json['seats'] as List? ?? [])
          .map(
            (item) => TicketSeatModel.fromJson(
          Map<String, dynamic>.from(item),
        ),
      )
          .toList(),
      totalSeats:
      int.tryParse(json['totalSeats']?.toString() ?? '') ?? 0,
      amount:
      double.tryParse(json['amount']?.toString() ?? '') ?? 0,
      paymentStatus: json['paymentStatus']?.toString() ?? '',
      bookingStatus: json['bookingStatus']?.toString() ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}