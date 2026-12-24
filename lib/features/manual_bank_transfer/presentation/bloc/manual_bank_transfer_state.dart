import 'package:equatable/equatable.dart';
import '../../domain/entities/bank_details_response_entities.dart';
import '../../domain/entities/manual_bank_transfer_list_response_entities.dart';
import '../../domain/entities/manual_bank_transfer_response_entities.dart';

abstract class ManualBankTransferState extends Equatable {
  const ManualBankTransferState();

  @override
  List<Object?> get props => [];
}

class ManualBankTransferInitialState extends ManualBankTransferState {}

class ManualBankTransferLoadingState extends ManualBankTransferState {}

class ManualBankTransferSuccessState extends ManualBankTransferState {
  final ManualBankTransferResponseEntities response;

  const ManualBankTransferSuccessState(this.response);

  @override
  List<Object?> get props => [response];
}

class ManualBankTransferFailureState extends ManualBankTransferState {
  final String message;

  const ManualBankTransferFailureState(this.message);

  @override
  List<Object?> get props => [message];
}

class ManualBankTransferListLoadingState extends ManualBankTransferState {}

class ManualBankTransferListLoadedState extends ManualBankTransferState {
  final ManualBankTransferListResponseEntities response;

  const ManualBankTransferListLoadedState(this.response);

  @override
  List<Object?> get props => [response];
}

class ManualBankTransferListFailureState extends ManualBankTransferState {
  final String message;

  const ManualBankTransferListFailureState(this.message);

  @override
  List<Object?> get props => [message];
}

class BankDetailsLoadingState extends ManualBankTransferState {}

class BankDetailsLoadedState extends ManualBankTransferState {
  final BankDetailsResponseEntities response;

  const BankDetailsLoadedState(this.response);

  @override
  List<Object?> get props => [response];
}

class BankDetailsFailureState extends ManualBankTransferState {
  final String message;

  const BankDetailsFailureState(this.message);

  @override
  List<Object?> get props => [message];
}
