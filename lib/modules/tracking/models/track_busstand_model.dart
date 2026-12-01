
class TrackBusStandModel {
  final String busstandId;
  final String busstandName;
  final String districtId;
  final String status;

  const TrackBusStandModel({
    required this.busstandId,
    required this.busstandName,
    required this.districtId,
    required this.status,
  });

  factory TrackBusStandModel.fromJson(Map<String, dynamic> json) {
    return TrackBusStandModel(
      busstandId: json['busstandId']?.toString() ?? '',
      busstandName: json['busstandName']?.toString() ?? '',
      districtId: json['districtId']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
    );
  }
}