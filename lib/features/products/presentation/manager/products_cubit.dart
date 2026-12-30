import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repos/products_repo.dart';
part 'products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  final ProductsRepo productsRepo;
  ProductsCubit(this.productsRepo) : super(ProductsInitial());

  Future<void> getProducts() async {
    // الكاش أولاً لعرض فوري، وبعدين تحديث من الشبكة بالخلفية
    final cached = await productsRepo.getCachedProducts();
    if (cached.isNotEmpty) {
      emit(ProductsSuccess(cached));
    } else if (state is! ProductsSuccess) {
      emit(ProductsLoading());
    }
    final result = await productsRepo.getProducts();
    result.fold(
      (failure) {
        if (state is! ProductsSuccess) {
          emit(ProductsFailure(failure.errMessage));
        }
      },
      (products) => emit(ProductsSuccess(products)),
    );
  } 

  // بترجع null إذا نجحت، أو رسالة الخطأ إذا فشلت
  Future<String?> addProduct(ProductEntity product) async {
    final result = await productsRepo.addProduct(product);
    return result.fold((failure) => failure.errMessage, (_) {
      getProducts();
      return null;
    });
  }

  Future<String?> updateProduct(ProductEntity product) async {
    final result = await productsRepo.updateProduct(product);
    return result.fold((failure) => failure.errMessage, (_) {
      getProducts();
      return null;
    });
  }

  // بيرجع رابط الصورة بعد رفعها، أو null إذا فشل الرفع
  Future<String?> uploadProductImage(File image) async {
    final result = await productsRepo.uploadProductImage(image);
    return result.fold((_) => null, (url) => url);
  }

  Future<String?> deleteProduct(int id) async {
    final result = await productsRepo.deleteProduct(id);
    return result.fold((failure) => failure.errMessage, (_) {
      getProducts();
      return null;
    });
  }
}
