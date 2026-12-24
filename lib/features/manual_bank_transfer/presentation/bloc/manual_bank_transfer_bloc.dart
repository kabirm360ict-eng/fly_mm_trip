import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/usecases/get_bank_details_usecase.dart';
import '../../domain/usecases/get_manual_bank_transfer_list_usecase.dart';
import '../../domain/usecases/submit_manual_bank_transfer_usecase.dart';
import 'manual_bank_transfer_event.dart';
import 'manual_bank_transfer_state.dart';

@injectable
class ManualBankTransferBloc extends Bloc<ManualBankTransferEvent, ManualBankTransferState> {
  final SubmitManualBankTransferUsecase submitManualBankTransferUsecase;
  final GetManualBankTransferListUsecase getManualBankTransferListUsecase;
  final GetBankDetailsUsecase getBankDetailsUsecase;

  ManualBankTransferBloc(
    this.submitManualBankTransferUsecase,
    this.getManualBankTransferListUsecase,
    this.getBankDetailsUsecase,
  ) : super(ManualBankTransferInitialState()) {
    on<SubmitManualBankTransferEvent>(_onSubmitManualBankTransfer);
    on<GetManualBankTransferListEvent>(_onGetManualBankTransferList);
    on<GetBankDetailsEvent>(_onGetBankDetails);
  }

  Future<void> _onSubmitManualBankTransfer(
    SubmitManualBankTransferEvent event,
    Emitter<ManualBankTransferState> emit,
  ) async {
    emit(ManualBankTransferLoadingState());
    final result = await submitManualBankTransferUsecase(
      invoiceId: event.invoiceId,
      amount: event.amount,
      bankName: event.bankName,
      accountNumber: event.accountNumber,
      accountName: event.accountName,
      transferDate: event.transferDate,
      receiptFilePath: event.receiptFilePath,
    );
    result.fold(
      (failure) => emit(ManualBankTransferFailureState(failure.message)),
      (response) => emit(ManualBankTransferSuccessState(response)),
    );
  }

  Future<void> _onGetManualBankTransferList(
    GetManualBankTransferListEvent event,
    Emitter<ManualBankTransferState> emit,
  ) async {
    emit(ManualBankTransferListLoadingState());
    final result = await getManualBankTransferListUsecase();
    result.fold(
      (failure) => emit(ManualBankTransferListFailureState(failure.message)),
      (response) => emit(ManualBankTransferListLoadedState(response)),
    );
  }

  Future<void> _onGetBankDetails(
    GetBankDetailsEvent event,
    Emitter<ManualBankTransferState> emit,
  ) async {
    emit(BankDetailsLoadingState());
    final result = await getBankDetailsUsecase();
    result.fold(
      (failure) => emit(BankDetailsFailureState(failure.message)),
      (response) => emit(BankDetailsLoadedState(response)),
    );
  }
}
