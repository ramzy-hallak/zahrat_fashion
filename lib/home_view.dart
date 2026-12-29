import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/service_locator.dart';
import 'core/localization/locale_cubit.dart';
import 'features/auth/presentation/manager/auth_cubit.dart';
import 'features/chat/presentation/viewes/chat_view.dart';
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

  @override
  void initState() {
    super.initState();
    _checkAdmin();
  }

  Future<void> _checkAdmin() async {
    final authState = context.read<AuthCubit>().state;
    final myId = authState is AuthSuccess ? authState.user.id : '';
    final result = await getIt<ProfileRepo>().getAdmin();
    if (!mounted) return;
    result.fold((_) {}, (admin) {
      setState(() => _isAdmin = admin != null && admin.id == myId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const ProductsView(),
      if (_isAdmin) const ChatUsersView(),
      const ProfileView(),
    ];
    final safeIndex = _index >= pages.length ? 0 : _index;

    return Scaffold(
        body: IndexedStack(index: safeIndex, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: safeIndex,
          onDestinationSelected: (value) => setState(() => _index = value),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.diamond_outlined),
              label: context.tr('المنتجات', 'Products'),
            ),
            if (_isAdmin)
              NavigationDestination(
                icon: const Icon(Icons.chat_bubble_outline),
                label: context.tr('المحادثات', 'Chats'),
              ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              label: context.tr('حسابي', 'Profile'),
            ),
          ],
        ),
    );
  }
}
