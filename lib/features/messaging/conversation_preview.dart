class ConversationPreview {
  final String otherUserId;
  final String name;
  final String lastMessage;
  final DateTime? lastTime;
  final int unread;

  const ConversationPreview({
    required this.otherUserId,
    required this.name,
    required this.lastMessage,
    this.lastTime,
    this.unread = 0,
  });
}
