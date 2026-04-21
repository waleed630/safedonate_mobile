import 'package:flutter/material.dart';

import '../../../core/data/demo_data_store.dart';
import '../../../core/models/campaign_model.dart';

class CampaignProvider extends ChangeNotifier {
  final List<CampaignModel> campaigns = [];
  String? search;
  String? categoryFilter;
  String? locationFilter;
  double? minProgressFilter;
  bool loading = false;
  String? error;
  bool showingCached = false;
  int page = 0;
  final int pageSize = 10;
  List<CampaignModel> _full = [];

  Future<void> load({bool refresh = false}) async {
    loading = true;
    error = null;
    if (refresh) page = 0;
    notifyListeners();
    try {
      _full = DemoDataStore.instance.filteredCampaigns(
        search: search,
        category: categoryFilter,
        location: locationFilter,
        minProgress: minProgressFilter,
      );
      showingCached = false;
      _applyPage(reset: true);
    } catch (e) {
      error = e.toString();
      _full = [];
      campaigns.clear();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void _applyPage({bool reset = false}) {
    if (reset) page = 0;
    final end = (page + 1) * pageSize;
    campaigns
      ..clear()
      ..addAll(_full.take(end));
  }

  void loadMore() {
    if (campaigns.length >= _full.length) return;
    page++;
    _applyPage();
    notifyListeners();
  }

  void setSearch(String? s) {
    search = s;
    load(refresh: true);
  }

  void setFilters({String? category, String? location, double? minProgress}) {
    categoryFilter = category;
    locationFilter = location;
    minProgressFilter = minProgress;
    load(refresh: true);
  }
}
