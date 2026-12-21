part of 'airport_bloc.dart';

sealed class AirportEvent extends Equatable {
  const AirportEvent();

  @override
  List<Object?> get props => [];
}

class GetAirportsEvent extends AirportEvent {
  final int skip;
  final int limit;
  final String? name;
  final String? countryId;

  const GetAirportsEvent({this.skip = 0, this.limit = 20, this.name, this.countryId});

  @override
  List<Object?> get props => [skip, limit, name, countryId];
}
