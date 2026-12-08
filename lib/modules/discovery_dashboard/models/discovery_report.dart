class DiscoveryReport {
  final String id;
  final String foodName;
  final int foodPortion;
  final DateTime bestBefore;
  final String location;
  final String event;
  final String details;
  final String? picture;
  final DateTime createdAt;
  final String status;
  final bool canClaim;

  DiscoveryReport({
    required this.id,
    required this.foodName,
    required this.foodPortion,
    required this.bestBefore,
    required this.location,
    required this.event,
    required this.details,
    required this.picture,
    required this.createdAt,
    required this.status,
    required this.canClaim,
  });

  factory DiscoveryReport.fromJson(Map<String, dynamic> json) {
    return DiscoveryReport(
      id: json['id'].toString(),
      foodName: json['food_name']?.toString() ?? '',
      foodPortion: int.tryParse(json['food_portion'].toString()) ?? 0,
      bestBefore: DateTime.parse(json['best_before']),
      location: json['location']?.toString() ?? '',
      event: json['event']?.toString() ?? '',
      details: json['details']?.toString() ?? '',
      picture: json['picture']?.toString(),
      createdAt: DateTime.parse(json['created_at']),
      status: json['status']?.toString() ?? '',
      canClaim: json['can_claim'] == true,
    );
  }
}
