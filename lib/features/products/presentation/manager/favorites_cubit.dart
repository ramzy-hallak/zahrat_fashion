import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repos/products_repo.dart';
part 'favorites_state.dart';

// مفضلة المستخدم الحالي: مجموعة أرقام المنتجات اللي حط عليها قلب
class FavoritesCubit extends Cubit<FavoritesState> {
  final ProductsRepo productsRepo;
  FavoritesCubit(this.productsRepo) : super(const FavoritesState({}));

  Future<void> loadFavorites(String userId) async {
    if (userId.isEmpty) return;
    final cached = await productsRepo.getCachedFavoriteIds(userId);
    if (cached.isNotEmpty) emit(FavoritesState(cached));
    final result = await productsRepo.getFavoriteIds(userId);
    result.fold((_) {}, (ids) => emit(FavoritesState(ids)));
  }

  Future<void> toggleFavorite(String userId, int productId) async {
    final previous = state.favoriteIds;
    final isFavorite = previous.contains(productId);
    // منبدل الحالة فوراً حتى القلب يستجيب بنفس اللحظة
    final updated = {...state.favoriteIds};
    if (isFavorite) {
      updated.remove(productId);
    } else {
      updated.add(productId);
    }
    emit(FavoritesState(updated));
    final result = await productsRepo.toggleFavorite(
      userId: userId,
      productId: productId,
      isFavorite: isFavorite,
    );
    // إذا فشل الحفظ بقاعدة البيانات منرجع الحالة متل ما كانت
    result.fold((_) => emit(FavoritesState(previous)), (_) {});
  }
}
