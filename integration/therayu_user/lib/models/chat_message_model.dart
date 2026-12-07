class ChatMessageModel {
  final int id;
  final String senderRole;
  final int senderId;
  final String content;
  final DateTime sentAt;

  const ChatMessageModel({
    required this.id,
    required this.senderRole,
    required this.senderId,
    required this.content,
    required this.sentAt,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      senderRole: json['senderRole'] as String? ?? '',
      senderId: (json['senderId'] as num?)?.toInt() ?? 0,
      content: json['content'] as String? ?? '',
      sentAt: json['sentAt'] != null
          ? DateTime.tryParse(json['sentAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
