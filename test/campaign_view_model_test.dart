import 'dart:async';

import 'package:app_fuxion_mka/data/campaign_cache.dart';
import 'package:app_fuxion_mka/models/campaign.dart';
import 'package:app_fuxion_mka/repositories/campaign_repository.dart';
import 'package:app_fuxion_mka/services/campaign_alert_service.dart';
import 'package:app_fuxion_mka/services/campaign_service.dart';
import 'package:app_fuxion_mka/viewmodels/campaign_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CampaignViewModel', () {
    test(
      'shows cached campaigns first and replaces cache with latest',
      () async {
        final cachedCampaigns = [_campaign(id: 'cached-campaign')];
        final latestCampaigns = [_campaign(id: 'latest-campaign')];
        final cache = _MemoryCampaignCache(cachedCampaigns);
        final latestResponse = Completer<List<Campaign>>();
        final repository = CampaignRepository(
          cache: cache,
          service: _FakeCampaignService(() => latestResponse.future),
        );
        final viewModel = CampaignViewModel(repository: repository);

        final loading = viewModel.loadCampaigns();
        await Future<void>.delayed(Duration.zero);

        expect(viewModel.campaigns, cachedCampaigns);

        latestResponse.complete(latestCampaigns);
        await loading;

        expect(viewModel.campaigns, latestCampaigns);
        expect(cache.campaigns, latestCampaigns);
      },
    );

    test('keeps cached campaigns and exposes refresh errors', () async {
      final cachedCampaigns = [_campaign()];
      final cache = _MemoryCampaignCache(cachedCampaigns);
      final repository = CampaignRepository(
        cache: cache,
        service: _FakeCampaignService(() async {
          throw StateError('service unavailable');
        }),
      );
      final viewModel = CampaignViewModel(repository: repository);

      await viewModel.loadCampaigns();

      expect(viewModel.campaigns, cachedCampaigns);
      expect(viewModel.error, isA<StateError>());
    });

    test('checks fetched campaign failures for local alerts', () async {
      final criticalCampaign = _campaign(
        id: 'critical-campaign',
        sent: 70,
        failed: 21,
        pending: 9,
        status: CampaignStatus.highFailure,
      );
      final notifier = _FakeCampaignAlertNotifier();
      final viewModel = CampaignViewModel(
        repository: CampaignRepository(
          cache: _MemoryCampaignCache(),
          service: _FakeCampaignService(() async => [criticalCampaign]),
        ),
        alertNotifier: notifier,
      );

      await viewModel.loadCampaigns();

      expect(notifier.campaigns, [criticalCampaign]);
    });

    test('resends an alert for the selected campaign', () async {
      final criticalCampaign = _campaign(
        id: 'critical-campaign',
        sent: 70,
        failed: 21,
        pending: 9,
        status: CampaignStatus.highFailure,
      );
      final notifier = _FakeCampaignAlertNotifier();
      final viewModel = CampaignViewModel(
        repository: CampaignRepository(
          cache: _MemoryCampaignCache(),
          service: _FakeCampaignService(() async => [criticalCampaign]),
        ),
        alertNotifier: notifier,
      );

      await viewModel.resendCampaignAlert(criticalCampaign);

      expect(notifier.manuallyNotifiedCampaign, criticalCampaign);
      expect(viewModel.alertError, isNull);
    });

    test('surfaces local alert failures separately from data errors', () async {
      final viewModel = CampaignViewModel(
        repository: CampaignRepository(
          cache: _MemoryCampaignCache(),
          service: _FakeCampaignService(() async => [_campaign()]),
        ),
        alertNotifier: _FakeCampaignAlertNotifier(
          error: StateError('permission unavailable'),
        ),
      );

      await viewModel.loadCampaigns();

      expect(viewModel.campaigns, hasLength(1));
      expect(viewModel.error, isNull);
      expect(viewModel.alertError, isA<StateError>());
    });
  });
}

Campaign _campaign({
  String id = 'test-campaign',
  int sent = 10,
  int failed = 1,
  int pending = 2,
  CampaignStatus status = CampaignStatus.healthy,
}) {
  return Campaign(
    id: id,
    name: 'Test Campaign',
    sent: sent,
    failed: failed,
    pending: pending,
    status: status,
    updatedAt: DateTime.utc(2026, 12, 15),
  );
}

class _MemoryCampaignCache implements CampaignCache {
  _MemoryCampaignCache([this.campaigns]);

  List<Campaign>? campaigns;

  @override
  Future<List<Campaign>?> readCampaigns() async => campaigns;

  @override
  Future<void> writeCampaigns(List<Campaign> newCampaigns) async {
    campaigns = List.unmodifiable(newCampaigns);
  }
}

class _FakeCampaignService extends CampaignService {
  _FakeCampaignService(this.fetch);

  final Future<List<Campaign>> Function() fetch;

  @override
  Future<List<Campaign>> fetchCampaigns() => fetch();
}

class _FakeCampaignAlertNotifier implements CampaignAlertNotifier {
  _FakeCampaignAlertNotifier({this.error});

  final Object? error;
  List<Campaign>? campaigns;
  Campaign? manuallyNotifiedCampaign;

  @override
  Future<void> notifyForCampaigns(List<Campaign> campaigns) async {
    this.campaigns = campaigns;
    if (error != null) throw error!;
  }

  @override
  Future<void> notifyForCampaign(Campaign campaign) async {
    manuallyNotifiedCampaign = campaign;
    if (error != null) throw error!;
  }
}
