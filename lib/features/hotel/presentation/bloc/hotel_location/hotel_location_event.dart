part of 'hotel_location_bloc.dart';

sealed class HotelLocationEvent extends Equatable {
  const HotelLocationEvent();

  @override
  List<Object?> get props => [];
}

class GetHotelLocationEvent extends HotelLocationEvent {
  final dynamic skip;
  final dynamic limit;
  final dynamic search;

  const GetHotelLocationEvent({this.skip = 0, this.limit = 20, this.search});

  @override
  List<Object?> get props => [skip, limit, search];
}
