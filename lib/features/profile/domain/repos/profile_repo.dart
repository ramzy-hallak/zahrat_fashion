import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/profile_entity.dart';

abstract class ProfileRepo {
  Future<Either<Failure, ProfileEntity>> saveProfile(ProfileEntity profile);
  Future<Either<Failure, ProfileEntity>> syncProfile(ProfileEntity profile);
  Future<Either<Failure, List<ProfileEntity>>> getProfiles();
  Future<Either<Failure, ProfileEntity?>> getAdmin();
}
