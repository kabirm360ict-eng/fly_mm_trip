// ignore_for_file: use_null_aware_elements
part of 'profile_bloc.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object> get props => [];
}

// get profile
class GetProfileEvent extends ProfileEvent {}

// update profile
class UpdateProfileEvent extends ProfileEvent {
  final Map<String, dynamic> body;
  final Map<String, String>? files;

  const UpdateProfileEvent({required this.body, this.files});

  @override
  List<Object> get props => [body, if (files != null) files!];
}

// change password
class ChangePasswordEvent extends ProfileEvent {
  final ChangePasswordRequestEntities changePasswordRequestEntities;
  const ChangePasswordEvent({required this.changePasswordRequestEntities});

  @override
  List<Object> get props => [changePasswordRequestEntities];
}
