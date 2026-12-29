import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/product_entity.dart';

abstract class ProductsRepo {
  Future<Either<Failure, List<ProductEntity>>> getProducts();
}
