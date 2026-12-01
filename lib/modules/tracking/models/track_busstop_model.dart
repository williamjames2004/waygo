
class TrackBusStopModel {
  final String busstopId;
  final String busstopName;
  final String busstandId;
  final String districtId;
  final String status;

  const TrackBusStopModel({
    required this.busstopId,
    required this.busstopName,
    required this.busstandId,
    required this.districtId,
    required this.status,
  });

  factory TrackBusStopModel.fromJson(Map<String, dynamic> json) {
    return TrackBusStopModel(
      busstopId: json['busstopId']?.toString() ?? '',
      busstopName: json['busstopName']?.toString() ?? '',
      busstandId: json['busstandId']?.toString() ?? '',
      districtId: json['districtId']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
    );
  }
}