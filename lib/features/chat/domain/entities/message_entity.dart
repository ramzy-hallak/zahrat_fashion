class MessageEntity {
  final int id;
  final String senderId;
  final String receiverId;
  final String content;
  final DateTime createdAt;
  const MessageEntity({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.createdAt,
  });
}
