
class BookedSeatModel {
  final int seatNo;
  final String passengerId;
  final String startingBusstopId;
  final String endingBusstopId;

  const BookedSeatModel({
    required this.seatNo,
    required this.passengerId,
    required this.startingBusstopId,
    required this.endingBusstopId,
  });

  factory BookedSeatModel.fromJson(Map<String, dynamic> json) {
    return BookedSeatModel(
      seatNo: int.tryParse(json['seatNo']?.toString() ?? '') ?? 0,
      passengerId: json['passengerId']?.toString() ?? '',
      startingBusstopId:
      json['startingBusstopId']?.toString() ?? '',
      endingBusstopId:
      json['endingBusstopId']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'seatNo': seatNo,
      'passengerId': passengerId,
      'startingBusstopId': startingBusstopId,
      'endingBusstopId': endingBusstopId,
    };
  }
}

class ReservationModel {
  final String reservationId;
  final String passengerId;
  final String busId;
  final String routeId;

  final String startingBusstandId;
  final String endingBusstandId;

  final String startingBusstopId;
  final String endingBusstopId;

  final List<BookedSeatModel> seats;

  final int totalSeats;
  final double amount;

  final String paymentStatus;
  final String bookingStatus;

  const ReservationModel({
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
  });

  factory ReservationModel.fromJson(Map<String, dynamic> json) {
    return ReservationModel(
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
            (item) => BookedSeatModel.fromJson(
          Map<String, dynamic>.from(item),
        ),
      )
          .toList(),
      totalSeats:
      (json['totalSeats'] as num?)?.toInt() ?? 0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      paymentStatus: json['paymentStatus']?.toString() ?? '',
      bookingStatus: json['bookingStatus']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reservationId': reservationId,
      'passengerId': passengerId,
      'busId': busId,
      'routeId': routeId,
      'startingBusstandId': startingBusstandId,
      'endingBusstandId': endingBusstandId,
      'startingBusstopId': startingBusstopId,
      'endingBusstopId': endingBusstopId,
      'seats': seats.map((seat) => seat.toJson()).toList(),
      'totalSeats': totalSeats,
      'amount': amount,
      'paymentStatus': paymentStatus,
      'bookingStatus': bookingStatus,
    };
  }
}