part of 'offer_bloc.dart';

sealed class OfferState extends Equatable {
  const OfferState();

  @override
  List<Object?> get props => [];
}

final class OfferInitial extends OfferState {}

final class OfferLoadingState extends OfferState {}

final class OfferSuccessState extends OfferState {
  final OfferResponseEntities offerResponseEntities;

  const OfferSuccessState({required this.offerResponseEntities});

  @override
  List<Object?> get props => [offerResponseEntities];
}

final class OfferFailureState extends OfferState {
  final String message;

  const OfferFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}
