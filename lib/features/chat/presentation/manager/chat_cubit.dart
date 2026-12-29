import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repos/chat_repo.dart';
part 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final ChatRepo chatRepo;
  ChatCubit(this.chatRepo) : super(ChatInitial());

  StreamSubscription<List<MessageEntity>>? _subscription;

  void listenToMessages(String myId, String otherId) {
    emit(ChatLoading());
    _subscription?.cancel();
    _subscription = chatRepo.streamMessages(myId, otherId).listen(
      (messages) => emit(ChatSuccess(messages)),
      onError: (e) => emit(ChatFailure(e.toString())),
    );
  }

  Future<void> sendMessage({
    required String senderId,
    required String receiverId,
    required String content,
  }) async {
    final result = await chatRepo.sendMessage(
      senderId: senderId,
      receiverId: receiverId,
      content: content,
    );
    result.fold((failure) => emit(ChatFailure(failure.errMessage)), (_) {});
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
