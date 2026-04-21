import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/data/demo_data_store.dart';
import '../../../core/models/campaign_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/utils/formatters.dart';
import '../../auth/providers/auth_provider.dart';
import '../../campaigns/providers/campaign_provider.dart';
import '../widgets/campaign_progress_bar.dart';

class CampaignDetailScreen extends StatefulWidget {
  const CampaignDetailScreen({super.key, required this.id});

  final String id;

  @override
  State<CampaignDetailScreen> createState() => _CampaignDetailScreenState();
}

class _CampaignDetailScreenState extends State<CampaignDetailScreen> with SingleTickerProviderStateMixin {
  CampaignModel? _c;
  List<Map<String, dynamic>> _donors = [];
  bool _loading = true;
  String? _error;
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final c = DemoDataStore.instance.campaignById(widget.id);
      if (c == null) {
        _error = 'Not found';
        _c = null;
      } else {
        _c = c;
        _donors = DemoDataStore.instance.donationTrackingForCampaign(widget.id);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _aiBadge(UserRole viewer) {
    final c = _c;
    if (c == null) return const SizedBox.shrink();
    if (viewer != UserRole.donor) {
      return Chip(label: Text(c.verified ? 'Live' : 'Pending review'));
    }
    final score = c.fraudScore;
    Color col;
    String label;
    if (score < 30) {
      col = Colors.green;
      label = '✓ AI Verified';
    } else if (score < 60) {
      col = Colors.amber.shade800;
      label = '⚠ Under Review';
    } else {
      col = Colors.red;
      label = '🚫 Flagged';
    }
    return Chip(backgroundColor: col.withOpacity(0.15), label: Text(label, style: TextStyle(color: col)));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final role = auth.user?.role ?? UserRole.donor;
    final uid = auth.user?.id;

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null || _c == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(_error ?? 'Error')));
    }
    final c = _c!;
    final isOwner = uid != null && c.creatorId == uid;

    return Scaffold(
      appBar: AppBar(
        title: Text(c.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (isOwner) ...[
            IconButton(onPressed: () => context.push('/campaigns/${c.id}/edit'), icon: const Icon(Icons.edit)),
            IconButton(
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Delete campaign?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                      FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                    ],
                  ),
                );
                if (ok == true && mounted) {
                  DemoDataStore.instance.removeCampaign(c.id);
                  await context.read<CampaignProvider>().load(refresh: true);
                  if (mounted) context.pop();
                }
              },
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 200,
            width: double.infinity,
            child: c.coverImageUrl != null && c.coverImageUrl!.isNotEmpty
                ? CachedNetworkImage(imageUrl: c.coverImageUrl!, fit: BoxFit.cover)
                : Container(color: Colors.grey.shade300),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(c.title, style: Theme.of(context).textTheme.titleLarge)),
                    _aiBadge(role),
                  ],
                ),
                TextButton(
                  onPressed: () {},
                  child: Text('Organizer: ${c.organizerName ?? "Unknown"}'),
                ),
                CampaignProgressBar(percent: c.progressPercent),
                Text('${Formatters.money(c.raisedAmount)} raised of ${Formatters.money(c.goalAmount)}'),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(label: Text(c.category)),
                    if (c.location != null && c.location!.isNotEmpty) Chip(label: Text(c.location!)),
                  ],
                ),
                ExpansionTile(title: const Text('Story'), children: [Text(c.description)]),
                if (c.mediaUrls.length > 1)
                  SizedBox(
                    height: 96,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: c.mediaUrls.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) => ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: CachedNetworkImage(imageUrl: c.mediaUrls[i], width: 120, fit: BoxFit.cover),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          TabBar(
            controller: _tabs,
            tabs: const [
              Tab(text: 'Updates'),
              Tab(text: 'Discussion'),
              Tab(text: 'Donors'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                ListView(
                  padding: const EdgeInsets.all(12),
                  children: c.updates.isEmpty
                      ? [const Text('No updates yet.')]
                      : c.updates
                          .map(
                            (u) => ListTile(
                              title: Text(u['title']?.toString() ?? ''),
                              subtitle: Text(u['content']?.toString() ?? ''),
                            ),
                          )
                          .toList(),
                ),
                const Center(child: Text('Use Messages to contact the organizer.')),
                ListView.builder(
                  itemCount: _donors.length,
                  itemBuilder: (_, i) {
                    final d = _donors[i];
                    final donor = d['donor'];
                    String name = 'Supporter';
                    if (donor is Map) name = (donor['username'] ?? donor['email'] ?? 'Supporter').toString();
                    return ListTile(
                      leading: const Icon(Icons.favorite),
                      title: Text(name),
                      subtitle: Text(Formatters.money((d['amount'] is num) ? (d['amount'] as num).toDouble() : 0)),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: role == UserRole.donor && c.verified && !c.adminPaused
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: AppColors.accent),
                  onPressed: () => context.push('/donate/${c.id}'),
                  child: const Text('Donate now'),
                ),
              ),
            )
          : null,
    );
  }
}
