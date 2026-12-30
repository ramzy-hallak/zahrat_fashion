import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/repos/chat_repo.dart';

class ChatRepoImpl implements ChatRepo {
  final SupabaseClient supabase;
  ChatRepoImpl(this.supabase);

  @override
  Stream<List<MessageEntity>> streamMessages(
    String myId,
    String otherId, {
    int? productId,
  }) {
    return supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .order('created_at')
        .map(
          (rows) => rows
              .where(
                (row) =>
                    ((row['sender_id'] == myId &&
                            row['receiver_id'] == otherId) ||
                        (row['sender_id'] == otherId &&
                            row['receiver_id'] == myId)) &&
                    // محادثة كل منتج لحالا
                    (row['product_id'] as num?)?.toInt() == productId,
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
                  productId: (row['product_id'] as num?)?.toInt(),
                  isRead: row['is_read'] as bool? ?? false,
                ),
              )
              .toList()
            // الأقدم فوق دائماً والأحدث تحت، متل واتساب
            ..sort((a, b) {
              final byTime = a.createdAt.compareTo(b.createdAt);
              return byTime != 0 ? byTime : a.id.compareTo(b.id);
            }),
        );
  }

  @override
  Future<Either<Failure, Unit>> sendMessage({
    required String senderId,
    required String receiverId,
    required String content,
    int? productId,
  }) async {
    try {
      await supabase.from('messages').insert({
        'sender_id': senderId,
        'receiver_id': receiverId,
        'content': content,
        'product_id': productId,
      });
      return const Right(unit);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<NotificationEntity>>> getNotifications(
    String myId,
  ) async {
    try {
      final rows = await supabase
          .from('messages')
          .select()
          .eq('receiver_id', myId)
          .order('created_at', ascending: false)
          .limit(50);
      final profiles = await supabase
          .from('profiles')
          .select('id, display_name, role');
      final senders = {
        for (final profile in profiles) profile['id'] as String: profile,
      };
      final notifications = rows.map((row) {
        final sender = senders[row['sender_id'] as String];
        return NotificationEntity(
          id: row['id'] as int,
          senderId: row['sender_id'] as String,
          senderName: sender?['display_name'] as String? ?? '',
          senderRole: sender?['role'] as String? ?? 'user',
          content: row['content'] as String? ?? '',
          createdAt:
              DateTime.tryParse(row['created_at']?.toString() ?? '') ??
              DateTime.now(),
        );
      }).toList();
      return Right(notifications);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, MessageEntity>>> getLastMessages(
    String myId,
  ) async {
    try {
      final rows = await supabase
          .from('messages')
          .select()
          .or('sender_id.eq.$myId,receiver_id.eq.$myId')
          .order('created_at', ascending: false)
          .limit(200);
      final lastByUser = <String, MessageEntity>{};
      for (final row in rows) {
        final senderId = row['sender_id'] as String;
        final receiverId = row['receiver_id'] as String;
        final otherId = senderId == myId ? receiverId : senderId;
        final productId = (row['product_id'] as num?)?.toInt();
        lastByUser.putIfAbsent(
          '$otherId|${productId ?? 0}',
          () => MessageEntity(
            id: row['id'] as int,
            senderId: senderId,
            receiverId: receiverId,
            content: row['content'] as String? ?? '',
            createdAt:
                DateTime.tryParse(row['created_at']?.toString() ?? '') ??
                DateTime.now(),
            productId: productId,
          ),
        );
      }
      return Right(lastByUser);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, int>>> getUnreadCounts(
    String myId,
  ) async {
    try {
      final rows = await supabase
          .from('messages')
          .select('sender_id, product_id')
          .eq('receiver_id', myId)
          .eq('is_read', false);
      final counts = <String, int>{};
      for (final row in rows) {
        final key =
            '${row['sender_id']}|${(row['product_id'] as num?)?.toInt() ?? 0}';
        counts[key] = (counts[key] ?? 0) + 1;
      }
      return Right(counts);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<void> markThreadRead(
    String myId,
    String otherId, {
    int? productId,
  }) async {
    try {
      var query = supabase
          .from('messages')
          .update({'is_read': true})
          .eq('receiver_id', myId)
          .eq('sender_id', otherId)
          .eq('is_read', false);
      query = productId == null
          ? query.isFilter('product_id', null)
          : query.eq('product_id', productId);
      await query;
    } catch (_) {
      // تعليم القراءة مو حرج، منكمل عادي
    }
  }
}
