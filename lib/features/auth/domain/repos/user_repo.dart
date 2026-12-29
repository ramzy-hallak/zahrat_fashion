import 'package:fpdart/fpdart.dart';
import 'package:zahrat_fashion/features/auth/domain/entities/user_entites.dart'
    show UserEntity;
import '../../../../core/error/failures.dart';

abstract class AuthRepo {
  Future<Either<Failure, UserEntity>> loginWithGoogle();

  UserEntity? currentUser();

  Future<void> signOut();
}
