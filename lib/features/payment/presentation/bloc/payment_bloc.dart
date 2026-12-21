import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/enitites/ssl_payment_response_entity.dart';
import '../../domain/usecases/ssl_payment_usecase.dart';

part 'payment_event.dart';
part 'payment_state.dart';

@injectable
class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final SslPaymentUsecase _sslPaymentUsecase;

  PaymentBloc(
    this._sslPaymentUsecase,
  ) : super(PaymentInitialState()) {
    on<SslPaymentEvent>(_onSslPayment);
  }

  Future<void> _onSslPayment(SslPaymentEvent event, Emitter<PaymentState> emit) async {
    emit(SslPaymentLoadingState());
    final result = await _sslPaymentUsecase(event.invoiceId);
    result.fold(
      (failure) => emit(SslPaymentFailureState(message: failure.message)),
      (responseEntities) => emit(SslPaymentSuccessState(sslPaymentResponseEntities: responseEntities)),
    );
  }

}
