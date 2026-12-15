import 'package:app_fuxion_mka/models/campaign.dart';

abstract interface class CampaignCache {
  Future<List<Campaign>?> readCampaigns();

  Future<void> writeCampaigns(List<Campaign> campaigns);
}
