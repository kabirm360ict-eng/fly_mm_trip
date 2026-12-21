part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object> get props => [];
}

// sign in
class AuthSignInEvent extends AuthEvent {
  final SignInRequestEntities signInRequestEntities;
  const AuthSignInEvent({required this.signInRequestEntities});

  @override
  List<Object> get props => [signInRequestEntities];
}

// sign up
class AuthSignUpEvent extends AuthEvent {
  final Map<String, dynamic> body;
  final Map<String, String>? files;
  const AuthSignUpEvent({required this.body, this.files});

  @override
  List<Object> get props => [body, ?files];
}

// verify otp
class AuthVerifyOtpEvent extends AuthEvent {
  final VerifyOtpRequestEntities verifyOtpRequestEntities;
  const AuthVerifyOtpEvent({required this.verifyOtpRequestEntities});

  @override
  List<Object> get props => [verifyOtpRequestEntities];
}

// forgot password
class AuthForgotPasswordEvent extends AuthEvent {
  final ForgotPasswordRequestEntities forgotPasswordRequestEntities;
  const AuthForgotPasswordEvent({required this.forgotPasswordRequestEntities});

  @override
  List<Object> get props => [forgotPasswordRequestEntities];
}

// match otp
class AuthMatchOtpEvent extends AuthEvent {
  final MatchOtpRequestEntities matchOtpRequestEntities;
  const AuthMatchOtpEvent({required this.matchOtpRequestEntities});

  @override
  List<Object> get props => [matchOtpRequestEntities];
}

// change password
class AuthChangePasswordEvent extends AuthEvent {
  final ChangePasswordRequestEntities changePasswordRequestEntities;
  const AuthChangePasswordEvent({required this.changePasswordRequestEntities});

  @override
  List<Object> get props => [changePasswordRequestEntities];
}
