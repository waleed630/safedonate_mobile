import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/data/demo_data_store.dart';
import '../../../core/models/campaign_model.dart';
import '../../../core/models/user_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/campaign_provider.dart';

class CreateCampaignScreen extends StatefulWidget {
  const CreateCampaignScreen({super.key, this.editId});

  final String? editId;

  @override
  State<CreateCampaignScreen> createState() => _CreateCampaignScreenState();
}

class _CreateCampaignScreenState extends State<CreateCampaignScreen> {
  int _step = 0;
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _location = TextEditingController();
  String _category = '';
  final _goal = TextEditingController();
  DateTime? _end;
  final List<XFile> _images = [];
  List<String> _categoryLabels = [];
  bool _loadingMeta = true;
  bool _submitting = false;
  CampaignModel? _existing;

  @override
  void initState() {
    super.initState();
    _loadMeta();
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _location.dispose();
    _goal.dispose();
    super.dispose();
  }

  Future<void> _loadMeta() async {
    try {
      _categoryLabels = List<String>.from(DemoDataStore.categoryLabels);
      if (_categoryLabels.isNotEmpty) _category = _categoryLabels.first;
      if (widget.editId != null) {
        final e = DemoDataStore.instance.campaignById(widget.editId!);
        if (e != null) {
          _existing = e;
          _title.text = e.title;
          _desc.text = e.description;
          _category = e.category;
          _goal.text = e.goalAmount.toStringAsFixed(0);
          _end = e.endDate;
          if (e.location != null) _location.text = e.location!;
        }
      }
    } finally {
      if (mounted) setState(() => _loadingMeta = false);
    }
  }

  Future<void> _pick() async {
    final p = await ImagePicker().pickMultiImage();
    if (p.isNotEmpty) setState(() => _images.addAll(p.take(6)));
  }

  Future<void> _submit() async {
    if (_title.text.trim().length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Title must be at least 8 characters.')));
      return;
    }
    if (_desc.text.trim().length < 40) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Description must be at least 40 characters.')));
      return;
    }
    if (_category.isEmpty || _goal.text.isEmpty || _end == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Complete all required fields.')));
      return;
    }
    final goalVal = double.tryParse(_goal.text.trim());
    if (goalVal == null || goalVal < 100) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Goal must be at least 100.')));
      return;
    }
    setState(() => _submitting = true);
    try {
      final auth = context.read<AuthProvider>();
      final uid = auth.user!.id;
      final org = auth.user!.username;
      if (widget.editId != null && _existing != null) {
        final ex = _existing!;
        final updated = CampaignModel(
          id: ex.id,
          title: _title.text.trim(),
          description: _desc.text.trim(),
          goalAmount: goalVal,
          raisedAmount: ex.raisedAmount,
          status: ex.status,
          category: _category,
          location: _location.text.trim().isEmpty ? null : _location.text.trim(),
          creatorId: ex.creatorId,
          coverImageUrl: ex.coverImageUrl,
          mediaUrls: ex.mediaUrls,
          createdAt: ex.createdAt,
          endDate: _end,
          verified: ex.verified,
          adminPaused: ex.adminPaused,
          fraudScore: ex.fraudScore,
          organizerName: ex.organizerName ?? org,
          updates: ex.updates,
        );
        DemoDataStore.instance.replaceCampaign(updated);
      } else {
        DemoDataStore.instance.addCampaign(
          title: _title.text.trim(),
          description: _desc.text.trim(),
          category: _category,
          goalAmount: goalVal,
          endDate: _end!,
          location: _location.text.trim().isEmpty ? null : _location.text.trim(),
          creatorId: uid,
          organizerName: org,
          imageUrls: const [],
        );
      }
      await context.read<CampaignProvider>().load(refresh: true);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Submitted'),
          content: const Text('Campaign saved locally (static demo). Fundraisers can see it under Profile → My campaigns.'),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
        ),
      );
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.user?.role != UserRole.fundraiser) {
      return Scaffold(
        appBar: AppBar(title: const Text('Create campaign')),
        body: const Center(child: Text('Only fundraiser accounts can create campaigns.')),
      );
    }
    if (_loadingMeta) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: Text(widget.editId == null ? 'Create campaign' : 'Edit campaign')),
      body: Stepper(
        currentStep: _step,
        onStepContinue: () {
          if (_step < 2) {
            setState(() => _step++);
          } else {
            _submit();
          }
        },
        onStepCancel: () {
          if (_step > 0) setState(() => _step--);
        },
        steps: [
          Step(
            title: const Text('Basics'),
            content: Column(
              children: [
                TextField(controller: _title, decoration: const InputDecoration(labelText: 'Title')),
                TextField(controller: _desc, maxLines: 5, decoration: const InputDecoration(labelText: 'Description / story')),
                DropdownButtonFormField<String>(
                  value: _category.isEmpty ? null : _category,
                  items: _categoryLabels.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setState(() => _category = v ?? ''),
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
                TextField(controller: _location, decoration: const InputDecoration(labelText: 'Location (optional)')),
              ],
            ),
          ),
          Step(
            title: const Text('Goal & duration'),
            content: Column(
              children: [
                TextField(
                  controller: _goal,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Goal amount (USD, min 100)'),
                ),
                ListTile(
                  title: Text(_end == null ? 'Pick end date' : _end!.toLocal().toString().split(' ').first),
                  trailing: const Icon(Icons.calendar_month),
                  onTap: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _end ?? DateTime.now().add(const Duration(days: 30)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
                    );
                    if (d != null) setState(() => _end = d);
                  },
                ),
              ],
            ),
          ),
          Step(
            title: const Text('Media'),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(onPressed: _pick, icon: const Icon(Icons.photo), label: const Text('Pick up to 6 images (demo: not uploaded)')),
                Text('Selected: ${_images.length}'),
              ],
            ),
          ),
        ],
      ),
      persistentFooterButtons: [
        TextButton(onPressed: _submitting ? null : () => context.pop(), child: const Text('Cancel')),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: _submitting ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Submit'),
        ),
      ],
    );
  }
}
