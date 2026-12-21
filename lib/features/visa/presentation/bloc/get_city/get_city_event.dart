import 'package:equatable/equatable.dart';

abstract class GetCityEvent extends Equatable {
  const GetCityEvent();

  @override
  List<Object?> get props => [];
}

class FetchCityEvent extends GetCityEvent {
  final String? countryId;

  const FetchCityEvent({this.countryId});

  @override
  List<Object?> get props => [countryId];
}
