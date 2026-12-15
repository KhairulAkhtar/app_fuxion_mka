import 'dart:convert';

import 'package:app_fuxion_mka/data/mock_campaign_data_source.dart';
import 'package:app_fuxion_mka/models/campaign.dart';

class CampaignService {
  CampaignService({MockCampaignDataSource? dataSource})
    : _dataSource = dataSource ?? MockCampaignDataSource();

  final MockCampaignDataSource _dataSource;

  Future<List<Campaign>> fetchCampaigns() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));

    return Campaign.listFromJson(jsonDecode(_dataSource.campaignsJson));
  }
}
