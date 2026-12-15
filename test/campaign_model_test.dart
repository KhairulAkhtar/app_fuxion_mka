import 'package:app_fuxion_mka/models/campaign.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Campaign', () {
    test('serializes to and from JSON', () {
      final campaign = Campaign(
        id: 'campaign-1',
        name: 'Summer Launch',
        tenant: 'Company A',
        sent: 850,
        failed: 100,
        pending: 50,
        status: CampaignStatus.healthy,
        updatedAt: DateTime.utc(2026, 12, 15, 9, 30),
      );

      final decoded = Campaign.fromJson(campaign.toJson());

      expect(decoded.id, campaign.id);
      expect(decoded.name, campaign.name);
      expect(decoded.tenant, campaign.tenant);
      expect(decoded.sent, campaign.sent);
      expect(decoded.failed, campaign.failed);
      expect(decoded.pending, campaign.pending);
      expect(decoded.status, campaign.status);
      expect(decoded.updatedAt, campaign.updatedAt);
    });

    test('calculates total and failure rate', () {
      final campaign = Campaign(
        id: 'campaign-2',
        name: 'Critical Promotion',
        sent: 700,
        failed: 250,
        pending: 50,
        status: CampaignStatus.highFailure,
        updatedAt: DateTime.utc(2026, 12, 15),
      );

      expect(campaign.total, 1000);
      expect(campaign.failureRate, 0.25);
    });

    test('uses zero failure rate when there are no deliveries', () {
      final campaign = Campaign(
        id: 'campaign-3',
        name: 'Scheduled Campaign',
        sent: 0,
        failed: 0,
        pending: 0,
        status: CampaignStatus.healthy,
        updatedAt: DateTime.utc(2026, 12, 15),
      );

      expect(campaign.failureRate, 0);
    });
  });
}
