import 'dart:io';

import 'package:app_fuxion_mka/data/hive_campaign_cache.dart';
import 'package:app_fuxion_mka/models/campaign.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory tempDirectory;
  late Box<String> box;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'campaign-cache-test-',
    );
    Hive.init(tempDirectory.path);
    box = await Hive.openBox<String>('campaigns');
  });

  tearDown(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  test('reads and replaces the cached campaign snapshot', () async {
    final cache = HiveCampaignCache(box);
    final firstSnapshot = [_campaign(id: 'first')];
    final latestSnapshot = [_campaign(id: 'latest')];

    expect(await cache.readCampaigns(), isNull);

    await cache.writeCampaigns(firstSnapshot);
    expect((await cache.readCampaigns())?.single.id, 'first');

    await cache.writeCampaigns(latestSnapshot);
    expect((await cache.readCampaigns())?.single.id, 'latest');
  });
}

Campaign _campaign({required String id}) {
  return Campaign(
    id: id,
    name: 'Campaign $id',
    tenant: 'Company A',
    sent: 100,
    failed: 2,
    pending: 3,
    status: CampaignStatus.healthy,
    updatedAt: DateTime.utc(2026, 12, 15),
  );
}
