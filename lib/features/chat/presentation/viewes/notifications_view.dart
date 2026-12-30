import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/localization/locale_cubit.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../auth/presentation/manager/auth_cubit.dart';
import '../../../profile/domain/entities/profile_entity.dart';
import '../manager/chat_cubit.dart';
import '../manager/notifications_cubit.dart';
import 'chat_view.dart';

// صفحة الإشعارات: الرسائل اللي وصلت للمستخدم، وكبسة عليها بتفتح المحادثة
class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});

  String _timeText(DateTime time) {
    final local = time.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${local.day}/${local.month}  $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final myId = authState is AuthSuccess ? authState.user.id : '';
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('الإشعارات', 'Notifications')),
      ),
      body: BlocBuilder<NotificationsCubit, NotificationsState>(
        builder: (context, state) {
          if (state is NotificationsLoading ||
              state is NotificationsInitial) {
            return const ChatListSkeleton();
          }
          if (state is NotificationsFailure) {
            return Center(child: Text(state.errMessage));
          }
          if (state is NotificationsSuccess) {
            if (state.notifications.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.notifications_none,
                      size: 54,
                      color: Color(0xFF6D214F),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      context.tr('ما في إشعارات لسا', 'No notifications yet'),
                      style: const TextStyle(fontSize: 18),
                    ),
                  ],
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: () =>
                  context.read<NotificationsCubit>().getNotifications(myId),
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: state.notifications.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final notification = state.notifications[index];
                  final senderIsAdmin = notification.senderRole == 'admin';
                  return Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFF6D214F),
                        child: Icon(
                          Icons.notifications,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        senderIsAdmin
                            ? context.tr('زهرة العرائس', 'Zahrat Al-Araus')
                            : notification.senderName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        notification.content,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Text(
                        _timeText(notification.createdAt),
                        style: const TextStyle(fontSize: 12),
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BlocProvider(
                            create: (_) => getIt<ChatCubit>()
                              ..listenToMessages(myId, notification.senderId),
                            child: ChatView(
                              otherUser: ProfileEntity(
                                id: notification.senderId,
                                email: '',
                                displayName: notification.senderName,
                                role: notification.senderRole,
                              ),
                              myId: myId,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
