enum CampaignStatus { healthy, highFailure }

class Campaign {
  const Campaign({
    required this.id,
    required this.name,
    this.tenant,
    required this.sent,
    required this.failed,
    required this.pending,
    required this.status,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String? tenant;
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
      tenant: json['tenant'] as String?,
      sent: json['sent'] as int,
      failed: json['failed'] as int,
      pending: json['pending'] as int,
      status: CampaignStatus.values.byName(json['status'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  static List<Campaign> listFromJson(Object? json) {
    if (json is! List) {
      throw const FormatException('Campaign JSON must contain a list');
    }

    return json
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('Campaign JSON item must be an object');
          }
          return Campaign.fromJson(item);
        })
        .toList(growable: false);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (tenant != null) 'tenant': tenant,
      'sent': sent,
      'failed': failed,
      'pending': pending,
      'status': status.name,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
