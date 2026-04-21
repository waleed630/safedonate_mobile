class MessageModel {
  final String id;
  final String senderId;
  final String receiverId;
  final String content;
  final DateTime timestamp;
  final bool isRead;

  const MessageModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.timestamp,
    this.isRead = false,
  });

  factory MessageModel.fromJson(Map<String, dynamic> j) {
    final from = j['from'];
    final to = j['to'];
    String sid = '';
    String rid = '';
    if (from is Map) sid = (from['_id'] ?? '').toString();
    if (to is Map) rid = (to['_id'] ?? '').toString();
    return MessageModel(
      id: (j['_id'] ?? j['id'] ?? '').toString(),
      senderId: sid,
      receiverId: rid,
      content: (j['message'] ?? j['content'] ?? '').toString(),
      timestamp: DateTime.tryParse((j['createdAt'] ?? j['timestamp'] ?? DateTime.now().toIso8601String()).toString()) ?? DateTime.now(),
      isRead: j['isRead'] == true,
    );
  }
}
