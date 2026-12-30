import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/localization/locale_cubit.dart';
import '../../../auth/presentation/manager/auth_cubit.dart';
import '../../../profile/domain/entities/profile_entity.dart';
import '../../../profile/presentation/manager/profile_cubit.dart';
import '../../../products/presentation/manager/products_cubit.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repos/chat_repo.dart';
import '../manager/chat_cubit.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../core/widgets/unread_signal.dart';

String _timeText(DateTime time) {
  final local = time.toLocal();
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  final now = DateTime.now();
  final sameDay =
      local.year == now.year && local.month == now.month && local.day == now.day;
  return sameDay ? '$hour:$minute' : '${local.day}/${local.month}';
}

class ChatUsersView extends StatefulWidget {
  const ChatUsersView({super.key});

  @override
  State<ChatUsersView> createState() => _ChatUsersViewState();
}

class _ChatUsersViewState extends State<ChatUsersView>
    with WidgetsBindingObserver {
  Map<String, MessageEntity> _lastMessages = {};
  Map<String, int> _unread = {};
  String _search = '';

  String get _myId {
    final authState = context.read<AuthCubit>().state;
    return authState is AuthSuccess ? authState.user.id : '';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // بس يرجع المستخدم للتطبيق من برا، منحدث القائمة لحالنا
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    await context.read<ProfileCubit>().getProfiles();
    final result = await getIt<ChatRepo>().getLastMessages(_myId);
    final unreadResult = await getIt<ChatRepo>().getUnreadCounts(_myId);
    if (!mounted) return;
    result.fold((_) {}, (last) => setState(() => _lastMessages = last));
    unreadResult.fold((_) {}, (counts) => setState(() => _unread = counts));
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final myId = authState is AuthSuccess ? authState.user.id : '';
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text(context.tr('المحادثات', 'Chats')),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: context.tr('تحديث', 'Refresh'),
            onPressed: _refresh,
          ),
        ],
      ),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          if (state is ProfilesLoading || state is ProfileInitial) {
            return const ChatListSkeleton();
          }
          if (state is ProfileFailure) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.errMessage, textAlign: TextAlign.center),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: _refresh,
                    child: Text(context.tr('جرب مرة تانية', 'Try again')),
                  ),
                ],
              ),
            );
          }
          if (state is ProfilesSuccess) {
            final profilesById = {for (final p in state.profiles) p.id: p};
            final productsState = context.read<ProductsCubit>().state;
            final productNames = productsState is ProductsSuccess
                ? {for (final p in productsState.products) p.id: p.name}
                : <int, String>{};
            // كل منتج إلو محادثة لحالو: المفتاح مستخدم + منتج
            final threads = _lastMessages.entries.where((entry) {
              if (_search.isEmpty) return true;
              final last = entry.value;
              final otherId =
                  last.senderId == myId ? last.receiverId : last.senderId;
              final user = profilesById[otherId];
              final haystack =
                  '${user?.displayName ?? ''} ${user?.email ?? ''} ${last.content} ${productNames[last.productId] ?? ''}';
              return haystack.contains(_search);
            }).toList()
              ..sort((a, b) =>
                  b.value.createdAt.compareTo(a.value.createdAt));
            if (threads.isEmpty) {
              return RefreshIndicator(
                onRefresh: _refresh,
                child: ListView(
                  children: [
                    SizedBox(
                      height: MediaQuery.sizeOf(context).height * 0.6,
                      child: Center(
                        child: Text(
                          context.tr(
                            'ما في محادثات لسا، افتح منتج وكبس تواصل معنا',
                            'No chats yet, open a product and tap contact us',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: TextField(
                    onChanged: (value) =>
                        setState(() => _search = value.trim()),
                    decoration: InputDecoration(
                      hintText: context.tr(
                        'دور بمحادثة أو منتج...',
                        'Search chats or products...',
                      ),
                      prefixIcon: const Icon(Icons.search, size: 21),
                    ),
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(0, 8, 0, 30),
                itemCount: threads.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, indent: 84),
                itemBuilder: (context, index) {
                  final last = threads[index].value;
                  final otherId =
                      last.senderId == myId ? last.receiverId : last.senderId;
                  final user = profilesById[otherId] ??
                      ProfileEntity(id: otherId, email: '', displayName: '');
                  final name =
                      user.displayName.isEmpty ? user.email : user.displayName;
                  final productName = last.productId == null
                      ? null
                      : productNames[last.productId];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    leading: CircleAvatar(
                      radius: 26,
                      backgroundColor: AppColors.primary,
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : '?',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    title: Text(
                      productName == null ? name : '$name • $productName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      last.senderId == myId
                          ? '${context.tr('أنت', 'You')}: ${last.content}'
                          : last.content,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _timeText(last.createdAt),
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.75),
                          ),
                        ),
                        if ((_unread[threads[index].key] ?? 0) > 0) ...[
                          const SizedBox(height: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFC62828),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${_unread[threads[index].key]}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    onTap: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BlocProvider(
                            create: (_) => getIt<ChatCubit>()
                              ..listenToMessages(
                                myId,
                                user.id,
                                productId: last.productId,
                              ),
                            child: ChatView(
                              otherUser: user,
                              myId: myId,
                              productId: last.productId,
                              productName: productName,
                            ),
                          ),
                        ),
                      );
                      if (mounted) _refresh();
                    },
                  );
                    },
                    ),
                  ),
                ),
              ],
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
  // محادثة مستقلة لكل منتج
  final int? productId;
  final String? productName;
  const ChatView({
    super.key,
    required this.otherUser,
    required this.myId,
    this.productId,
    this.productName,
  });

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _markRead();
  }

  Future<void> _markRead() async {
    await getIt<ChatRepo>().markThreadRead(
      widget.myId,
      widget.otherUser.id,
      productId: widget.productId,
    );
    refreshUnreadBadge();
  }

  final _scrollController = ScrollController();
  int _lastCount = 0;

  @override
  void dispose() {
    _markRead();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    context.read<ChatCubit>().sendMessage(
          senderId: widget.myId,
          receiverId: widget.otherUser.id,
          content: text,
          productId: widget.productId,
        );
    _controller.clear();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.otherUser.isAdmin
        ? context.tr('زهرة العرائس', 'Zahrat Al-Araus')
        : widget.otherUser.displayName.isEmpty
            ? widget.otherUser.email
            : widget.otherUser.displayName;
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.primary,
              child: Text(
                title.isNotEmpty ? title[0].toUpperCase() : '?',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF2E9E5B),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        widget.productName == null
                            ? context.tr(
                                'متاح الآن • يرد عادة خلال دقائق',
                                'Available now • usually replies in minutes',
                              )
                            : widget.productName!,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<ChatCubit, ChatState>(
              builder: (context, state) {
                if (state is ChatLoading || state is ChatInitial) {
                  return const ChatMessagesSkeleton();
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
                  if (state.messages.length != _lastCount) {
                    _lastCount = state.messages.length;
                    _scrollToBottom();
                  }
                  return ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    itemCount: state.messages.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Center(
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              context.tr('اليوم', 'Today'),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      }
                      final message = state.messages[index - 1];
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
                          padding: const EdgeInsets.fromLTRB(14, 9, 14, 7),
                          decoration: BoxDecoration(
                            color: mine
                                ? AppColors.primary
                                : (Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? const Color(0xFF3A2230)
                                      : const Color(0xFFF6DFE3)),
                            borderRadius: BorderRadiusDirectional.only(
                              topStart: const Radius.circular(20),
                              topEnd: const Radius.circular(20),
                              bottomStart: Radius.circular(mine ? 20 : 5),
                              bottomEnd: Radius.circular(mine ? 5 : 20),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                message.content,
                                style: TextStyle(
                                  color: mine
                                      ? Colors.white
                                      : Theme.of(context)
                                          .colorScheme
                                          .onSurface,
                                  fontSize: 15,
                                  height: 1.35,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _timeText(message.createdAt),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: mine
                                      ? Colors.white70
                                      : Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.7),
                                    ),
                                  ),
                                  if (mine) ...[
                                    const SizedBox(width: 4),
                                    Icon(
                                      message.isRead
                                          ? Icons.done_all
                                          : Icons.done,
                                      size: 15,
                                      color: message.isRead
                                          ? AppColors.gold
                                          : Colors.white70,
                                    ),
                                  ],
                                ],
                              ),
                            ],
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
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: context.tr(
                          'اكتب رسالة...',
                          'Type a message...',
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.photo_camera_outlined,
                                color: AppColors.primary,
                              ),
                              onPressed: () =>
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        context.tr(
                                          'إرسال الصور قريباً',
                                          'Photo messages coming soon',
                                        ),
                                      ),
                                    ),
                                  ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.mic_none,
                                color: AppColors.primary,
                              ),
                              onPressed: () =>
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        context.tr(
                                          'الرسائل الصوتية قريباً',
                                          'Voice messages coming soon',
                                        ),
                                      ),
                                    ),
                                  ),
                            ),
                          ],
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(
                            color: Theme.of(context)
                                .colorScheme
                                .outlineVariant,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: _send,
                      icon: const Icon(
                        Icons.send,
                        size: 21,
                        color: Colors.white,
                      ),
                    ),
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
