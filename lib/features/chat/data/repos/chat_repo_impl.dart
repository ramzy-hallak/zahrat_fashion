import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repos/chat_repo.dart';

class ChatRepoImpl implements ChatRepo {
  final SupabaseClient supabase;
  ChatRepoImpl(this.supabase);

  @override
  Stream<List<MessageEntity>> streamMessages(String myId, String otherId) {
    return supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .order('created_at')
        .map(
          (rows) => rows
              .where(
                (row) =>
                    (row['sender_id'] == myId &&
                        row['receiver_id'] == otherId) ||
                    (row['sender_id'] == otherId &&
                        row['receiver_id'] == myId),
              )
              .map(
                (row) => MessageEntity(
                  id: row['id'] as int,
                  senderId: row['sender_id'] as String,
                  receiverId: row['receiver_id'] as String,
                  content: row['content'] as String? ?? '',
                  createdAt:
                      DateTime.tryParse(row['created_at']?.toString() ?? '') ??
                      DateTime.now(),
                ),
              )
              .toList(),
        );
  }

  @override
  Future<Either<Failure, Unit>> sendMessage({
    required String senderId,
    required String receiverId,
    required String content,
  }) async {
    try {
      await supabase.from('messages').insert({
        'sender_id': senderId,
        'receiver_id': receiverId,
        'content': content,
      });
      return const Right(unit);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
