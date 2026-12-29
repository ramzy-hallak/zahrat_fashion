import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/localization/locale_cubit.dart';
import '../../../auth/presentation/manager/auth_cubit.dart';
import '../../../profile/domain/entities/profile_entity.dart';
import '../../../profile/presentation/manager/profile_cubit.dart';
import '../manager/chat_cubit.dart';

class ChatUsersView extends StatefulWidget {
  const ChatUsersView({super.key});

  @override
  State<ChatUsersView> createState() => _ChatUsersViewState();
}

class _ChatUsersViewState extends State<ChatUsersView> {
  @override
  void initState() {
    super.initState();
    context.read<ProfileCubit>().getProfiles();
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final myId = authState is AuthSuccess ? authState.user.id : '';
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('الرد على الدردشات', 'Reply to chats')),
      ),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          if (state is ProfilesLoading || state is ProfileInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is ProfileFailure) {
            return Center(child: Text(state.errMessage));
          }
          if (state is ProfilesSuccess) {
            final users = state.profiles.where((p) => p.id != myId).toList();
            if (users.isEmpty) {
              return Center(
                child: Text(
                  context.tr(
                    'ما في مستخدمين تانيين لسا',
                    'No other users yet',
                  ),
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: users.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final user = users[index];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFF6D214F),
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    title: Text(
                      user.displayName.isEmpty ? user.email : user.displayName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(user.email),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => BlocProvider(
                          create: (_) => getIt<ChatCubit>()
                            ..listenToMessages(myId, user.id),
                          child: ChatView(otherUser: user, myId: myId),
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class ChatView extends StatefulWidget {
  final ProfileEntity otherUser;
  final String myId;
  const ChatView({super.key, required this.otherUser, required this.myId});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    context.read<ChatCubit>().sendMessage(
          senderId: widget.myId,
          receiverId: widget.otherUser.id,
          content: text,
        );
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.otherUser.isAdmin
              ? context.tr('زهرة العرائس', 'Zahrat Al-Araus')
              : widget.otherUser.displayName.isEmpty
                  ? widget.otherUser.email
                  : widget.otherUser.displayName,
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<ChatCubit, ChatState>(
              builder: (context, state) {
                if (state is ChatLoading || state is ChatInitial) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is ChatFailure) {
                  return Center(child: Text(state.errMessage));
                }
                if (state is ChatSuccess) {
                  if (state.messages.isEmpty) {
                    return Center(
                      child: Text(
                        context.tr('بلش المحادثة', 'Start the conversation'),
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.messages.length,
                    itemBuilder: (context, index) {
                      final message = state.messages[index];
                      final mine = message.senderId == widget.myId;
                      return Align(
                        alignment: mine
                            ? AlignmentDirectional.centerEnd
                            : AlignmentDirectional.centerStart,
                        child: Container(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.sizeOf(context).width * 0.75,
                          ),
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: mine
                                ? const Color(0xFF6D214F)
                                : const Color(0xFFF3E4EC),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            message.content,
                            style: TextStyle(
                              color: mine ? Colors.white : Colors.black87,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: context.tr(
                          'اكتب رسالة...',
                          'Type a message...',
                        ),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _send,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
