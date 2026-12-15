import 'dart:io';

import 'package:app_fuxion_mka/models/campaign.dart';
import 'package:app_fuxion_mka/services/campaign_alert_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory tempDirectory;
  late Box<bool> alertedCampaigns;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'campaign-alert-test-',
    );
    Hive.init(tempDirectory.path);
    alertedCampaigns = await Hive.openBox<bool>('alerted_campaigns');
  });

  tearDown(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  test('alerts above 20 percent once and resets after recovery', () async {
    final notificationClient = _FakeCampaignNotificationClient();
    final service = LocalCampaignAlertService(
      alertedCampaigns: alertedCampaigns,
      notificationClient: notificationClient,
    );
    final thresholdCampaign = _campaign(
      id: 'threshold',
      sent: 70,
      failed: 20,
      pending: 10,
    );
    final criticalCampaign = _campaign(
      id: 'critical',
      sent: 70,
      failed: 21,
      pending: 9,
    );

    await service.notifyForCampaigns([thresholdCampaign, criticalCampaign]);
    expect(notificationClient.notifications, hasLength(1));
    expect(notificationClient.notifications.single.body, contains('21.0%'));
    expect(alertedCampaigns.get('critical'), isTrue);
    expect(alertedCampaigns.get('threshold'), isNull);

    await service.notifyForCampaigns([criticalCampaign]);
    expect(notificationClient.notifications, hasLength(1));

    await service.notifyForCampaigns([thresholdCampaign]);
    expect(alertedCampaigns.get('critical'), isNull);

    await service.notifyForCampaigns([criticalCampaign]);
    expect(notificationClient.notifications, hasLength(2));
  });

  test(
    'does not mark an alert when notification permission is denied',
    () async {
      final notificationClient = _FakeCampaignNotificationClient(
        permissionGranted: false,
      );
      final service = LocalCampaignAlertService(
        alertedCampaigns: alertedCampaigns,
        notificationClient: notificationClient,
      );

      await expectLater(
        service.notifyForCampaigns([
          _campaign(failed: 30, sent: 70, pending: 0),
        ]),
        throwsA(isA<NotificationPermissionDeniedException>()),
      );
      expect(alertedCampaigns.get('test-campaign'), isNull);
      expect(notificationClient.notifications, isEmpty);
    },
  );

  test(
    'manually resends an alert for an already-alerted critical campaign',
    () async {
      final notificationClient = _FakeCampaignNotificationClient();
      final service = LocalCampaignAlertService(
        alertedCampaigns: alertedCampaigns,
        notificationClient: notificationClient,
      );
      final criticalCampaign = _campaign(sent: 70, failed: 21, pending: 9);

      await service.notifyForCampaigns([criticalCampaign]);
      await service.notifyForCampaign(criticalCampaign);

      expect(notificationClient.notifications, hasLength(2));
      expect(alertedCampaigns.get(criticalCampaign.id), isTrue);
    },
  );

  test('does not manually alert campaigns at or below the threshold', () async {
    final notificationClient = _FakeCampaignNotificationClient();
    final service = LocalCampaignAlertService(
      alertedCampaigns: alertedCampaigns,
      notificationClient: notificationClient,
    );

    await service.notifyForCampaign(
      _campaign(sent: 70, failed: 20, pending: 10),
    );

    expect(notificationClient.notifications, isEmpty);
    expect(notificationClient.initializationCount, 0);
  });
}

Campaign _campaign({
  String id = 'test-campaign',
  required int sent,
  required int failed,
  required int pending,
}) {
  return Campaign(
    id: id,
    name: 'Test Campaign',
    sent: sent,
    failed: failed,
    pending: pending,
    status: CampaignStatus.highFailure,
    updatedAt: DateTime.utc(2026, 12, 16),
  );
}

class _FakeCampaignNotificationClient implements CampaignNotificationClient {
  _FakeCampaignNotificationClient({this.permissionGranted = true});

  final bool permissionGranted;
  final List<({int id, String title, String body})> notifications = [];
  int initializationCount = 0;

  @override
  Future<void> initialize() async {
    initializationCount++;
  }

  @override
  Future<bool> requestPermission() async => permissionGranted;

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
  }) async {
    notifications.add((id: id, title: title, body: body));
  }
}
