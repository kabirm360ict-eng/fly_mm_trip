part of 'hotel_search_bloc.dart';

abstract class HotelSearchEvent extends Equatable {
  const HotelSearchEvent();

  @override
  List<Object?> get props => [];
}

class SearchHotelsEvent extends HotelSearchEvent {
  final HotelSearchRequestEntities request;

  const SearchHotelsEvent(this.request);

  @override
  List<Object?> get props => [request];
}
