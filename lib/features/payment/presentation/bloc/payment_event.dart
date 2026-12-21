part of 'payment_bloc.dart';

sealed class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object> get props => [];
}

class SslPaymentEvent extends PaymentEvent {
  final String invoiceId;
  const SslPaymentEvent({required this.invoiceId});

  @override
  List<Object> get props => [invoiceId];
}
