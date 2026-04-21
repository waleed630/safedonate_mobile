import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../auth/providers/auth_provider.dart';
import '../providers/chat_provider.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().user?.id;
      if (uid != null) context.read<ChatProvider>().loadConversations(uid);
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ChatProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: prov.loadingInbox
          ? const Center(child: CircularProgressIndicator())
          : prov.conversations.isEmpty
              ? const Center(child: Text('No conversations yet'))
              : ListView.separated(
                  itemCount: prov.conversations.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final c = prov.conversations[i];
                    final t = c.lastTime;
                    return ListTile(
                      leading: CircleAvatar(child: Text(c.name.isNotEmpty ? c.name[0].toUpperCase() : '?')),
                      title: Text(c.name),
                      subtitle: Text(c.lastMessage, maxLines: 1, overflow: TextOverflow.ellipsis),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (t != null) Text(timeago.format(t), style: const TextStyle(fontSize: 11)),
                          if (c.unread > 0) Chip(label: Text('${c.unread}'), visualDensity: VisualDensity.compact),
                        ],
                      ),
                      onTap: () => context.push('/messages/${c.otherUserId}'),
                    );
                  },
                ),
    );
  }
}
