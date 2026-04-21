import 'package:flutter/material.dart';

import '../../../core/data/demo_data_store.dart';
import '../../../core/models/campaign_model.dart';
import '../../../core/models/user_model.dart';

class AdminProvider extends ChangeNotifier {
  List<CampaignModel> pending = [];
  List<UserModel> users = [];
  bool loadingPending = false;
  bool loadingUsers = false;
  String? error;

  Future<void> loadPending() async {
    loadingPending = true;
    error = null;
    notifyListeners();
    try {
      pending = DemoDataStore.instance.pendingVerificationCampaigns();
    } catch (e) {
      error = e.toString();
    } finally {
      loadingPending = false;
      notifyListeners();
    }
  }

  Future<void> approve(String campaignId) async {
    DemoDataStore.instance.approveCampaign(campaignId);
    pending.removeWhere((c) => c.id == campaignId);
    notifyListeners();
  }

  Future<void> reject(String campaignId, String reason) async {
    DemoDataStore.instance.rejectCampaign(campaignId);
    pending.removeWhere((c) => c.id == campaignId);
    notifyListeners();
  }

  Future<void> loadUsers() async {
    loadingUsers = true;
    notifyListeners();
    try {
      users = DemoDataStore.instance.allUsers;
    } finally {
      loadingUsers = false;
      notifyListeners();
    }
  }

  Future<void> deleteUser(String id) async {
    DemoDataStore.instance.deleteUser(id);
    users = DemoDataStore.instance.allUsers;
    notifyListeners();
  }

  Future<Map<String, dynamic>> adminStats() async => DemoDataStore.instance.adminStats();

  Future<Map<String, dynamic>> platformAnalytics() async =>
      DemoDataStore.instance.platformAnalytics();
}
