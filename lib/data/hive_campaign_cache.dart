import 'dart:convert';

import 'package:hive/hive.dart';

import 'package:app_fuxion_mka/data/campaign_cache.dart';
import 'package:app_fuxion_mka/models/campaign.dart';

class HiveCampaignCache implements CampaignCache {
  HiveCampaignCache(this._box);

  static const _campaignsKey = 'campaigns';

  final Box<String> _box;

  @override
  Future<List<Campaign>?> readCampaigns() async {
    final json = _box.get(_campaignsKey);
    if (json == null) return null;

    return Campaign.listFromJson(jsonDecode(json));
  }

  @override
  Future<void> writeCampaigns(List<Campaign> campaigns) async {
    final json = jsonEncode(
      campaigns.map((campaign) => campaign.toJson()).toList(),
    );
    await _box.put(_campaignsKey, json);
  }
}
