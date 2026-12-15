enum CampaignStatus { healthy, highFailure }

class Campaign {
  const Campaign({
    required this.id,
    required this.name,
    required this.sent,
    required this.failed,
    required this.pending,
    required this.status,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final int sent;
  final int failed;
  final int pending;
  final CampaignStatus status;
  final DateTime updatedAt;

  int get total => sent + failed + pending;

  double get failureRate => total == 0 ? 0 : failed / total;

  factory Campaign.fromJson(Map<String, dynamic> json) {
    return Campaign(
      id: json['id'] as String,
      name: json['name'] as String,
      sent: json['sent'] as int,
      failed: json['failed'] as int,
      pending: json['pending'] as int,
      status: CampaignStatus.values.byName(json['status'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sent': sent,
      'failed': failed,
      'pending': pending,
      'status': status.name,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
