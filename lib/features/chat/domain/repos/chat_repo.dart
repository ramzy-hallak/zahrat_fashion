import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/message_entity.dart';
import '../entities/notification_entity.dart';

abstract class ChatRepo {
  Stream<List<MessageEntity>> streamMessages(
    String myId,
    String otherId, {
    int? productId,
  });
  Future<Either<Failure, Unit>> sendMessage({
    required String senderId,
    required String receiverId,
    required String content,
    int? productId,
  });

  // الرسائل اللي وصلت للمستخدم، لصفحة الإشعارات
  Future<Either<Failure, List<NotificationEntity>>> getNotifications(
    String myId,
  );

  // آخر رسالة مع كل مستخدم، لعرضها بقائمة المحادثات وترتيبها
  Future<Either<Failure, Map<String, MessageEntity>>> getLastMessages(
    String myId,
  );

  // عدد غير المقروء لكل محادثة، المفتاح مستخدم|منتج
  Future<Either<Failure, Map<String, int>>> getUnreadCounts(String myId);

  // تعليم رسائل محادثة كمقروءة وقت فتحها
  Future<void> markThreadRead(String myId, String otherId, {int? productId});
}
