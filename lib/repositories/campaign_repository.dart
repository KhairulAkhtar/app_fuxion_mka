import 'package:app_fuxion_mka/data/campaign_cache.dart';
import 'package:app_fuxion_mka/models/campaign.dart';
import 'package:app_fuxion_mka/services/campaign_service.dart';

class CampaignRepository {
  CampaignRepository({required CampaignCache cache, CampaignService? service})
    : _cache = cache,
      _service = service ?? CampaignService();

  final CampaignCache _cache;
  final CampaignService _service;

  Future<List<Campaign>?> getCachedCampaigns() {
    return _cache.readCampaigns();
  }

  Future<List<Campaign>> refreshCampaigns() async {
    final campaigns = await _service.fetchCampaigns();
    await _cache.writeCampaigns(campaigns);
    return campaigns;
  }
}
