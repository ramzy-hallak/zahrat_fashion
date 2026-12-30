import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/localization/locale_cubit.dart';
import '../../../../core/widgets/skeleton.dart';
import '../manager/favorites_cubit.dart';
import '../manager/products_cubit.dart';
import 'products_view.dart';

// صفحة المفضلة: المنتجات اللي حط عليها المستخدم قلب
class FavoritesView extends StatelessWidget {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text(
          context.tr('المفضلة', 'Favorites'),
          style: Theme.of(context).textTheme.displaySmall,
        ),
      ),
      body: BlocBuilder<ProductsCubit, ProductsState>(
        builder: (context, productsState) {
          if (productsState is ProductsLoading ||
              productsState is ProductsInitial) {
            return const SingleChildScrollView(child: ProductGridSkeleton());
          }
          if (productsState is ProductsFailure) {
            return Center(child: Text(productsState.errMessage));
          }
          if (productsState is ProductsSuccess) {
            return BlocBuilder<FavoritesCubit, FavoritesState>(
              builder: (context, favoritesState) {
                final favorites = productsState.products
                    .where((p) => favoritesState.isFavorite(p.id))
                    .toList();
                if (favorites.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.favorite_border,
                          size: 54,
                          color: Color(0xFF6D214F),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          context.tr(
                            'ما في شي بالمفضلة لسا',
                            'No favorites yet',
                          ),
                          style: const TextStyle(fontSize: 18),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          context.tr(
                            'كبس القلب على أي منتج يعجبك',
                            'Tap the heart on any product you like',
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
                  gridDelegate:
                      const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 230,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.98,
                  ),
                  itemCount: favorites.length,
                  itemBuilder: (context, index) => ProductCard(
                    product: favorites[index],
                    heroTagPrefix: 'favorites',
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
