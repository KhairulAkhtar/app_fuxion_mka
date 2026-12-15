import 'package:flutter/foundation.dart';

import 'package:app_fuxion_mka/models/campaign.dart';
import 'package:app_fuxion_mka/repositories/campaign_repository.dart';

class CampaignViewModel extends ChangeNotifier {
  CampaignViewModel({required CampaignRepository repository})
    : _repository = repository;

  final CampaignRepository _repository;

  List<Campaign> _campaigns = const [];
  Object? _error;
  bool _isLoading = false;

  List<Campaign> get campaigns => List.unmodifiable(_campaigns);
  Object? get error => _error;
  bool get isLoading => _isLoading;

  Future<void> loadCampaigns() => _fetchCampaigns();

  Future<void> refreshCampaigns() => _fetchCampaigns();

  Future<void> _fetchCampaigns() async {
    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final cachedCampaigns = await _repository.getCachedCampaigns();
      if (cachedCampaigns != null) {
        _campaigns = cachedCampaigns;
        _isLoading = false;
        notifyListeners();
      }

      _campaigns = await _repository.refreshCampaigns();
    } catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
