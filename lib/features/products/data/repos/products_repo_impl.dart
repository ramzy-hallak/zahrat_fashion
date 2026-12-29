import 'package:fpdart/fpdart.dart';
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
      return Right(products);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
