part of 'profile_bloc.dart';

sealed class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object> get props => [];
}

// Get profile
class ProfileInitialState extends ProfileState {}

class ProfileLoadingState extends ProfileState {}

class ProfileSuccessState extends ProfileState {
  final GetProfileResponseEntities profileEntities;

  const ProfileSuccessState({required this.profileEntities});

  @override
  List<Object> get props => [profileEntities];
}

class ProfileFailureState extends ProfileState {
  final String message;

  const ProfileFailureState({required this.message});

  @override
  List<Object> get props => [message];
}

// Update profile
class UpdateProfileLoadingState extends ProfileState {}

class UpdateProfileSuccessState extends ProfileState {
  final UpdateProfileResponseEntities profileEntities;

  const UpdateProfileSuccessState({required this.profileEntities});

  @override
  List<Object> get props => [profileEntities];
}

class UpdateProfileFailureState extends ProfileState {
  final String message;

  const UpdateProfileFailureState({required this.message});

  @override
  List<Object> get props => [message];
}

// change password
class ChangePasswordLoadingState extends ProfileState {}

class ChangePasswordSuccessState extends ProfileState {
  final ChangePasswordResponseEntities changePasswordResponseEntities;
  const ChangePasswordSuccessState({required this.changePasswordResponseEntities});

  @override
  List<Object> get props => [changePasswordResponseEntities];
}

class ChangePasswordFailureState extends ProfileState {
  final String message;
  const ChangePasswordFailureState({required this.message});

  @override
  List<Object> get props => [message];
}
