import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/usecase/invoice_usecases.dart';
import 'invoice_event.dart';
import 'invoice_state.dart';

@injectable
class InvoiceBloc extends Bloc<InvoiceEvent, InvoiceState> {
  final InvoiceUseCases _invoiceUseCases;

  InvoiceBloc(this._invoiceUseCases) : super(InvoiceInitialState()) {
    on<GetInvoicesEvent>(_onGetInvoicesEvent);
    on<GetInvoiceDetailsEvent>(_onGetInvoiceDetailsEvent);
  }

  Future<void> _onGetInvoicesEvent(GetInvoicesEvent event, Emitter<InvoiceState> emit) async {
    emit(InvoiceLoadingState());
    final result = await _invoiceUseCases.getInvoices();
    result.fold(
      (failure) => emit(InvoiceErrorState(message: failure.message)),
      (invoiceResponseEntity) => emit(InvoiceLoadedState(invoiceResponseEntity: invoiceResponseEntity)),
    );
  }

  Future<void> _onGetInvoiceDetailsEvent(GetInvoiceDetailsEvent event, Emitter<InvoiceState> emit) async {
    emit(InvoiceDetailsLoadingState());
    final result = await _invoiceUseCases.getInvoiceDetailsAllData(event.id);
    result.fold(
      (failure) => emit(InvoiceDetailsErrorState(message: failure.message)),
      (invoiceDetailsResponseEntities) => emit(InvoiceDetailsLoadedState(invoiceDetailsResponseEntities: invoiceDetailsResponseEntities)),
    );
  }
}