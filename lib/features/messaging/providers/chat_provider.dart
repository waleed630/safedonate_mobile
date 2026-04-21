import 'package:flutter/material.dart';

import '../../../core/data/demo_data_store.dart';
import '../../../core/models/message_model.dart';
import '../conversation_preview.dart';

class ChatProvider extends ChangeNotifier {
  List<ConversationPreview> conversations = [];
  List<MessageModel> messages = [];
  Set<String> onlineUserIds = {};
  bool loadingInbox = false;

  Future<void> loadConversations(String myUserId) async {
    loadingInbox = true;
    notifyListeners();
    conversations = DemoDataStore.instance.conversationPreviewsFor(myUserId);
    loadingInbox = false;
    notifyListeners();
  }

  Future<void> loadMessages(String myUserId, String otherUserId) async {
    messages = DemoDataStore.instance.messagesFor(myUserId, otherUserId);
    notifyListeners();
  }

  void sendLocalMessage({
    required String fromUserId,
    required String toUserId,
    required String text,
  }) {
    DemoDataStore.instance.appendMessage(fromUserId, toUserId, text);
    messages = DemoDataStore.instance.messagesFor(fromUserId, toUserId);
    notifyListeners();
  }

  void prependFromSocket(MessageModel m) {
    messages = [...messages, m];
    notifyListeners();
  }

  void setOnlineUsers(List ids) {
    onlineUserIds = ids.map((e) => e.toString()).toSet();
    notifyListeners();
  }

  bool isOnline(String userId) => onlineUserIds.contains(userId);
}
