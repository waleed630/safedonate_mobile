import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../../admin/providers/admin_provider.dart';
import '../../campaigns/providers/campaign_provider.dart';

class PendingCampaignsScreen extends StatefulWidget {
  const PendingCampaignsScreen({super.key});

  @override
  State<PendingCampaignsScreen> createState() => _PendingCampaignsScreenState();
}

class _PendingCampaignsScreenState extends State<PendingCampaignsScreen> {
  final _refresh = RefreshController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<AdminProvider>().loadPending());
  }

  Color _scoreColor(double fraud0to100) {
    if (fraud0to100 < 30) return Colors.green;
    if (fraud0to100 < 60) return Colors.amber.shade800;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AdminProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Pending campaigns')),
      body: SmartRefresher(
        controller: _refresh,
        onRefresh: () async {
          await prov.loadPending();
          _refresh.refreshCompleted();
        },
        child: prov.loadingPending
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                itemCount: prov.pending.length,
                itemBuilder: (_, i) {
                  final c = prov.pending[i];
                  final score = c.fraudScore;
                  final col = _scoreColor(score);
                  return Card(
                    margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.title, style: Theme.of(context).textTheme.titleMedium),
                          Text('Goal: \$${c.goalAmount.toStringAsFixed(0)}'),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Chip(
                              backgroundColor: col.withOpacity(0.15),
                              label: Text('AI / fraud score: ${score.toStringAsFixed(0)}%', style: TextStyle(color: col)),
                            ),
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton(
                                  style: FilledButton.styleFrom(backgroundColor: Colors.green),
                                  onPressed: () async {
                                    try {
                                      await prov.approve(c.id);
                                      if (context.mounted) await context.read<CampaignProvider>().load(refresh: true);
                                    } catch (e) {
                                      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
                                    }
                                  },
                                  child: const Text('Approve'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: FilledButton(
                                  style: FilledButton.styleFrom(backgroundColor: Colors.red),
                                  onPressed: () async {
                                    final reason = TextEditingController();
                                    final ok = await showDialog<bool>(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        title: const Text('Reject reason'),
                                        content: TextField(controller: reason, decoration: const InputDecoration(hintText: 'Required')),
                                        actions: [
                                          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                                          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Reject')),
                                        ],
                                      ),
                                    );
                                    if (ok == true && reason.text.trim().isNotEmpty) {
                                      try {
                                        await prov.reject(c.id, reason.text.trim());
                                        if (context.mounted) await context.read<CampaignProvider>().load(refresh: true);
                                      } catch (e) {
                                        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
                                      }
                                    }
                                  },
                                  child: const Text('Reject'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
