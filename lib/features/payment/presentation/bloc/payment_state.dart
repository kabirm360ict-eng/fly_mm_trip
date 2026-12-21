part of 'payment_bloc.dart';

sealed class PaymentState extends Equatable {
  const PaymentState();

  @override
  List<Object> get props => [];
}

class PaymentInitialState extends PaymentState {}

class SslPaymentLoadingState extends PaymentState {}

class SslPaymentSuccessState extends PaymentState {
  final SslPaymentResponseEntities sslPaymentResponseEntities;

  const SslPaymentSuccessState({required this.sslPaymentResponseEntities});

  @override
  List<Object> get props => [sslPaymentResponseEntities];
}

class SslPaymentFailureState extends PaymentState {
  final String message;

  const SslPaymentFailureState({required this.message});

  @override
  List<Object> get props => [message];
}
