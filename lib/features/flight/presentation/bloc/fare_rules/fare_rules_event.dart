import 'package:equatable/equatable.dart';

abstract class FareRulesEvent extends Equatable {
  const FareRulesEvent();

  @override
  List<Object> get props => [];
}

class GetFareRulesEvent extends FareRulesEvent {
  final String searchId;
  final String flightId;

  const GetFareRulesEvent({required this.searchId, required this.flightId});

  @override
  List<Object> get props => [searchId, flightId];
}
