// إشعار واحد بصفحة الإشعارات: رسالة وصلت للمستخدم الحالي
class NotificationEntity {
  final int id;
  final String senderId;
  final String senderName;
  final String senderRole;
  final String content;
  final DateTime createdAt;
  const NotificationEntity({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    required this.content,
    required this.createdAt,
  });
}
