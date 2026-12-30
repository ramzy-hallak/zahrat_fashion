import 'dart:convert';
import 'dart:io';

import 'package:fpdart/fpdart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repos/products_repo.dart';

class ProductsRepoImpl implements ProductsRepo {
  final SupabaseClient supabase;
  ProductsRepoImpl(this.supabase);

  @override
  Future<Either<Failure, List<ProductEntity>>> getProducts() async {
    try {
      final data = await supabase.from('products').select();
      final products = data.map((row) => ProductEntity(
        id: row['id'] as int,
        name: row['name'] as String? ?? '',
        description: row['description'] as String? ?? '',
        price: (row['price'] as num?)?.toDouble() ?? 0,
        imageUrl: row['image_url'] as String?,
      )).toList();
      await _cacheProducts(products);
      return Right(products);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  static const _productsCacheKey = 'cached_products';

  Future<void> _cacheProducts(List<ProductEntity> products) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(
        products
            .map(
              (p) => {
                'id': p.id,
                'name': p.name,
                'description': p.description,
                'price': p.price,
                'image_url': p.imageUrl,
              },
            )
            .toList(),
      );
      await prefs.setString(_productsCacheKey, encoded);
    } catch (_) {
      // الكاش تحسين سرعة بس، فشلو ما بيوقف التطبيق
    }
  }

  @override
  Future<List<ProductEntity>> getCachedProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = prefs.getString(_productsCacheKey);
      if (encoded == null) return [];
      final rows = jsonDecode(encoded) as List<dynamic>;
      return rows.map((row) {
        final map = row as Map<String, dynamic>;
        return ProductEntity(
          id: map['id'] as int,
          name: map['name'] as String? ?? '',
          description: map['description'] as String? ?? '',
          price: (map['price'] as num?)?.toDouble() ?? 0,
          imageUrl: map['image_url'] as String?,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<Set<int>> getCachedFavoriteIds(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList('cached_favorites_$userId') ?? [];
      return saved.map(int.parse).toSet();
    } catch (_) {
      return {};
    }
  }

  Future<void> _cacheFavoriteIds(String userId, Set<int> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        'cached_favorites_$userId',
        ids.map((id) => id.toString()).toList(),
      );
    } catch (_) {}
  }

  Map<String, dynamic> _toRow(ProductEntity product) => {
        'name': product.name,
        'description': product.description,
        'price': product.price,
        'image_url': product.imageUrl,
      };

  @override
  Future<Either<Failure, Unit>> addProduct(ProductEntity product) async {
    try {
      await supabase.from('products').insert(_toRow(product));
      return const Right(unit);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateProduct(ProductEntity product) async {
    try {
      await supabase.from('products').update(_toRow(product)).eq('id', product.id);
      return const Right(unit);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteProduct(int id) async {
    try {
      await supabase.from('products').delete().eq('id', id);
      return const Right(unit);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> uploadProductImage(File image) async {
    try {
      final extension = image.path.split('.').last.toLowerCase();
      final path =
          'products/${DateTime.now().millisecondsSinceEpoch}.$extension';
      await supabase.storage.from('product-images').upload(path, image);
      final publicUrl =
          supabase.storage.from('product-images').getPublicUrl(path);
      return Right(publicUrl);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Set<int>>> getFavoriteIds(String userId) async {
    try {
      final data = await supabase
          .from('favorites')
          .select('product_id')
          .eq('user_id', userId);
      final ids = data.map((row) => row['product_id'] as int).toSet();
      await _cacheFavoriteIds(userId, ids);
      return Right(ids);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> toggleFavorite({
    required String userId,
    required int productId,
    required bool isFavorite,
  }) async {
    try {
      if (isFavorite) {
        await supabase
            .from('favorites')
            .delete()
            .eq('user_id', userId)
            .eq('product_id', productId);
      } else {
        await supabase.from('favorites').insert({
          'user_id': userId,
          'product_id': productId,
        });
      }
      return const Right(unit);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
