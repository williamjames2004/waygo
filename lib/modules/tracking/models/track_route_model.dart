
class TrackRouteStopModel {
  final String busstopId;
  final int sequence;
  final DateTime? departureDateTime;

  const TrackRouteStopModel({
    required this.busstopId,
    required this.sequence,
    this.departureDateTime,
  });

  factory TrackRouteStopModel.fromJson(Map<String, dynamic> json) {
    return TrackRouteStopModel(
      busstopId: json['busstopId']?.toString() ?? '',
      sequence: (json['sequence'] as num?)?.toInt() ?? 0,
      departureDateTime: json['departureDateTime'] != null
          ? DateTime.tryParse(json['departureDateTime'].toString())
          : null,
    );
  }
}

class TrackRouteModel {
  final String routeId;
  final String startingBusstandId;
  final String endingBusstandId;
  final String startingDistrictId;
  final String endingDistrictId;
  final String busId;
  final String departureTime;
  final String reachingTime;
  final DateTime? travelDate;
  final int totalSeats;
  final double price;
  final String category;
  final String busType;
  final List<TrackRouteStopModel> stops;
  final String status;
  final String? currentStop;

  const TrackRouteModel({
    required this.routeId,
    required this.startingBusstandId,
    required this.endingBusstandId,
    required this.startingDistrictId,
    required this.endingDistrictId,
    required this.busId,
    required this.departureTime,
    required this.reachingTime,
    this.travelDate,
    required this.totalSeats,
    required this.price,
    required this.category,
    required this.busType,
    required this.stops,
    required this.status,
    this.currentStop,
  });

  factory TrackRouteModel.fromJson(Map<String, dynamic> json) {
    return TrackRouteModel(
      routeId: json['routeId']?.toString() ?? '',
      startingBusstandId:
      json['startingBusstandId']?.toString() ?? '',
      endingBusstandId:
      json['endingBusstandId']?.toString() ?? '',
      startingDistrictId:
      json['startingDistrictId']?.toString() ?? '',
      endingDistrictId:
      json['endingDistrictId']?.toString() ?? '',
      busId: json['busId']?.toString() ?? '',
      departureTime: json['departureTime']?.toString() ?? '',
      reachingTime: json['reachingTime']?.toString() ?? '',
      travelDate: json['travelDate'] != null
          ? DateTime.tryParse(json['travelDate'].toString())
          : null,
      totalSeats: (json['totalSeats'] as num?)?.toInt() ?? 0,
      price: (json['price'] as num?)?.toDouble() ?? 0,
      category: json['category']?.toString() ?? '',
      busType: json['busType']?.toString() ?? '',
      stops: (json['stops'] as List<dynamic>? ?? [])
          .map(
            (stop) => TrackRouteStopModel.fromJson(
          Map<String, dynamic>.from(stop),
        ),
      )
          .toList()
        ..sort((a, b) => a.sequence.compareTo(b.sequence)),
      status: json['status']?.toString() ?? '',
      currentStop: json['currentStop']?.toString(),
    );
  }
}