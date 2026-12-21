import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/money_receipt_response_entities.dart';
import '../../domain/usecases/get_money_receipt_usecase.dart';

part 'money_receipt_event.dart';
part 'money_receipt_state.dart';

@injectable
class MoneyReceiptBloc extends Bloc<MoneyReceiptEvent, MoneyReceiptState> {
  final GetMoneyReceiptUseCase _getMoneyReceiptUseCase;

  MoneyReceiptBloc(this._getMoneyReceiptUseCase) : super(MoneyReceiptInitialState()) {
    on<GetMoneyReceiptEvent>(_onGetMoneyReceipt);
  }

  Future<void> _onGetMoneyReceipt(GetMoneyReceiptEvent event, Emitter<MoneyReceiptState> emit) async {
    emit(MoneyReceiptLoadingState());
    final result = await _getMoneyReceiptUseCase();
    result.fold(
      (failure) => emit(MoneyReceiptFailureState(message: failure.message)),
      (responseEntities) => emit(MoneyReceiptSuccessState(moneyReceiptResponseEntities: responseEntities)),
    );
  }
}
