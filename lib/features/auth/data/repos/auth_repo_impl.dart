import 'package:firebase_auth/firebase_auth.dart';
import 'package:fpdart/fpdart.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:zahrat_fashion/features/auth/domain/entities/user_entites.dart';
import 'package:zahrat_fashion/features/auth/domain/repos/user_repo.dart';
import '../../../../core/error/failures.dart';

class AuthRepoImpl implements AuthRepo {
  final FirebaseAuth firebaseAuth;
  AuthRepoImpl(this.firebaseAuth);

  @override
  Future<Either<Failure, UserEntity>> loginWithGoogle() async {
    try {
      final googleUser = await GoogleSignIn.instance.authenticate();
      final idToken = googleUser.authentication.idToken;
      if (idToken == null) {
        return const Left(ServerFailure('ما وصل توكن غوغل، جرب مرة تانية'));
      }
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCredential =
          await firebaseAuth.signInWithCredential(credential);
      final user = userCredential.user!;
      return Right(
        UserEntity(
          id: user.uid,
          email: user.email ?? '',
          name: user.displayName ?? '',
        ),
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const Left(ServerFailure('لغيت اختيار حساب غوغل'));
      }
      return Left(ServerFailure(e.description ?? 'فشل الدخول بغوغل'));
    } on FirebaseAuthException catch (e) {
      return Left(ServerFailure(e.message ?? 'فشل الدخول بغوغل'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  UserEntity? currentUser() {
    final user = firebaseAuth.currentUser;
    if (user == null) return null;
    return UserEntity(
      id: user.uid,
      email: user.email ?? '',
      name: user.displayName ?? '',
    );
  }

  @override
  Future<void> signOut() async {
    await GoogleSignIn.instance.signOut();
    await firebaseAuth.signOut();
  }
}
