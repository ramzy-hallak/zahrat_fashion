part of 'profile_cubit.dart';

sealed class ProfileState {}

final class ProfileInitial extends ProfileState {}

final class ProfileLoading extends ProfileState {}

final class ProfilesLoading extends ProfileState {}

final class ProfileSuccess extends ProfileState {
  final ProfileEntity profile;
  ProfileSuccess(this.profile);
}

final class ProfilesSuccess extends ProfileState {
  final List<ProfileEntity> profiles;
  ProfilesSuccess(this.profiles);
}

final class ProfileFailure extends ProfileState {
  final String errMessage;
  ProfileFailure(this.errMessage);
}
