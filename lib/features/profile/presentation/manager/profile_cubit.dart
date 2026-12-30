import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/profile_entity.dart';
import '../../domain/repos/profile_repo.dart';
part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepo profileRepo;
  ProfileCubit(this.profileRepo) : super(ProfileInitial());

  Future<void> saveProfile(ProfileEntity profile) async {
    emit(ProfileLoading());
    final result = await profileRepo.saveProfile(profile);
    result.fold(
      (failure) => emit(ProfileFailure(failure.errMessage)),
      (saved) => emit(ProfileSuccess(saved)),
    );
  }

  Future<void> getProfiles() async {
    // عند الريفريش منخلي القائمة ظاهرة بدل شاشة تحميل
    if (state is! ProfilesSuccess) emit(ProfilesLoading());
    final result = await profileRepo.getProfiles();
    result.fold(
      (failure) => emit(ProfileFailure(failure.errMessage)),
      (profiles) => emit(ProfilesSuccess(profiles)),
    );
  }
}
