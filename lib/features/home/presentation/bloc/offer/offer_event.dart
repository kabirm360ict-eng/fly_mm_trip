part of 'offer_bloc.dart';

sealed class OfferEvent extends Equatable {
  const OfferEvent();

  @override
  List<Object?> get props => [];
}

class GetOfferEvent extends OfferEvent {
  final dynamic skip;
  final dynamic limit;

  const GetOfferEvent({this.skip, this.limit});

  @override
  List<Object?> get props => [skip, limit];
}
