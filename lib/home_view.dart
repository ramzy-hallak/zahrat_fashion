import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/service_locator.dart';
import 'core/localization/locale_cubit.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/unread_signal.dart';
import 'features/auth/presentation/manager/auth_cubit.dart';
import 'features/chat/domain/repos/chat_repo.dart';
import 'features/chat/presentation/viewes/chat_view.dart';
import 'features/products/presentation/manager/favorites_cubit.dart';
import 'features/products/presentation/viewes/favorites_view.dart';
import 'features/products/presentation/viewes/products_view.dart';
import 'features/profile/domain/repos/profile_repo.dart';
import 'features/profile/presentation/viewes/profile_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _index = 0;
  bool _isAdmin = false;
  int _unread = 0;

  @override
  void initState() {
    super.initState();
    _checkAdmin();
    _loadUnread();
    unreadSignal.addListener(_loadUnread);
    final authState = context.read<AuthCubit>().state;
    final myId = authState is AuthSuccess ? authState.user.id : '';
    context.read<FavoritesCubit>().loadFavorites(myId);
  }

  Future<void> _checkAdmin() async {
    // تسجيل الدخول ممكن ما يكون جاهز أول ما تفتح الصفحة، منستناه
    var myId = '';
    for (var attempt = 0; attempt < 25 && myId.isEmpty; attempt++) {
      final authState = context.read<AuthCubit>().state;
      if (authState is AuthSuccess) {
        myId = authState.user.id;
        if (authState.user.email == 'ramzyhalak635@gmail.com' && mounted) {
          setState(() => _isAdmin = true);
        }
      }
      if (myId.isEmpty) {
        await Future.delayed(const Duration(milliseconds: 300));
        if (!mounted) return;
      }
    }
    final result = await getIt<ProfileRepo>().getAdmin(); 
    if (!mounted) return;
    result.fold((_) {}, (admin) {
      setState(() => _isAdmin = admin != null && admin.id == myId);
    });
  }

  @override
  void dispose() {
    unreadSignal.removeListener(_loadUnread);
    super.dispose();
  }

  Future<void> _loadUnread() async {
    for (var attempt = 0; attempt < 25; attempt++) {
      final authState = context.read<AuthCubit>().state;
      if (authState is AuthSuccess) {
        final result =
            await getIt<ChatRepo>().getUnreadCounts(authState.user.id);
        if (!mounted) return;
        result.fold((_) {}, (counts) {
          setState(
            () => _unread = counts.values.fold(0, (sum, n) => sum + n),
          );
        });
        return;
      }
      await Future.delayed(const Duration(milliseconds: 300));
      if (!mounted) return;
    }
  }

  @override
  Widget build(BuildContext context) {
    // الأدمن والزبون نفس الصفحات، الفرق: الأدمن عندو إضافة منتج
    // والزبون عندو المفضلة، والمحادثات موجودة للتنين
    final pages = <Widget>[
      ProductsView(isAdmin: _isAdmin),
      ProductsView(isAdmin: _isAdmin),
      if (_isAdmin) const SizedBox.shrink() else const FavoritesView(),
      const ChatUsersView(),
      const ProfileView(),
    ];
    final safeIndex = _index >= pages.length ? 0 : _index;

    return Scaffold(
      body: IndexedStack(index: safeIndex, children: pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: const Border(
            top: BorderSide(color: Color(0xFFF0E4D6)),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 12,
              offset: Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 66,
            child: Row(
              children: [
                _tab(context, 0, Icons.home_outlined,
                    context.tr('الرئيسية', 'Home')),
                _tab(context, 1, Icons.checkroom_outlined,
                    context.tr('المنتجات', 'Products')),
                if (_isAdmin)
                  _tab(context, 2, Icons.add_circle_outline,
                      context.tr('إضافة منتج', 'Add product'),
                      isAction: true)
                else
                  _tab(context, 2, Icons.favorite_border,
                      context.tr('المفضلة', 'Favorites')),
                _tab(context, 3, Icons.chat_bubble_outline,
                    context.tr('المحادثات', 'Chats'),
                    badge: _unread),
                _tab(context, 4, Icons.person_outline,
                    context.tr('حسابي', 'Profile')),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(
    BuildContext context,
    int index,
    IconData icon,
    String label, {
    bool isAction = false,
    int badge = 0,
  }) {
    final selected = !isAction && _index == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          if (isAction) {
            openAddProductForm(context);
          } else {
            setState(() => _index = index);
            _loadUnread();
          }
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 46,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? (Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFF4A2438)
                        : const Color(0xFFF6DFE3))
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    icon,
                    size: 23,
                color: selected || isAction
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.75),
                  ),
                  if (badge > 0)
                    PositionedDirectional(
                      top: -7,
                      end: -12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFC62828),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          badge > 99 ? '99+' : '$badge',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected || isAction
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.78),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
