import 'package:flutter/material.dart';

import '../../../core/data/demo_data_store.dart';
import '../../../core/models/donation_model.dart';

class DonationProvider extends ChangeNotifier {
  List<DonationModel> history = [];
  bool loading = false;
  String? error;

  double get totalDonated => history.fold(0, (a, b) => a + b.amount);

  Future<void> loadHistory(String userId) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      history = DemoDataStore.instance.donationHistoryForUser(userId);
    } catch (e) {
      error = e.toString();
      history = [];
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Static demo: records a completed donation locally (no Stripe).
  Future<void> recordDemoDonation({
    required String donorId,
    String? donorName,
    required String campaignId,
    required double amount,
  }) async {
    DemoDataStore.instance.recordDonation(
      donorId: donorId,
      donorName: donorName,
      campaignId: campaignId,
      amount: amount,
    );
    await loadHistory(donorId);
  }

  Future<void> verifySession(String sessionId) async {}
}
