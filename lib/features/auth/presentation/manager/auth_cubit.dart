import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zahrat_fashion/features/auth/domain/entities/user_entites.dart';
import 'package:zahrat_fashion/features/auth/domain/repos/user_repo.dart';
import 'package:zahrat_fashion/features/profile/domain/entities/profile_entity.dart';
import 'package:zahrat_fashion/features/profile/domain/repos/profile_repo.dart';
part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepo authRepo;
  final ProfileRepo profileRepo;
  AuthCubit(this.authRepo, this.profileRepo) : super(AuthInitial());

  void checkAuthStatus() {
    final user = authRepo.currentUser();
    if (user != null) {
      _syncProfile(user);
      emit(AuthSuccess(user));
    }
  }

  Future<void> signOut() async {
    await authRepo.signOut();
    emit(AuthInitial());
  }

  Future<void> loginWithGoogle() async {
    emit(AuthLoading());
    final result = await authRepo.loginWithGoogle();
    result.fold((failure) => emit(AuthFailure(failure.errMessage)), (user) {
      _syncProfile(user);
      emit(AuthSuccess(user));
    });
  }

  // كل مستخدم بيدخل بغوغل بينحفظ بجدول profiles بـ Supabase،
  // وupsert بيمنع التكرار إذا دخل مرة تانية.
  Future<void> _syncProfile(UserEntity user) async {
    final result = await profileRepo.syncProfile(
      ProfileEntity(id: user.id, email: user.email, displayName: user.name),
    );
    result.fold(
      (failure) => debugPrint('Profile sync failed: ${failure.errMessage}'),
      (_) => debugPrint('Profile synced: ${user.email}'),
    );
  }
}
