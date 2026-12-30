part of 'favorites_cubit.dart';

class FavoritesState {
  final Set<int> favoriteIds;
  const FavoritesState(this.favoriteIds);

  bool isFavorite(int productId) => favoriteIds.contains(productId);
}
