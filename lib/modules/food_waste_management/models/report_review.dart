import '../../food_waste_reporting/models/report.dart';

class ReportReview {
  ReportReview.fromJson(Map<String, dynamic> json)
    : report = Report.fromJson({
        ...json['report'] as Map<String, dynamic>,
        'reported_by_username': json['report']['reported_by'],
      }),
      verification = json['verification_status'],
      verificationLabel = json['verification_status_display'],
      handling = json['handling_status'],
      handlingLabel = json['handling_status_display'],
      nextHandling = json['next_handling'],
      nextHandlingLabel = json['next_handling_label'],
      canSetFollowUp = json['can_set_follow_up'],
      followUp = json['follow_up'],
      followUpLabel = json['follow_up_display'],
      reason = json['rejection_reason'],
      reviewer = json['reviewed_by'],
      reviewedAt = DateTime.tryParse(json['reviewed_at'] ?? '')?.toLocal(),
      claims =
          (json['pickup_claims'] as List)
              .map((entry) => PickupClaim.fromJson(entry))
              .toList()
            ..sort((a, b) => b.created.compareTo(a.created));

  final Report report;
  final String verification, verificationLabel, handling, handlingLabel;
  final String? nextHandling, reviewer;
  final String nextHandlingLabel, followUp, followUpLabel, reason;
  final bool canSetFollowUp;
  final DateTime? reviewedAt;
  final List<PickupClaim> claims;

  String get id => report.id!;
  bool get pending => verification == 'menunggu';
  bool get accepted => verification == 'diterima';
  bool get canAdvance =>
      nextHandling != null &&
      (nextHandling != 'selesai' || followUp.isNotEmpty);
}

class PickupClaim {
  PickupClaim.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      user = json['user'],
      status = json['status'],
      label = json['is_expired'] == true
          ? 'Waktu Habis'
          : json['status_display'],
      proof = json['proof_photo'],
      created = DateTime.parse(json['created_at']).toLocal(),
      expires = DateTime.parse(json['expired_at']).toLocal(),
      uploaded = DateTime.tryParse(json['uploaded_at'] ?? '')?.toLocal(),
      completed = DateTime.tryParse(json['completed_at'] ?? '')?.toLocal();

  final int id;
  final String user, status, label;
  final String? proof;
  final DateTime created, expires;
  final DateTime? uploaded, completed;
}
