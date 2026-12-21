part of 'money_receipt_bloc.dart';

sealed class MoneyReceiptState extends Equatable {
  const MoneyReceiptState();

  @override
  List<Object?> get props => [];
}

class MoneyReceiptInitialState extends MoneyReceiptState {}

class MoneyReceiptLoadingState extends MoneyReceiptState {}

class MoneyReceiptSuccessState extends MoneyReceiptState {
  final MoneyReceiptResponseEntities moneyReceiptResponseEntities;

  const MoneyReceiptSuccessState({required this.moneyReceiptResponseEntities});

  @override
  List<Object?> get props => [moneyReceiptResponseEntities];
}

class MoneyReceiptFailureState extends MoneyReceiptState {
  final String message;

  const MoneyReceiptFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}
