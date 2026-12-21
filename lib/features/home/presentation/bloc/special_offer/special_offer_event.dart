part of 'special_offer_bloc.dart';

sealed class SpecialOfferEvent extends Equatable {
  const SpecialOfferEvent();

  @override
  List<Object?> get props => [];
}

class GetSpecialOfferEvent extends SpecialOfferEvent {
  final dynamic skip;
  final dynamic limit;

  const GetSpecialOfferEvent({this.skip, this.limit});

  @override
  List<Object?> get props => [skip, limit];
}

class GetSpecialOfferDetailsEvent extends SpecialOfferEvent {
  final dynamic id;

  const GetSpecialOfferDetailsEvent({this.id});

  @override
  List<Object?> get props => [id];
}
