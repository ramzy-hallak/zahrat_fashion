import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/repos/chat_repo.dart';
part 'notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  final ChatRepo chatRepo;
  NotificationsCubit(this.chatRepo) : super(NotificationsInitial());

  Future<void> getNotifications(String myId) async {
    emit(NotificationsLoading());
    final result = await chatRepo.getNotifications(myId);
    result.fold(
      (failure) => emit(NotificationsFailure(failure.errMessage)),
      (notifications) => emit(NotificationsSuccess(notifications)),
    );
  }
}
