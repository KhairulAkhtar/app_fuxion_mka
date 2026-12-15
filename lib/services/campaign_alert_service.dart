import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive/hive.dart';

import 'package:app_fuxion_mka/models/campaign.dart';

const campaignFailureThreshold = 0.20;

abstract interface class CampaignAlertNotifier {
  Future<void> notifyForCampaigns(List<Campaign> campaigns);

  Future<void> notifyForCampaign(Campaign campaign);
}

abstract interface class CampaignNotificationClient {
  Future<void> initialize();

  Future<bool> requestPermission();

  Future<void> show({
    required int id,
    required String title,
    required String body,
  });
}

class LocalCampaignAlertService implements CampaignAlertNotifier {
  LocalCampaignAlertService({
    required Box<bool> alertedCampaigns,
    required CampaignNotificationClient notificationClient,
  }) : _alertedCampaigns = alertedCampaigns,
       _notificationClient = notificationClient;

  final Box<bool> _alertedCampaigns;
  final CampaignNotificationClient _notificationClient;

  @override
  Future<void> notifyForCampaigns(List<Campaign> campaigns) async {
    final criticalCampaigns = campaigns
        .where((campaign) => campaign.failureRate > campaignFailureThreshold)
        .toList(growable: false);
    final criticalCampaignIds = criticalCampaigns
        .map((campaign) => campaign.id)
        .toSet();

    for (final alertedId in _alertedCampaigns.keys.whereType<String>()) {
      if (!criticalCampaignIds.contains(alertedId)) {
        await _alertedCampaigns.delete(alertedId);
      }
    }

    final campaignsToNotify = criticalCampaigns
        .where((campaign) => _alertedCampaigns.get(campaign.id) != true)
        .toList(growable: false);
    if (campaignsToNotify.isEmpty) return;

    await _sendNotifications(campaignsToNotify);
  }

  @override
  Future<void> notifyForCampaign(Campaign campaign) async {
    if (campaign.failureRate <= campaignFailureThreshold) return;
    await _sendNotifications([campaign]);
  }

  Future<void> _sendNotifications(List<Campaign> campaigns) async {
    await _notificationClient.initialize();
    if (!await _notificationClient.requestPermission()) {
      throw const NotificationPermissionDeniedException();
    }

    for (final campaign in campaigns) {
      final failurePercentage = (campaign.failureRate * 100).toStringAsFixed(1);
      await _notificationClient.show(
        id: campaign.id.hashCode & 0x7fffffff,
        title: 'Critical campaign failure',
        body:
            '${campaign.name} has a $failurePercentage% failure rate, above the 20% threshold.',
      );
      await _alertedCampaigns.put(campaign.id, true);
    }
  }
}

class NotificationPermissionDeniedException implements Exception {
  const NotificationPermissionDeniedException();

  @override
  String toString() =>
      'Notification permission was denied. Enable notifications to receive campaign alerts.';
}

class FlutterLocalNotificationClient implements CampaignNotificationClient {
  FlutterLocalNotificationClient({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _channelId = 'critical_campaign_alerts';
  static const _channelName = 'Critical campaign alerts';
  static const _channelDescription =
      'Alerts when campaign failure rates exceed the critical threshold.';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _isInitialized = false;

  @override
  Future<void> initialize() async {
    if (_isInitialized) return;

    final platform = defaultTargetPlatform;
    if (platform != TargetPlatform.android &&
        platform != TargetPlatform.iOS &&
        platform != TargetPlatform.macOS) {
      throw UnsupportedError(
        'Campaign notifications are configured for Android and Apple devices.',
      );
    }

    final appleSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      settings: InitializationSettings(
        android: platform == TargetPlatform.android
            ? const AndroidInitializationSettings('@mipmap/ic_launcher')
            : null,
        iOS: platform == TargetPlatform.iOS ? appleSettings : null,
        macOS: platform == TargetPlatform.macOS ? appleSettings : null,
      ),
    );
    _isInitialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? true;
    }

    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      return await ios.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }

    final macos = _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >();
    if (macos != null) {
      return await macos.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }

    return false;
  }

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
  }) {
    const appleDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    return _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: appleDetails,
        macOS: appleDetails,
      ),
    );
  }
}
