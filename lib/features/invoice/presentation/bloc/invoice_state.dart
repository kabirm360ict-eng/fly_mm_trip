import 'package:equatable/equatable.dart';
import '../../domain/entities/invoice_details_response_entities.dart';
import '../../domain/entities/invoice_list_response_entities.dart';

sealed class InvoiceState extends Equatable {
  const InvoiceState();
  @override
  List<Object?> get props => [];
}

// invoice list
class InvoiceInitialState extends InvoiceState {}

class InvoiceLoadingState extends InvoiceState {}

class InvoiceLoadedState extends InvoiceState {
  final InvoiceListResponseEntities invoiceResponseEntity;
  const InvoiceLoadedState({required this.invoiceResponseEntity});

  @override
  List<Object?> get props => [invoiceResponseEntity];
}

class InvoiceErrorState extends InvoiceState {
  final String message;
  const InvoiceErrorState({required this.message});

  @override
  List<Object?> get props => [message];
}

///invoice details

class InvoiceDetailsInitialState extends InvoiceState {}

class InvoiceDetailsLoadingState extends InvoiceState {}

class InvoiceDetailsLoadedState extends InvoiceState {
  final InvoiceDetailsResponseEntities invoiceDetailsResponseEntities;
  const InvoiceDetailsLoadedState({required this.invoiceDetailsResponseEntities});
  @override
  List<Object?> get props => [invoiceDetailsResponseEntities];
}

class InvoiceDetailsErrorState extends InvoiceState {
  final String message;
  const InvoiceDetailsErrorState({required this.message});
}
