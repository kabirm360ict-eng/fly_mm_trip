import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/change_password_request_entities.dart';
import '../../domain/entities/change_password_response_entities.dart';
import '../../domain/entities/get_profile_entitites.dart';
import '../../domain/entities/update_profile_response_entities.dart';
import '../../domain/usecases/change_password_usecase.dart';
import '../../domain/usecases/get_profile_usecases.dart';
import '../../domain/usecases/update_profile_usecases.dart';

part 'profile_event.dart';
part 'profile_state.dart';

@injectable
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetProfileUseCase _getProfileUseCase;
  final UpdateProfileUseCase _updateProfileUseCase;
  final ChangePasswordUseCase _changePasswordUseCase;

  ProfileBloc(this._getProfileUseCase, this._updateProfileUseCase, this._changePasswordUseCase) : super(ProfileInitialState()) {
    on<GetProfileEvent>(_onGetProfile);
    on<UpdateProfileEvent>(_onUpdateProfile);
    on<ChangePasswordEvent>(_onChangePassword);
  }

  Future<void> _onGetProfile(GetProfileEvent event, Emitter<ProfileState> emit) async {
    emit(ProfileLoadingState());
    final result = await _getProfileUseCase();
    result.fold(
      (failure) => emit(ProfileFailureState(message: failure.message)),
      (responseEntities) => emit(ProfileSuccessState(profileEntities: responseEntities)),
    );
  }

  Future<void> _onUpdateProfile(UpdateProfileEvent event, Emitter<ProfileState> emit) async {
    emit(UpdateProfileLoadingState());
    final result = await _updateProfileUseCase(event.body, files: event.files);
    result.fold(
      (failure) => emit(UpdateProfileFailureState(message: failure.message)),
      (responseEntities) => emit(UpdateProfileSuccessState(profileEntities: responseEntities)),
    );
  }

  // change password
  Future<void> _onChangePassword(ChangePasswordEvent event, Emitter<ProfileState> emit) async {
    emit(ChangePasswordLoadingState());
    final result = await _changePasswordUseCase(event.changePasswordRequestEntities);
    result.fold(
      (failure) => emit(ChangePasswordFailureState(message: failure.message)),
      (responseEntities) => emit(ChangePasswordSuccessState(changePasswordResponseEntities: responseEntities)),
    );
  }
}
