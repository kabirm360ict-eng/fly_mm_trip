import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/usecases/sign_in_usecase.dart';
import '../../domain/usecases/sign_up_usecase.dart';
import '../../domain/entities/forgot_password_request_entities.dart';
import '../../domain/entities/match_otp_request_entities.dart';
import '../../domain/entities/sigin_in_response_entities.dart';
import '../../domain/entities/sign_in_request_entities.dart';
import '../../domain/entities/sign_up_response_entities.dart';
import '../../domain/usecases/verify_otp_usecase.dart';
import '../../domain/entities/verify_otp_request_entities.dart';
import '../../domain/entities/verify_otp_response_entities.dart';
import '../../domain/usecases/forgot_password_usecase.dart';
import '../../domain/entities/forgot_password_response_entities.dart';
import '../../domain/usecases/match_otp_usecase.dart';
import '../../domain/entities/match_otp_response_entities.dart';
import '../../domain/usecases/change_password_usecase.dart';
import '../../domain/entities/change_password_request_entities.dart';
import '../../domain/entities/change_password_response_entities.dart';

part 'auth_event.dart';
part 'auth_state.dart';

@injectable
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SignInUsecase signInUsecase;
  final SignUpUsecase signUpUsecase;
  final VerifyOtpUsecase verifyOtpUsecase;
  final ForgotPasswordUsecase forgotPasswordUsecase;
  final MatchOtpUsecase matchOtpUsecase;
  final ChangePasswordUsecase changePasswordUsecase;

  AuthBloc(
    this.signInUsecase,
    this.signUpUsecase,
    this.verifyOtpUsecase,
    this.forgotPasswordUsecase,
    this.matchOtpUsecase,
    this.changePasswordUsecase,
  ) : super(AuthInitial()) {
    on<AuthSignInEvent>(_onSignIn);
    on<AuthSignUpEvent>(_onSignUp);
    on<AuthVerifyOtpEvent>(_onVerifyOtp);
    on<AuthForgotPasswordEvent>(_onForgotPassword);
    on<AuthMatchOtpEvent>(_onMatchOtp);
    on<AuthChangePasswordEvent>(_onChangePassword);
  }

  // sign in
  Future<void> _onSignIn(AuthSignInEvent event, Emitter<AuthState> emit) async {
    emit(AuthSignInLoadingState());
    final result = await signInUsecase(event.signInRequestEntities);
    result.fold(
      (failure) => emit(AuthSignInFailureState(message: failure.message)),
      (response) =>
          emit(AuthSignInSuccessState(signInResponseEntities: response)),
    );
  }

  // sign up
  Future<void> _onSignUp(AuthSignUpEvent event, Emitter<AuthState> emit) async {
    emit(AuthSignUpLoadingState());
    final result = await signUpUsecase(
      SignUpParams(body: event.body, files: event.files),
    );
    result.fold(
      (failure) => emit(AuthSignUpFailureState(message: failure.message)),
      (response) =>
          emit(AuthSignUpSuccessState(signUpResponseEntities: response)),
    );
  }

  // verify otp
  Future<void> _onVerifyOtp(
    AuthVerifyOtpEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthVerifyOtpLoadingState());
    final result = await verifyOtpUsecase(event.verifyOtpRequestEntities);
    result.fold(
      (failure) => emit(AuthVerifyOtpFailureState(message: failure.message)),
      (response) =>
          emit(AuthVerifyOtpSuccessState(verifyOtpResponseEntities: response)),
    );
  }

  // forgot password
  Future<void> _onForgotPassword(
    AuthForgotPasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthForgotPasswordLoadingState());
    final result = await forgotPasswordUsecase(
      event.forgotPasswordRequestEntities,
    );
    result.fold(
      (failure) =>
          emit(AuthForgotPasswordFailureState(message: failure.message)),
      (response) => emit(
        AuthForgotPasswordSuccessState(
          forgotPasswordResponseEntities: response,
        ),
      ),
    );
  }

  // match otp
  Future<void> _onMatchOtp(
    AuthMatchOtpEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthMatchOtpLoadingState());
    final result = await matchOtpUsecase(event.matchOtpRequestEntities);
    result.fold(
      (failure) => emit(AuthMatchOtpFailureState(message: failure.message)),
      (response) =>
          emit(AuthMatchOtpSuccessState(matchOtpResponseEntities: response)),
    );
  }

  // change password
  Future<void> _onChangePassword(
    AuthChangePasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthChangePasswordLoadingState());
    final result = await changePasswordUsecase(
      event.changePasswordRequestEntities,
    );
    result.fold(
      (failure) =>
          emit(AuthChangePasswordFailureState(message: failure.message)),
      (response) => emit(
        AuthChangePasswordSuccessState(
          changePasswordResponseEntities: response,
        ),
      ),
    );
  }
}
