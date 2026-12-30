import 'dart:io';

import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/product_entity.dart';

abstract class ProductsRepo {
  Future<Either<Failure, List<ProductEntity>>> getProducts();

  // المنتجات المحفوظة بالكاش المحلي لعرضها فوراً عند فتح التطبيق
  Future<List<ProductEntity>> getCachedProducts();

  // أرقام المفضلة المحفوظة بالكاش المحلي
  Future<Set<int>> getCachedFavoriteIds(String userId);
  Future<Either<Failure, Unit>> addProduct(ProductEntity product);
  Future<Either<Failure, Unit>> updateProduct(ProductEntity product);
  Future<Either<Failure, Unit>> deleteProduct(int id);

  // بيرفع صورة منتج من جهاز الأدمن لSupabase Storage وبيرجع رابطها العام
  Future<Either<Failure, String>> uploadProductImage(File image);

  // أرقام المنتجات اللي حطها المستخدم بالمفضلة
  Future<Either<Failure, Set<int>>> getFavoriteIds(String userId);

  // بيضيف المنتج للمفضلة أو بيشيلو منها حسب isFavorite
  Future<Either<Failure, Unit>> toggleFavorite({
    required String userId,
    required int productId,
    required bool isFavorite,
  });
}
