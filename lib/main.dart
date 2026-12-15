import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'package:app_fuxion_mka/data/hive_campaign_cache.dart';
import 'package:app_fuxion_mka/repositories/campaign_repository.dart';
import 'package:app_fuxion_mka/viewmodels/campaign_view_model.dart';
import 'package:app_fuxion_mka/views/campaign_dashboard_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final campaignBox = await Hive.openBox<String>('campaign_cache');

  runApp(
    MyApp(
      repository: CampaignRepository(cache: HiveCampaignCache(campaignBox)),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.repository});

  final CampaignRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campaign Monitor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF265D97)),
        useMaterial3: true,
      ),
      home: ChangeNotifierProvider(
        create: (_) =>
            CampaignViewModel(repository: repository)..loadCampaigns(),
        child: const CampaignDashboardPage(),
      ),
    );
  }
}
