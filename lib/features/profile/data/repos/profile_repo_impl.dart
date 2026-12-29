import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/profile_entity.dart';
import '../../domain/repos/profile_repo.dart';

class ProfileRepoImpl implements ProfileRepo {
  final SupabaseClient supabase;
  ProfileRepoImpl(this.supabase);

  @override
  Future<Either<Failure, ProfileEntity>> saveProfile(
    ProfileEntity profile,
  ) async {
    try {
      await supabase.from('profiles').upsert({
        'id': profile.id,
        'email': profile.email,
        'display_name': profile.displayName,
      });
      return Right(profile);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // بينضاف المستخدم أول مرة بس بـ role=user، وإذا موجود أصلاً
  // ما بينمس سجلو حتى ما يرجع الـ admin لـ user.
  @override
  Future<Either<Failure, ProfileEntity>> syncProfile(
    ProfileEntity profile,
  ) async {
    try {
      await supabase.from('profiles').upsert(
        {
          'id': profile.id,
          'email': profile.email,
          'display_name': profile.displayName,
          'role': 'user',
        },
        onConflict: 'id',
        ignoreDuplicates: true,
      );
      return Right(profile);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ProfileEntity?>> getAdmin() async {
    try {
      final row = await supabase
          .from('profiles')
          .select()
          .eq('role', 'admin')
          .limit(1)
          .maybeSingle();
      if (row == null) return const Right(null);
      return Right(
        ProfileEntity(
          id: row['id'] as String,
          email: row['email'] as String? ?? '',
          displayName: row['display_name'] as String? ?? '',
          role: row['role'] as String? ?? 'admin',
        ),
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ProfileEntity>>> getProfiles() async {
    try {
      final data = await supabase.from('profiles').select();
      return Right(
        data
            .map(
              (row) => ProfileEntity(
                id: row['id'] as String,
                email: row['email'] as String? ?? '',
                displayName: row['display_name'] as String? ?? '',
                role: row['role'] as String? ?? 'user',
              ),
            )
            .toList(),
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
