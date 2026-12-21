part of 'money_receipt_bloc.dart';

sealed class MoneyReceiptEvent extends Equatable {
  const MoneyReceiptEvent();

  @override
  List<Object> get props => [];
}

class GetMoneyReceiptEvent extends MoneyReceiptEvent {
  const GetMoneyReceiptEvent();

  @override
  List<Object> get props => [];
}
