import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/localization/locale_cubit.dart';
import '../../../auth/presentation/manager/auth_cubit.dart';
import '../../../chat/presentation/manager/chat_cubit.dart';
import '../../../chat/presentation/viewes/chat_view.dart';
import '../../../profile/domain/repos/profile_repo.dart';
import '../../domain/entities/product_entity.dart';
import '../manager/products_cubit.dart';

class ProductsView extends StatefulWidget {
  const ProductsView({super.key});

  @override
  State<ProductsView> createState() => _ProductsViewState();
}

class _ProductsViewState extends State<ProductsView> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text(context.tr('زهرة العرائس', 'Zahrat Al-Araus')),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                onChanged: (value) => setState(() => _query = value.trim()),
                decoration: InputDecoration(
                  hintText: context.tr(
                    'دور على فستان أو بدلة...',
                    'Search for a dress or suit...',
                  ),
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<ProductsCubit, ProductsState>(
                builder: (context, state) {
                  if (state is ProductsLoading || state is ProductsInitial) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is ProductsFailure) {
                    return _message(
                      context,
                      context.tr(
                        'ما قدرنا نجيب المنتجات',
                        'Could not load products',
                      ),
                      state.errMessage,
                      retry: true,
                    );
                  }
                  if (state is ProductsSuccess) {
                    final products = state.products.where((p) {
                      if (_query.isEmpty) return true;
                      return p.name.contains(_query) ||
                          p.description.contains(_query);
                    }).toList();
                    if (products.isEmpty) {
                      return _message(
                        context,
                        context.tr('ما في منتجات', 'No products'),
                        _query.isEmpty
                            ? context.tr(
                                'لسا ما انضاف منتجات',
                                'No products added yet',
                              )
                            : context.tr(
                                'ما لقينا شي عن "$_query"',
                                'Nothing found for "$_query"',
                              ),
                        retry: _query.isEmpty,
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: () =>
                          context.read<ProductsCubit>().getProducts(),
                      child: GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 220,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: 0.72,
                        ),
                        itemCount: products.length,
                        itemBuilder: (context, index) =>
                            _ProductCard(product: products[index]),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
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
            const Icon(Icons.diamond_outlined, size: 54, color: Color(0xFF6D214F)),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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

class _ProductCard extends StatelessWidget {
  final ProductEntity product;
  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => _ProductDetailsView(product: product),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _ProductImage(imageUrl: product.imageUrl)),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '\$${product.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Color(0xFF6D214F),
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductDetailsView extends StatelessWidget {
  final ProductEntity product;
  const _ProductDetailsView({required this.product});

  Future<void> _contactAdmin(BuildContext context) async {
    final authState = context.read<AuthCubit>().state;
    final myId = authState is AuthSuccess ? authState.user.id : '';
    final result = await getIt<ProfileRepo>().getAdmin();
    if (!context.mounted) return;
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
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('إنت الأدمن، رد على الزباين من زر المحادثات تحت'),
            ),
          );
          return;
        }
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => BlocProvider(
              create: (_) =>
                  getIt<ChatCubit>()..listenToMessages(myId, admin.id),
              child: ChatView(otherUser: admin, myId: myId),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: Text(product.name)),
        body: ListView(
          children: [
            SizedBox(
              height: 340,
              child: _ProductImage(imageUrl: product.imageUrl),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    product.description,
                    style: const TextStyle(fontSize: 16, height: 1.6),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    '\$${product.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Color(0xFF6D214F),
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: () => _contactAdmin(context),
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: Text(
                        context.tr('تواصل معنا', 'Contact us'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  final String? imageUrl;
  const _ProductImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return Container(
        color: const Color(0xFFF3E4EC),
        child: const Center(
          child: Icon(
            Icons.diamond_outlined,
            size: 56,
            color: Color(0xFF6D214F),
          ),
        ),
      );
    }
    return Image.network(
      imageUrl!,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(
        color: const Color(0xFFF3E4EC),
        child: const Center(
          child: Icon(Icons.broken_image_outlined, size: 48),
        ),
      ),
    );
  }
}
