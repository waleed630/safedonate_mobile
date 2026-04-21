import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/data/demo_data_store.dart';
import '../../../core/models/campaign_model.dart';
import '../../../core/models/user_model.dart';
import '../../auth/providers/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<CampaignModel> _mine = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadMine());
  }

  Future<void> _loadMine() async {
    final auth = context.read<AuthProvider>();
    if (auth.user?.role != UserRole.fundraiser) return;
    setState(() => _loading = true);
    try {
      _mine = DemoDataStore.instance.campaignsForFundraiser(auth.user!.id);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final u = auth.user;
    if (u == null) {
      return const Scaffold(body: Center(child: Text('Not signed in')));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: Text(u.username),
            subtitle: Text(u.email),
            trailing: Chip(label: Text(userRoleLabel(u.role))),
          ),
          if (u.createdAt != null) ListTile(title: const Text('Member since'), subtitle: Text(u.createdAt!.toLocal().toString().split(' ').first)),
          ListTile(
            title: const Text('Edit display name'),
            subtitle: const Text('Updates your name in this demo'),
            onTap: () async {
              final c = TextEditingController(text: u.username);
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Update name'),
                  content: TextField(controller: c, decoration: const InputDecoration(labelText: 'Name')),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                    FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
                  ],
                ),
              );
              if (ok == true && c.text.trim().isNotEmpty) {
                try {
                  await auth.updateDisplayName(c.text.trim());
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated')));
                    await _loadMine();
                  }
                } catch (e) {
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
                }
              }
            },
          ),
          if (u.role == UserRole.fundraiser) ...[
            const Divider(),
            const ListTile(title: Text('My campaigns')),
            if (_loading) const LinearProgressIndicator(),
            ..._mine.map(
              (c) => ListTile(
                title: Text(c.title),
                subtitle: Text(c.verified ? 'Verified' : 'Pending'),
                onTap: () => context.push('/campaigns/${c.id}'),
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.tonal(
            onPressed: () async {
              await auth.logout();
              if (mounted) context.go('/login');
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
