import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../core/localization/locale_cubit.dart';
import '../../../auth/presentation/manager/auth_cubit.dart';
import '../../../chat/presentation/manager/chat_cubit.dart';
import '../../../chat/presentation/manager/notifications_cubit.dart';
import '../../../chat/presentation/viewes/chat_view.dart';
import '../../../chat/presentation/viewes/notifications_view.dart';
import '../../../profile/domain/repos/profile_repo.dart';
import '../../domain/entities/product_entity.dart';
import '../manager/favorites_cubit.dart';
import '../manager/products_cubit.dart';

class ProductsView extends StatefulWidget {
  final bool isAdmin;
  const ProductsView({super.key, this.isAdmin = false});

  @override
  State<ProductsView> createState() => _ProductsViewState();
}

class _ProductsViewState extends State<ProductsView> {
  String _query = '';
  String _category = 'all';
  int _sort = 0; // 0 الأحدث، 1 السعر الأقل، 2 السعر الأعلى

  static const _categories = [
    ('evening', 'فساتين سهرة', 'Evening', 'assets/images/cat_evening.jpg'),
    ('bridal', 'فساتين زفاف', 'Bridal', 'assets/images/cat_bridal.jpg'),
    ('abaya', 'عبايات', 'Abayas', 'assets/images/cat_abaya.jpg'),
    ('accessories', 'إكسسوارات', 'Accessories', 'assets/images/cat_accessories.jpg'),
    ('shoes', 'أحذية', 'Shoes', 'assets/images/cat_shoes.jpg'),
    ('all', 'المزيد', 'More', 'assets/images/cat_all.jpg'),
  ];

  bool _matchesCategory(ProductEntity p) {
    final text = '${p.name} ${p.description}';
    return switch (_category) {
      'evening' => text.contains('سهرة'),
      'bridal' => text.contains('زفاف') || text.contains('عروس'),
      'abaya' => text.contains('عباية') || text.contains('عبايات'),
      'accessories' =>
        text.contains('إكسسوار') || text.contains('اكسسوار'),
      'shoes' => text.contains('حذاء') || text.contains('أحذية'),
      _ => true,
    };
  }

  void _openNotifications(BuildContext context) {
    final authState = context.read<AuthCubit>().state;
    final myId = authState is AuthSuccess ? authState.user.id : '';
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => getIt<NotificationsCubit>()..getNotifications(myId),
          child: const NotificationsView(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: widget.isAdmin
          ? Padding(
              // فوق الشريط السفلي العائم حتى ما يختفي وراه
              padding: const EdgeInsets.only(bottom: 6),
              child: FloatingActionButton.extended(
                onPressed: () => _openProductForm(context),
                icon: const Icon(Icons.add),
                label: Text(context.tr('منتج جديد', 'New product')),
              ),
            )
          : null,
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<ProductsCubit, ProductsState>(
          builder: (context, state) {
            final products = state is ProductsSuccess
                ? (state.products.where((p) {
                    final q = _query.isEmpty ||
                        p.name.contains(_query) ||
                        p.description.contains(_query);
                    return q && _matchesCategory(p);
                  }).toList()
                    ..sort((a, b) => switch (_sort) {
                          1 => a.price.compareTo(b.price),
                          2 => b.price.compareTo(a.price),
                          _ => b.id.compareTo(a.id),
                        }))
                : <ProductEntity>[];
            return RefreshIndicator(
              onRefresh: () => context.read<ProductsCubit>().getProducts(),
              child: CustomScrollView(
                cacheExtent: 600,
                slivers: [
                  SliverToBoxAdapter(child: _header(context)),
                  SliverToBoxAdapter(child: _search(context)),
                  SliverToBoxAdapter(child: _banner(context)),
                  SliverToBoxAdapter(child: _categoriesRow(context)),
                  SliverToBoxAdapter(child: _chipsRow(context)),
                  if (state is ProductsLoading || state is ProductsInitial)
                    const SliverToBoxAdapter(child: ProductGridSkeleton())
                  else if (state is ProductsFailure)
                    SliverFillRemaining(
                      child: _message(
                        context,
                        context.tr(
                          'ما قدرنا نجيب المنتجات',
                          'Could not load products',
                        ),
                        state.errMessage,
                        retry: true,
                      ),
                    )
                  else if (products.isEmpty)
                    SliverFillRemaining(
                      child: _message(
                        context,
                        context.tr('ما في منتجات', 'No products'),
                        context.tr(
                          'جرّب فئة أو بحث تاني',
                          'Try another category or search',
                        ),
                        retry: false,
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 120),
                      sliver: SliverGrid.builder(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 230,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: 0.98,
                        ),
                        itemCount: products.length,
                        itemBuilder: (context, index) => RepaintBoundary(
                          child: ProductCard(
                            product: products[index],
                            isAdmin: widget.isAdmin,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.gold, width: 2),
              color: Theme.of(context).colorScheme.surface,
            ),
            child: const Text(
              'Z',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 27,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('زهرة العرائس', 'Zahrat Al-Araus'),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  context.tr(
                    'لإطلالة تليق بيومك',
                    'For a look worthy of your day',
                  ),
                  style: const TextStyle(
                    color: Color(0xFF9A742F),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          _HeaderCircle(
            icon: Icons.notifications_none,
            badge: true,
            onTap: () => _openNotifications(context),
          ),
          const SizedBox(width: 10),
          _HeaderCircle(
            icon: Icons.favorite_border,
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  context.tr(
                    'المفضلة من الشريط تحت',
                    'Favorites is in the bottom bar',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _search(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: TextField(
        onChanged: (value) => setState(() => _query = value.trim()),
        decoration: InputDecoration(
          hintText: context.tr(
            'ابحثي عن فستان، عباية، إكسسوار...',
            'Search dresses, abayas, accessories...',
          ),
          prefixIcon: const Icon(Icons.search, size: 22),
          suffixIcon: const Icon(Icons.tune, color: AppColors.primary),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFEADFD2)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFEADFD2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: AppColors.gold, width: 1.6),
          ),
        ),
      ),
    );
  }

  Widget _banner(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: 168,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/login.jpg',
                fit: BoxFit.cover,
                cacheWidth: 900,
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xE6380E27), Color(0x66380E27)],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      context.tr('مجموعة العرائس', 'Bridal collection'),
                      style: const TextStyle(
                        color: AppColors.gold,
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.tr(
                        'تشكيلة جديدة وصلت المحل',
                        'A new collection just arrived',
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: AppColors.primaryDeep,
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                      ),
                      onPressed: () => setState(() => _category = 'bridal'),
                      child: Text(
                        context.tr('تسوّقي الآن', 'Shop now'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _categoriesRow(BuildContext context) {
    return SizedBox(
      height: 118,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
        itemCount: _categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final selected = _category == cat.$1;
          return GestureDetector(
            onTap: () => setState(() => _category = cat.$1),
            child: Column(
              children: [
                Container(
                  width: 62,
                  height: 62,
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected
                          ? AppColors.primary
                          : const Color(0xFFEADFD2),
                      width: selected ? 2.4 : 1.2,
                    ),
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      cat.$4,
                      fit: BoxFit.cover,
                      cacheWidth: 220,
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  context.tr(cat.$2, cat.$3),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? AppColors.primary : null,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _chipsRow(BuildContext context) {
    final sortLabel = switch (_sort) {
      1 => context.tr('السعر: الأقل', 'Price: low'),
      2 => context.tr('السعر: الأعلى', 'Price: high'),
      _ => context.tr('الأحدث', 'Newest'),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final cat in _categories.take(5)) ...[
                    ChoiceChip(
                      label: Text(context.tr(cat.$2, cat.$3)),
                      selected: _category == cat.$1,
                      onSelected: (_) =>
                          setState(() => _category = cat.$1),
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: _category == cat.$1
                            ? Colors.white
                            : AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                      backgroundColor:
                          Theme.of(context).colorScheme.surface,
                      side: const BorderSide(color: Color(0xFFEADFD2)),
                      showCheckmark: false,
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ),
          TextButton.icon(
            onPressed: () => setState(() => _sort = (_sort + 1) % 3),
            icon: const Icon(Icons.swap_vert, size: 18),
            label: Text(sortLabel),
          ),
        ],
      ),
    );
  }

  Widget _message(
    BuildContext context,
    String title,
    String subtitle, {
    required bool retry,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.storefront_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center),
            if (retry) ...[
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () => context.read<ProductsCubit>().getProducts(),
                child: Text(context.tr('جرب مرة تانية', 'Try again')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// دخول خفيف للبطاقات: ظهور تدريجي مع إزاحة بسيطة لتحت
class _FadeIn extends StatelessWidget {
  final int index;
  final Widget child;
  const _FadeIn({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    final delay = index > 8 ? 8 : index;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 380 + delay * 55),
      curve: Curves.easeOut,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

// زر القلب للمفضلة، بيظهر للمستخدم العادي بس
class FavoriteHeartButton extends StatelessWidget {
  final int productId;
  const FavoriteHeartButton({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final myId = authState is AuthSuccess ? authState.user.id : '';
    final isFavorite = context.watch<FavoritesCubit>().state.isFavorite(
      productId,
    );
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      child: IconButton(
        visualDensity: VisualDensity.compact,
        icon: AnimatedScale(
          scale: isFavorite ? 1.15 : 1,
          duration: const Duration(milliseconds: 180),
          child: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            size: 20,
            color: isFavorite
                ? const Color(0xFFB03060)
                : Colors.black54,
          ),
        ),
        onPressed: () =>
            context.read<FavoritesCubit>().toggleFavorite(myId, productId),
      ),
    );
  }
}

class _HeaderCircle extends StatelessWidget {
  final IconData icon;
  final bool badge;
  final VoidCallback onTap;
  const _HeaderCircle({required this.icon, this.badge = false, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: Theme.of(context).colorScheme.surface,
          shape: const CircleBorder(side: BorderSide(color: Color(0xFFEADFD2))),
          child: IconButton(icon: Icon(icon, color: AppColors.primary), onPressed: onTap),
        ),
        if (badge)
          PositionedDirectional(
            top: 2, end: 2,
            child: Container(width: 10, height: 10, decoration: const BoxDecoration(color: Color(0xFFC62828), shape: BoxShape.circle)),
          ),
      ],
    );
  }
}

class ProductCard extends StatelessWidget {
  final ProductEntity product;
  final bool isAdmin;
  final String heroTagPrefix;
  const ProductCard({
    super.key,
    required this.product,
    this.isAdmin = false,
    this.heroTagPrefix = 'products',
  });

  @override
  Widget build(BuildContext context) {
    void openDetails() => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProductDetailsView(
              product: product,
              isAdmin: isAdmin,
              heroTagPrefix: heroTagPrefix,
            ),
          ),
        );
    // بطاقة مقسومة متل المرجع: الفستان كامل على جنب والمعلومات على جنب
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF0E4D6)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 7,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: '$heroTagPrefix-${product.id}',
                    child: ProductImage(
                      imageUrl: product.imageUrl,
                      cacheWidth: 500,
                    ),
                  ),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(onTap: openDetails),
                  ),
                  if (!isAdmin)
                    PositionedDirectional(
                      top: 7,
                      start: 7,
                      child: FavoriteHeartButton(productId: product.id),
                    ),
                ],
              ),
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3.5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3E2C7),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        context.tr('جديد', 'New'),
                        style: const TextStyle(
                          color: Color(0xFF9A742F),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        height: 1.3,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '\$${product.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Material(
                          color: Theme.of(context).colorScheme.surface,
                          shape: const CircleBorder(
                            side: BorderSide(color: Color(0xFFEADFD2)),
                          ),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: openDetails,
                            child: const Padding(
                              padding: EdgeInsets.all(6.5),
                              child: Icon(
                                Icons.shopping_bag_outlined,
                                size: 17,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            context.tr('تواصل معنا', 'Contact'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductDetailsView extends StatefulWidget {
  final ProductEntity product;
  final bool isAdmin;
  final String heroTagPrefix;
  const ProductDetailsView({
    super.key,
    required this.product,
    this.isAdmin = false,
    this.heroTagPrefix = 'products',
  });

  @override
  State<ProductDetailsView> createState() => _ProductDetailsViewState();
}

class _ProductDetailsViewState extends State<ProductDetailsView> {
  ProductEntity get product => widget.product;
  bool get isAdmin => widget.isAdmin;
  String get heroTagPrefix => widget.heroTagPrefix;

  String _size = 'M';
  int _colorIndex = 0;
  bool _contacting = false;

  static const _sizes = ['S', 'M', 'L', 'XL', 'XXL'];
  static const _colors = [
    (Color(0xFF7A1030), 'عنابي', 'Burgundy'),
    (Color(0xFF171717), 'أسود', 'Black'),
    (Color(0xFFE7BFC0), 'وردي', 'Pink'),
    (Color(0xFF173B7A), 'كحلي', 'Navy'),
  ];

  Future<void> _contactAdmin(BuildContext context) async {
    if (_contacting) return;
    setState(() => _contacting = true);
    final authState = context.read<AuthCubit>().state;
    final myId = authState is AuthSuccess ? authState.user.id : '';
    final result = await getIt<ProfileRepo>().getAdmin();
    if (!context.mounted) return;
    setState(() => _contacting = false); 
    result.fold(
      (failure) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure.errMessage)),
      ),
      (admin) {
        if (admin == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('ما في أدمن مسجل لسا')),
          );
          return;
        }
        if (admin.id == myId) {
          // الأدمن ما بيحكي مع حالو، منفتحلو قائمة محادثات الزباين
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ChatUsersView()),
          );
          return;
        } 
        final color = _colors[_colorIndex];
        final inquiry = context.isArabic
            ? 'مرحباً، بدي استفسر عن ${product.name}، المقاس $_size، اللون ${color.$2}'
            : 'Hello, I would like to ask about ${product.name}, size $_size, color ${color.$3}';
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => BlocProvider(
              create: (_) => getIt<ChatCubit>()
                ..listenToMessages(myId, admin.id, productId: product.id)
                ..sendMessage(
                  senderId: myId,
                  receiverId: admin.id,
                  content: inquiry,
                  productId: product.id,
                ),
              child: ChatView(
                otherUser: admin,
                myId: myId,
                productId: product.id,
                productName: product.name,
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('حذف المنتج؟', 'Delete product?')),
        content: Text(
          context.tr(
            'رح ينحذف "${product.name}" نهائياً.',
            '"${product.name}" will be permanently deleted.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.tr('إلغاء', 'Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.tr('حذف', 'Delete')),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final error = await context.read<ProductsCubit>().deleteProduct(product.id);
    if (!context.mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr('انحذف المنتج', 'Product deleted'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = _colors[_colorIndex];
    return Scaffold(
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.only(bottom: 110),
            children: [
              // صورة المنتج الكبيرة
              SizedBox(
                height: 520,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: '$heroTagPrefix-${product.id}',
                      child: ProductImage(imageUrl: product.imageUrl, cacheWidth: 1000),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                        child: Row(
                          children: [
                            _CircleButton(
                              icon: Icons.arrow_back,
                              onTap: () => Navigator.of(context).pop(),
                            ),
                            const Spacer(),
                            if (!isAdmin)
                              FavoriteHeartButton(productId: product.id),
                            if (isAdmin) ...[
                              _CircleButton(
                                icon: Icons.edit_outlined,
                                onTap: () => _openProductForm(
                                  context,
                                  product: product,
                                ),
                              ),
                              const SizedBox(width: 10),
                              _CircleButton(
                                icon: Icons.delete_outline,
                                onTap: () => _confirmDelete(context),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // لوحة المعلومات طالعة فوق الصورة
              Transform.translate(
                offset: const Offset(0, -30),
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(30),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // صور مصغرة
                      SizedBox(
                        height: 78,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: 4,
                          separatorBuilder: (_, _) =>
                              const SizedBox(width: 12),
                          itemBuilder: (context, index) => Container(
                            width: 92,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: index == 0
                                    ? AppColors.primary
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: ProductImage(
                                imageUrl: product.imageUrl,
                                cacheWidth: 280,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.auto_awesome,
                                  size: 14,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  context.tr('جديد', 'New'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          if (!isAdmin)
                            FavoriteHeartButton(productId: product.id),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        product.name,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontSize: 28),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '\$${product.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 27,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Text(
                            context.tr('اللون: ', 'Color: '),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            context.tr(color.$2, color.$3),
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(color: AppColors.primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          for (var i = 0; i < _colors.length; i++) ...[
                            GestureDetector(
                              onTap: () => setState(() => _colorIndex = i),
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: _colors[i].$1,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: _colorIndex == i
                                        ? AppColors.primary
                                        : Colors.transparent,
                                    width: 2.5,
                                  ),
                                ),
                                child: _colorIndex == i
                                    ? const Icon(
                                        Icons.check,
                                        color: Colors.white,
                                        size: 20,
                                      )
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        context.tr('المقاس', 'Size'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          for (final size in _sizes) ...[
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _size = size),
                                child: Container(
                                  height: 48,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: _size == size
                                        ? AppColors.primary
                                        : Theme.of(
                                            context,
                                          ).colorScheme.surface,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: _size == size
                                          ? AppColors.primary
                                          : const Color(0xFFE3D5C6),
                                    ),
                                  ),
                                  child: Text(
                                    size,
                                    style: TextStyle(
                                      color: _size == size
                                          ? Colors.white
                                          : Theme.of(
                                              context,
                                            ).colorScheme.onSurface,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (size != _sizes.last)
                              const SizedBox(width: 10),
                          ],
                        ],
                      ),
                      const SizedBox(height: 28),
                      Text(
                        context.tr('وصف المنتج', 'Description'),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        product.description,
                        style: TextStyle(
                          fontSize: 15.5,
                          height: 1.7,
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withValues(alpha: 0.78),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // مميزات الخدمة
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 3.4,
                        children: [
                          _FeatureChip(
                            icon: Icons.local_shipping_outlined,
                            text: context.tr(
                              'توصيل سريع',
                              'Fast delivery',
                            ),
                          ),
                          _FeatureChip(
                            icon: Icons.verified_user_outlined,
                            text: context.tr('دفع آمن', 'Secure payment'),
                          ),
                          _FeatureChip(
                            icon: Icons.content_cut,
                            text: context.tr(
                              'إمكانية التعديل',
                              'Alterations available',
                            ),
                          ),
                          _FeatureChip(
                            icon: Icons.chat_bubble_outline,
                            text: context.tr(
                              'رد سريع بالمحادثة',
                              'Fast chat reply',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // زر التواصل الثابت تحت
          PositionedDirectional(
            start: 16,
            end: 16,
            bottom: 16,
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 58,
                      child: FilledButton.icon(
                        onPressed: _contacting
                            ? null
                            : () => _contactAdmin(context),
                        icon: _contacting
                            ? const SizedBox(
                                width: 21,
                                height: 21,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.6,
                                ),
                              )
                            : const Icon(Icons.chat_bubble_outline, size: 21),
                        label: Text(
                          context.tr('تواصل معنا', 'Contact us'),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (!isAdmin) ...[
                    const SizedBox(width: 12),
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE3D5C6)),
                      ),
                      child: Center(
                        child: FavoriteHeartButton(productId: product.id),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.94),
      shape: const CircleBorder(),
      child: IconButton(
        icon: Icon(icon, color: AppColors.primary),
        onPressed: onTap,
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _FeatureChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEBDFD1)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 19, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProductImage extends StatelessWidget {
  final String? imageUrl;
  final int cacheWidth;
  const ProductImage({super.key, required this.imageUrl, this.cacheWidth = 600});

  @override
  Widget build(BuildContext context) {
    final placeholderColor =
        Theme.of(context).colorScheme.surfaceContainerHighest;
    if (imageUrl == null || imageUrl!.isEmpty) {
      return Container(
        color: placeholderColor,
        child: const Center(
          child: Icon(Icons.image_outlined, size: 44, color: Colors.black38),
        ),
      );
    }
    return CachedNetworkImage(
      imageUrl: imageUrl!,
      fit: BoxFit.cover,
      width: double.infinity,
      // تصغير الصورة بالذاكرة على قد العرض، أهم سبب للبطء كان فك صور كاملة
      memCacheWidth: cacheWidth,
      maxWidthDiskCache: cacheWidth,
      fadeInDuration: Duration.zero,
      fadeOutDuration: Duration.zero,
      placeholder: (_, _) => const SkeletonBox(height: double.infinity, radius: 0),
      errorWidget: (_, _, _) => Container(
        color: placeholderColor,
        child: const Center(
          child: Icon(Icons.broken_image_outlined, size: 40),
        ),
      ),
    );
  }
}

// فتح نموذج إضافة منتج من الشريط السفلي
void openAddProductForm(BuildContext context) => _openProductForm(context);

// نموذج إضافة/تعديل منتج، بيظهر للأدمن بس، والصورة بتنختار من الجهاز
Future<void> _openProductForm(
  BuildContext context, {
  ProductEntity? product,
}) async {
  final cubit = context.read<ProductsCubit>();
  final nameController = TextEditingController(text: product?.name ?? '');
  final descriptionController =
      TextEditingController(text: product?.description ?? '');
  final priceController = TextEditingController(
    text: product == null ? '' : product.price.toStringAsFixed(0),
  );
  final formKey = GlobalKey<FormState>();
  File? pickedImage;
  var imageRemoved = false;
  var saving = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(sheetContext).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  product == null
                      ? context.tr('منتج جديد', 'New product')
                      : context.tr('تعديل المنتج', 'Edit product'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                // معاينة الصورة وزر اختيارها من معرض الجهاز
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    height: 190,
                    child: pickedImage != null
                        ? Image.file(pickedImage!, fit: BoxFit.cover)
                        : (!imageRemoved &&
                                product?.imageUrl != null &&
                                product!.imageUrl!.isNotEmpty)
                            ? Image.network(
                                product.imageUrl!,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                color: Theme.of(sheetContext)
                                    .colorScheme
                                    .surfaceContainerHighest,
                                child: Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.image_outlined,
                                        size: 40,
                                        color: Colors.black38,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        context.tr(
                                          'ما في صورة لسا',
                                          'No image yet',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: saving
                            ? null
                            : () async {
                                final picked = await ImagePicker().pickImage(
                                  source: ImageSource.gallery,
                                  imageQuality: 78,
                                  maxWidth: 1200,
                                );
                                if (picked == null) return;
                                setSheetState(() {
                                  pickedImage = File(picked.path);
                                  imageRemoved = false;
                                });
                              },
                        icon: const Icon(Icons.photo_library_outlined),
                        label: Text(
                          context.tr(
                            'اختر صورة من الجهاز',
                            'Pick image from device',
                          ),
                        ),
                      ),
                    ),
                    if (pickedImage != null ||
                        (!imageRemoved &&
                            product?.imageUrl != null &&
                            product!.imageUrl!.isNotEmpty)) ...[
                      const SizedBox(width: 10),
                      IconButton(
                        tooltip: context.tr('إزالة الصورة', 'Remove image'),
                        onPressed: saving
                            ? null
                            : () => setSheetState(() {
                                  pickedImage = null;
                                  imageRemoved = true;
                                }),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: context.tr('اسم المنتج', 'Product name'),
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? context.tr('الاسم مطلوب', 'Name is required')
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: descriptionController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: context.tr('الوصف', 'Description'),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: priceController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: context.tr('السعر بالدولار', 'Price in USD'),
                  ),
                  validator: (value) {
                    final price = double.tryParse(value ?? '');
                    if (price == null || price < 0) {
                      return context.tr('حط سعر صحيح', 'Enter a valid price');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: saving
                        ? null
                        : () async {
                            if (!formKey.currentState!.validate()) return;
                            setSheetState(() => saving = true);
                            String? imageUrl =
                                imageRemoved ? null : product?.imageUrl;
                            if (pickedImage != null) {
                              final uploaded =
                                  await cubit.uploadProductImage(pickedImage!);
                              if (uploaded == null) {
                                if (!sheetContext.mounted) return;
                                setSheetState(() => saving = false);
                                ScaffoldMessenger.of(sheetContext).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      context.tr(
                                        'ما قدرنا نرفع الصورة، جرب مرة تانية',
                                        'Could not upload the image, try again',
                                      ),
                                    ),
                                  ),
                                );
                                return;
                              }
                              imageUrl = uploaded;
                            }
                            final saved = ProductEntity(
                              id: product?.id ?? 0,
                              name: nameController.text.trim(),
                              description: descriptionController.text.trim(),
                              price: double.parse(priceController.text.trim()),
                              imageUrl: imageUrl,
                            );
                            final error = product == null
                                ? await cubit.addProduct(saved)
                                : await cubit.updateProduct(saved);
                            if (!sheetContext.mounted) return;
                            Navigator.of(sheetContext).pop();
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  error ??
                                      context.tr(
                                        'انحفظ المنتج',
                                        'Product saved',
                                      ),
                                ),
                              ),
                            );
                          },
                    child: saving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : Text(context.tr('حفظ', 'Save')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
