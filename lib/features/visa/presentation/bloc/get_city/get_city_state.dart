import 'package:equatable/equatable.dart';
import 'package:fly_mm_trip/features/visa/domain/entities/get_city_response_entities.dart';

abstract class GetCityState extends Equatable {
  const GetCityState();

  @override
  List<Object?> get props => [];
}

class GetCityInitialState extends GetCityState {}

class GetCityLoadingState extends GetCityState {}

class GetCitySuccessState extends GetCityState {
  final GetCityResponseEntities getCityResponse;

  const GetCitySuccessState(this.getCityResponse);

  @override
  List<Object?> get props => [getCityResponse];
}

class GetCityFailureState extends GetCityState {
  final String message;

  const GetCityFailureState(this.message);

  @override
  List<Object?> get props => [message];
}
