class MessageEntity {
  final int id;
  final String senderId;
  final String receiverId;
  final String content;
  final DateTime createdAt;
  // المنتج اللي انفتحت المحادثة مشانو، كل منتج إلو محادثة لحالو
  final int? productId;
  final bool isRead;
  const MessageEntity({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.createdAt,
    this.productId,
    this.isRead = false,
  });
}
