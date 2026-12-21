part of 'special_offer_bloc.dart';

sealed class SpecialOfferState extends Equatable {
  const SpecialOfferState();

  @override
  List<Object?> get props => [];
}

final class SpecialOfferInitial extends SpecialOfferState {}

final class SpecialOfferLoadingState extends SpecialOfferState {}

final class SpecialOfferSuccessState extends SpecialOfferState {
  final SpecialOfferEntities specialOfferEntities;

  const SpecialOfferSuccessState({required this.specialOfferEntities});

  @override
  List<Object?> get props => [specialOfferEntities];
}

final class SpecialOfferFailureState extends SpecialOfferState {
  final String message;

  const SpecialOfferFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}

final class SpecialOfferDetailsLoadingState extends SpecialOfferState {}

final class SpecialOfferDetailsSuccessState extends SpecialOfferState {
  final SpecialOfferDetailsResponseEntities specialOfferDetailsResponseEntities;

  const SpecialOfferDetailsSuccessState({required this.specialOfferDetailsResponseEntities});

  @override
  List<Object?> get props => [specialOfferDetailsResponseEntities];
}

final class SpecialOfferDetailsFailureState extends SpecialOfferState {
  final String message;

  const SpecialOfferDetailsFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}
