import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/user_model.dart';
import '../../admin/providers/admin_provider.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<AdminProvider>().loadUsers());
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AdminProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Users')),
      body: prov.loadingUsers
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              itemCount: prov.users.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final u = prov.users[i];
                return ListTile(
                  title: Text(u.username.isNotEmpty ? u.username : u.email),
                  subtitle: Text(u.email),
                  trailing: Chip(label: Text(userRoleLabel(u.role))),
                  onLongPress: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Delete user?'),
                        content: Text(u.email),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                        ],
                      ),
                    );
                    if (ok == true) {
                      try {
                        await prov.deleteUser(u.id);
                      } catch (e) {
                        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
                      }
                    }
                  },
                );
              },
            ),
    );
  }
}
