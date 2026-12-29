import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:zahrat_fashion/core/error/failures.dart';
import 'package:zahrat_fashion/core/localization/locale_cubit.dart';
import 'package:zahrat_fashion/core/theme/theme_cubit.dart';
import 'package:zahrat_fashion/features/products/domain/entities/product_entity.dart';
import 'package:zahrat_fashion/features/products/domain/repos/products_repo.dart';
import 'package:zahrat_fashion/features/products/presentation/manager/products_cubit.dart';
import 'package:zahrat_fashion/features/profile/domain/entities/profile_entity.dart';

class _FakeProductsRepo implements ProductsRepo {
  @override
  Future<Either<Failure, List<ProductEntity>>> getProducts() async {
    return const Right([
      ProductEntity(
        id: 1,
        name: 'فستان سهرة',
        description: 'فستان سهرة طويل',
        price: 150,
      ),
    ]);
  }
}

void main() {
  test('ProductsCubit بيجيب المنتجات وبينجح', () async {
    final cubit = ProductsCubit(_FakeProductsRepo());
    await cubit.getProducts();
    expect(cubit.state, isA<ProductsSuccess>());
    final state = cubit.state as ProductsSuccess;
    expect(state.products.length, 1);
    expect(state.products.first.name, 'فستان سهرة');
    await cubit.close();
  });

  test('LocaleCubit بيبدل بين العربي والإنجليزي', () async {
    final cubit = LocaleCubit();
    expect(cubit.isArabic, isTrue);
    cubit.setLocale('en');
    expect(cubit.isArabic, isFalse);
    cubit.toggle();
    expect(cubit.isArabic, isTrue);
    await cubit.close();
  });

  test('ThemeCubit بيبدل الدارك مود', () async {
    final cubit = ThemeCubit();
    expect(cubit.isDark, isFalse);
    cubit.setDark(true);
    expect(cubit.state, ThemeMode.dark);
    expect(cubit.isDark, isTrue);
    await cubit.close();
  });

  test('ProfileEntity بيميز الأدمن من اليوزر', () {
    const admin = ProfileEntity(
      id: '1',
      email: 'admin@test.com',
      displayName: 'Admin',
      role: 'admin',
    );
    const user = ProfileEntity(
      id: '2',
      email: 'user@test.com',
      displayName: 'User',
    );
    expect(admin.isAdmin, isTrue);
    expect(user.isAdmin, isFalse);
    expect(user.role, 'user');
  });
}
