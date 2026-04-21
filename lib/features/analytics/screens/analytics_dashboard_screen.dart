import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/data/demo_data_store.dart';
import '../../../core/models/user_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../widgets/donation_chart.dart';

class AnalyticsDashboardScreen extends StatefulWidget {
  const AnalyticsDashboardScreen({super.key});

  @override
  State<AnalyticsDashboardScreen> createState() => _AnalyticsDashboardScreenState();
}

class _AnalyticsDashboardScreenState extends State<AnalyticsDashboardScreen> {
  Map<String, dynamic> _data = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final auth = context.read<AuthProvider>();
    final role = auth.user?.role ?? UserRole.donor;
    final uid = auth.user?.id ?? '';
    setState(() => _loading = true);
    try {
      if (role == UserRole.admin) {
        _data = DemoDataStore.instance.adminAnalyticsCharts();
      } else if (role == UserRole.fundraiser) {
        _data = DemoDataStore.instance.fundraiserAnalytics(uid);
      } else {
        _data = {};
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final role = context.watch<AuthProvider>().user?.role ?? UserRole.donor;
    if (role == UserRole.donor) {
      return Scaffold(
        appBar: AppBar(title: const Text('Analytics')),
        body: const Center(child: Text('Analytics is available for fundraisers and admins.')),
      );
    }
    Map<String, dynamic> overview = {};
    List trends = [];
    List camps = [];
    if (role == UserRole.admin) {
      final p = (_data['platform'] is Map) ? Map<String, dynamic>.from(_data['platform']) : <String, dynamic>{};
      overview = {
        'totalRaised': p['totalRaised'],
        'totalDonors': p['totalDonations'],
        'totalCampaigns': p['totalCampaigns'],
      };
      trends = (_data['userGrowth'] as List?) ?? [];
    } else {
      overview = (_data['overview'] is Map) ? Map<String, dynamic>.from(_data['overview']) : <String, dynamic>{};
      trends = (_data['trends'] as List?) ?? [];
      camps = (_data['campaigns'] as List?) ?? [];
    }
    final labels = trends.map((e) => (e['_id'] ?? '').toString()).toList();
    final vals = trends.map((e) {
      if (role == UserRole.admin) {
        return (e['count'] is num) ? (e['count'] as num).toDouble() : 0.0;
      }
      return (e['amount'] is num) ? (e['amount'] as num).toDouble() : 0.0;
    }).toList();
    final cLabels = camps.map((e) => (e['title'] ?? '').toString()).toList();
    final cVals = camps.map((e) => (e['raised'] is num) ? (e['raised'] as num).toDouble() : 0.0).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _card('Total raised', '\$${overview['totalRaised'] ?? 0}'),
                _card(role == UserRole.admin ? 'Donation txns' : 'Total donors', '${overview['totalDonors'] ?? 0}'),
                _card('Campaigns', '${overview['totalCampaigns'] ?? 0}'),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              role == UserRole.admin ? 'Activity by day (demo)' : 'Donations over time (demo)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            DonationLineChart(labels: labels, values: vals),
            if (role != UserRole.admin) ...[
              const SizedBox(height: 24),
              Text('Raised per campaign', style: Theme.of(context).textTheme.titleMedium),
              DonationBarChart(labels: cLabels, values: cVals),
            ],
            const SizedBox(height: 12),
            const Text(
              'Charts use the same mock week series as the web `mockData.ts` sample.',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(String t, String v) {
    return SizedBox(
      width: 160,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t, style: const TextStyle(fontSize: 12, color: Colors.black54)),
              const SizedBox(height: 4),
              Text(v, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}
