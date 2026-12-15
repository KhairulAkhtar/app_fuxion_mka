import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'package:app_fuxion_mka/data/hive_campaign_cache.dart';
import 'package:app_fuxion_mka/repositories/campaign_repository.dart';
import 'package:app_fuxion_mka/services/biometric_authenticator.dart';
import 'package:app_fuxion_mka/services/campaign_alert_service.dart';
import 'package:app_fuxion_mka/views/biometric_lock_gate.dart';
import 'package:app_fuxion_mka/viewmodels/campaign_view_model.dart';
import 'package:app_fuxion_mka/views/campaign_dashboard_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final campaignBox = await Hive.openBox<String>('campaign_cache');
  final alertStateBox = await Hive.openBox<bool>('campaign_alert_state');

  runApp(
    MyApp(
      repository: CampaignRepository(cache: HiveCampaignCache(campaignBox)),
      authenticator: LocalBiometricAuthenticator(),
      alertNotifier: LocalCampaignAlertService(
        alertedCampaigns: alertStateBox,
        notificationClient: FlutterLocalNotificationClient(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.repository,
    required this.authenticator,
    this.alertNotifier,
  });

  final CampaignRepository repository;
  final BiometricAuthenticator authenticator;
  final CampaignAlertNotifier? alertNotifier;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campaign Monitor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF265D97)),
        useMaterial3: true,
      ),
      home: BiometricLockGate(
        authenticator: authenticator,
        child: ChangeNotifierProvider(
          create: (_) => CampaignViewModel(
            repository: repository,
            alertNotifier: alertNotifier,
          )..loadCampaigns(),
          child: const CampaignDashboardPage(),
        ),
      ),
    );
  }
}
