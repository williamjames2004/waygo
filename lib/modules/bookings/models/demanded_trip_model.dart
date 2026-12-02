
class DemandedTripModel {
  final String id;
  final String demandTripId;
  final String startingBusstandId;
  final String endingBusstandId;
  final DateTime? requestedDate;
  final String requestedDepartureTime;
  final int totalDemand;
  final int busCapacity;
  final int requiredDemand;
  final String criteria;
  final String status;
  final bool busAssigned;

  const DemandedTripModel({
    required this.id,
    required this.demandTripId,
    required this.startingBusstandId,
    required this.endingBusstandId,
    this.requestedDate,
    required this.requestedDepartureTime,
    required this.totalDemand,
    required this.busCapacity,
    required this.requiredDemand,
    required this.criteria,
    required this.status,
    required this.busAssigned,
  });

  factory DemandedTripModel.fromJson(Map<String, dynamic> json) {
    return DemandedTripModel(
      id: json['_id']?.toString() ?? '',
      demandTripId: json['demandTripId']?.toString() ?? '',
      startingBusstandId:
      json['startingBusstandId']?.toString() ?? '',
      endingBusstandId:
      json['endingBusstandId']?.toString() ?? '',
      requestedDate: json['requestedDate'] != null
          ? DateTime.tryParse(json['requestedDate'].toString())
          : null,
      requestedDepartureTime:
      json['requestedDepartureTime']?.toString() ?? '',
      totalDemand: (json['totalDemand'] as num?)?.toInt() ?? 0,
      busCapacity: (json['busCapacity'] as num?)?.toInt() ?? 0,
      requiredDemand:
      (json['requiredDemand'] as num?)?.toInt() ?? 0,
      criteria: json['criteria']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      busAssigned: json['busAssigned'] == true,
    );
  }
}
