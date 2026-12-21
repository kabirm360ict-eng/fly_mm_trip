import 'package:equatable/equatable.dart';
import '../../../domain/entities/get_country_entities.dart';

abstract class GetCountryState extends Equatable {
  const GetCountryState();

  @override
  List<Object?> get props => [];
}

class GetCountryInitialState extends GetCountryState {}

class GetCountryLoadingState extends GetCountryState {}

class GetCountrySuccessState extends GetCountryState {
  final GetCountryEntities getCountryResponse;

  const GetCountrySuccessState({required this.getCountryResponse});

  @override
  List<Object?> get props => [getCountryResponse];
}

class GetCountryFailureState extends GetCountryState {
  final String message;

  const GetCountryFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}
