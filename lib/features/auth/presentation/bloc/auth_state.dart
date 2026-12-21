part of 'auth_bloc.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object> get props => [];
}

final class AuthInitial extends AuthState {}

// sign in
final class AuthSignInLoadingState extends AuthState {}

final class AuthSignInSuccessState extends AuthState {
  final SignInResponseEntities signInResponseEntities;
  const AuthSignInSuccessState({required this.signInResponseEntities});

  @override
  List<Object> get props => [signInResponseEntities];
}

final class AuthSignInFailureState extends AuthState {
  final String message;
  const AuthSignInFailureState({required this.message});

  @override
  List<Object> get props => [message];
}

// sign up
final class AuthSignUpLoadingState extends AuthState {}

final class AuthSignUpSuccessState extends AuthState {
  final SignUpResponseEntities signUpResponseEntities;
  const AuthSignUpSuccessState({required this.signUpResponseEntities});

  @override
  List<Object> get props => [signUpResponseEntities];
}

final class AuthSignUpFailureState extends AuthState {
  final String message;
  const AuthSignUpFailureState({required this.message});

  @override
  List<Object> get props => [message];
}

// verify otp
final class AuthVerifyOtpLoadingState extends AuthState {}

final class AuthVerifyOtpSuccessState extends AuthState {
  final VerifyOtpResponseEntities verifyOtpResponseEntities;
  const AuthVerifyOtpSuccessState({required this.verifyOtpResponseEntities});

  @override
  List<Object> get props => [verifyOtpResponseEntities];
}

final class AuthVerifyOtpFailureState extends AuthState {
  final String message;
  const AuthVerifyOtpFailureState({required this.message});

  @override
  List<Object> get props => [message];
}

// forgot password
final class AuthForgotPasswordLoadingState extends AuthState {}

final class AuthForgotPasswordSuccessState extends AuthState {
  final ForgotPasswordResponseEntities forgotPasswordResponseEntities;
  const AuthForgotPasswordSuccessState({
    required this.forgotPasswordResponseEntities,
  });

  @override
  List<Object> get props => [forgotPasswordResponseEntities];
}

final class AuthForgotPasswordFailureState extends AuthState {
  final String message;
  const AuthForgotPasswordFailureState({required this.message});

  @override
  List<Object> get props => [message];
}

// match otp
final class AuthMatchOtpLoadingState extends AuthState {}

final class AuthMatchOtpSuccessState extends AuthState {
  final MatchOtpResponseEntities matchOtpResponseEntities;
  const AuthMatchOtpSuccessState({required this.matchOtpResponseEntities});

  @override
  List<Object> get props => [matchOtpResponseEntities];
}

final class AuthMatchOtpFailureState extends AuthState {
  final String message;
  const AuthMatchOtpFailureState({required this.message});

  @override
  List<Object> get props => [message];
}

// change password
final class AuthChangePasswordLoadingState extends AuthState {}

final class AuthChangePasswordSuccessState extends AuthState {
  final ChangePasswordResponseEntities changePasswordResponseEntities;
  const AuthChangePasswordSuccessState({
    required this.changePasswordResponseEntities,
  });

  @override
  List<Object> get props => [changePasswordResponseEntities];
}

final class AuthChangePasswordFailureState extends AuthState {
  final String message;
  const AuthChangePasswordFailureState({required this.message});

  @override
  List<Object> get props => [message];
}
