import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/data/demo_data_store.dart';
import '../../campaigns/providers/campaign_provider.dart';
import '../widgets/campaign_card.dart';

class CampaignListScreen extends StatefulWidget {
  const CampaignListScreen({super.key});

  @override
  State<CampaignListScreen> createState() => _CampaignListScreenState();
}

class _CampaignListScreenState extends State<CampaignListScreen> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  final _refresh = RefreshController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CampaignProvider>().load(refresh: true);
    });
    _scroll.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 200) {
      context.read<CampaignProvider>().loadMore();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    _refresh.dispose();
    super.dispose();
  }

  Future<void> _filters() async {
    final locCtrl = TextEditingController();
    String cat = '';
    double progSlider = 0;
    await showModalBottomSheet(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (context, setModal) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Category'),
                  value: cat.isEmpty ? '' : cat,
                  items: [
                    const DropdownMenuItem(value: '', child: Text('Any')),
                    ...DemoDataStore.categoryLabels.map(
                      (label) => DropdownMenuItem(value: label, child: Text(label)),
                    ),
                  ],
                  onChanged: (v) => setModal(() => cat = v ?? ''),
                ),
                TextField(
                  controller: locCtrl,
                  decoration: const InputDecoration(labelText: 'Location contains'),
                ),
                Row(
                  children: [
                    const Expanded(child: Text('Min. progress %')),
                    Expanded(
                      child: Slider(
                        value: progSlider,
                        max: 100,
                        divisions: 10,
                        label: '${progSlider.round()}%',
                        onChanged: (v) => setModal(() => progSlider = v),
                      ),
                    ),
                  ],
                ),
                FilledButton(
                  onPressed: () {
                    final loc = locCtrl.text.trim().isEmpty ? null : locCtrl.text.trim();
                    context.read<CampaignProvider>().setFilters(
                          category: cat.isEmpty ? null : cat,
                          location: loc,
                          minProgress: progSlider == 0 ? null : progSlider,
                        );
                    Navigator.pop(context);
                  },
                  child: const Text('Apply'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<CampaignProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campaigns'),
        actions: [
          IconButton(onPressed: _filters, icon: const Icon(Icons.filter_list)),
        ],
      ),
      body: Column(
        children: [
          if (prov.showingCached)
            const Material(
              color: Color(0xFFFFF8E1),
              child: ListTile(
                dense: true,
                leading: Icon(Icons.cloud_off),
                title: Text('Showing cached results (offline or error)'),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: TextField(
              controller: _search,
              decoration: InputDecoration(
                hintText: 'Search campaigns…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () {
                    prov.setSearch(_search.text);
                  },
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
              onSubmitted: prov.setSearch,
            ),
          ),
          Expanded(
            child: prov.loading && prov.campaigns.isEmpty
                ? ListView.builder(
                    itemCount: 6,
                    itemBuilder: (_, i) => Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                      child: Shimmer.fromColors(
                        baseColor: Colors.grey.shade300,
                        highlightColor: Colors.grey.shade100,
                        child: Container(height: 220, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12))),
                      ),
                    ),
                  )
                : prov.error != null && prov.campaigns.isEmpty
                    ? Center(child: Text(prov.error!))
                    : SmartRefresher(
                        controller: _refresh,
                        onRefresh: () async {
                          await prov.load(refresh: true);
                          _refresh.refreshCompleted();
                        },
                        child: prov.campaigns.isEmpty
                            ? const Center(child: Text('No campaigns found'))
                            : ListView.builder(
                                controller: _scroll,
                                padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
                                itemCount: prov.campaigns.length,
                                itemBuilder: (_, i) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: CampaignCard(campaign: prov.campaigns[i]),
                                ),
                              ),
                      ),
          ),
        ],
      ),
    );
  }
}
