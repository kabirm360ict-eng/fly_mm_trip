import 'package:equatable/equatable.dart';

sealed class InvoiceEvent extends Equatable {
  const InvoiceEvent();

  @override
  List<Object?> get props => [];
}

class GetInvoicesEvent extends InvoiceEvent {
  const GetInvoicesEvent();

  @override
  List<Object?> get props => [];
}

class GetInvoiceDetailsEvent extends InvoiceEvent {
  final String id;
  const GetInvoiceDetailsEvent(this.id);
  @override
  List<Object?> get props => [id];
}
