import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../admin/providers/admin_provider.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  Map<String, dynamic> _stats = {};
  Map<String, dynamic> _platform = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final a = context.read<AdminProvider>();
      _stats = await a.adminStats();
      _platform = await a.platformAnalytics();
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Overview', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('Pending reviews: ${_stats['pendingReviewCount'] ?? '—'}'),
          Text('Active campaigns: ${_stats['activeCampaignsCount'] ?? '—'}'),
          Text('Total users: ${_stats['totalUsersCount'] ?? '—'}'),
          if (_platform['platform'] is Map) ...[
            const SizedBox(height: 8),
            Text('Platform donations: ${_platform['platform']['totalDonations'] ?? '—'}'),
            Text('Total raised (platform): \$${_platform['platform']['totalRaised'] ?? '—'}'),
          ],
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.rule_folder_outlined),
            title: const Text('Pending campaigns'),
            subtitle: const Text('AI-assisted verification queue'),
            onTap: () => context.push('/admin/campaigns/pending'),
          ),
          ListTile(
            leading: const Icon(Icons.people_outline),
            title: const Text('User management'),
            onTap: () => context.push('/admin/users'),
          ),
          ListTile(
            leading: const Icon(Icons.analytics_outlined),
            title: const Text('Fundraiser-style charts'),
            subtitle: const Text('Open Analytics tab for charts; platform totals above.'),
            onTap: () => context.go('/analytics'),
          ),
        ],
      ),
    );
  }
}
