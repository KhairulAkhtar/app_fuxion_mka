import 'package:flutter/foundation.dart';

import 'package:app_fuxion_mka/models/campaign.dart';
import 'package:app_fuxion_mka/repositories/campaign_repository.dart';
import 'package:app_fuxion_mka/services/campaign_alert_service.dart';

class CampaignViewModel extends ChangeNotifier {
  CampaignViewModel({
    required CampaignRepository repository,
    CampaignAlertNotifier? alertNotifier,
  }) : _repository = repository,
       _alertNotifier = alertNotifier;

  final CampaignRepository _repository;
  final CampaignAlertNotifier? _alertNotifier;

  List<Campaign> _campaigns = const [];
  Object? _error;
  Object? _alertError;
  bool _isLoading = false;

  List<Campaign> get campaigns => List.unmodifiable(_campaigns);
  Object? get error => _error;
  Object? get alertError => _alertError;
  bool get isLoading => _isLoading;

  Future<void> loadCampaigns() => _fetchCampaigns();

  Future<void> refreshCampaigns() => _fetchCampaigns();

  Future<void> resendCampaignAlert(Campaign campaign) async {
    if (_alertNotifier == null) return;

    try {
      await _alertNotifier.notifyForCampaign(campaign);
      _alertError = null;
    } catch (error) {
      _alertError = error;
    }
    notifyListeners();
  }

  Future<void> _fetchCampaigns() async {
    if (_isLoading) return;

    var shouldCheckAlerts = _campaigns.isNotEmpty;
    _isLoading = true;
    _error = null;
    _alertError = null;
    notifyListeners();

    try {
      final cachedCampaigns = await _repository.getCachedCampaigns();
      if (cachedCampaigns != null) {
        _campaigns = cachedCampaigns;
        shouldCheckAlerts = true;
        _isLoading = false;
        notifyListeners();
      }

      _campaigns = await _repository.refreshCampaigns();
      shouldCheckAlerts = true;
    } catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    if (shouldCheckAlerts && _alertNotifier != null) {
      try {
        await _alertNotifier.notifyForCampaigns(_campaigns);
      } catch (error) {
        _alertError = error;
        notifyListeners();
      }
    }
  }
}
