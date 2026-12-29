import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/message_entity.dart';

abstract class ChatRepo {
  Stream<List<MessageEntity>> streamMessages(String myId, String otherId);
  Future<Either<Failure, Unit>> sendMessage({
    required String senderId,
    required String receiverId,
    required String content,
  });
}
