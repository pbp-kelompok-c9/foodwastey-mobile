class Report {
  const Report({
    // required this.reportedBy, (Sementara memakai labelnya saja dulu)
    required this.reportedByUsername,
    required this.foodName,
    required this.foodPortion,
    required this.bestBefore,
    required this.location,
    required this.relatedEventId, 
    required this.event,
    required this.eventLabel,
    required this.pickupOption,
    required this.details,
    required this.createdAt,
    this.id,
    this.picture,
  });

  final String? id;
  final String reportedByUsername;
  final String foodName;
  final int foodPortion;
  final DateTime bestBefore;
  final String location;
  final String? relatedEventId;
  final String event;
  final String eventLabel;
  final String pickupOption;
  final String details;
  final DateTime createdAt;
  final String? picture;


  factory Report.fromJson(Map<String, dynamic> json) => Report(
        id: json['id'] as String,
        reportedByUsername: json['reported_by_username'] as String,
        foodName: json['food_name'] as String,
        foodPortion: json['food_portion'] as int,
        bestBefore: DateTime.parse(json['best_before'] as String).toLocal(),
        location: json['location'] as String,
        relatedEventId: json['related_event']?.toString(),
        event: json['event'] as String,
        eventLabel: json['event_label'] as String,
        pickupOption: json['pickup_option'] as String,
        details: json['details'] as String,
        createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
        picture: json['picture'] as String?,
      );
}