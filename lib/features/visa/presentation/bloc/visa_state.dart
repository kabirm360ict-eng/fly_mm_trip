part of 'visa_bloc.dart';

sealed class VisaState extends Equatable {
  const VisaState();

  @override
  List<Object> get props => [];
}

final class VisaInitial extends VisaState {}

final class VisaCountryLoadingState extends VisaState {}

final class VisaCountrySuccessState extends VisaState {
  final VisaCountryResponseEntities visaCountryResponseEntities;

  const VisaCountrySuccessState({required this.visaCountryResponseEntities});

  @override
  List<Object> get props => [visaCountryResponseEntities];
}

final class VisaCountryFailureState extends VisaState {
  final String message;

  const VisaCountryFailureState({required this.message});

  @override
  List<Object> get props => [message];
}

final class VisaTypeLoadingState extends VisaState {}

final class VisaTypeSuccessState extends VisaState {
  final VisaTypeResponseEntities visaTypeResponseEntities;

  const VisaTypeSuccessState({required this.visaTypeResponseEntities});

  @override
  List<Object> get props => [visaTypeResponseEntities];
}

final class VisaTypeFailureState extends VisaState {
  final String message;

  const VisaTypeFailureState({required this.message});

  @override
  List<Object> get props => [message];
}

final class VisaListLoadingState extends VisaState {}

final class VisaListSuccessState extends VisaState {
  final GetVisaListResponseEntities getVisaListResponseEntities;

  const VisaListSuccessState({required this.getVisaListResponseEntities});

  @override
  List<Object> get props => [getVisaListResponseEntities];
}

final class VisaListFailureState extends VisaState {
  final String message;

  const VisaListFailureState({required this.message});

  @override
  List<Object> get props => [message];
}

final class SingleVisaLoadingState extends VisaState {}

final class SingleVisaSuccessState extends VisaState {
  final SingleVisaListResponseEntities singleVisaResponseEntities;

  const SingleVisaSuccessState({required this.singleVisaResponseEntities});

  @override
  List<Object> get props => [singleVisaResponseEntities];
}

final class SingleVisaFailureState extends VisaState {
  final String message;

  const SingleVisaFailureState({required this.message});

  @override
  List<Object> get props => [message];
}

final class CreateVisaApplicationLoadingState extends VisaState {}

final class CreateVisaApplicationSuccessState extends VisaState {
  final CreateVisaApplicationResponseEntities createVisaApplicationResponseEntities;

  const CreateVisaApplicationSuccessState({required this.createVisaApplicationResponseEntities});

  @override
  List<Object> get props => [createVisaApplicationResponseEntities];
}

final class CreateVisaApplicationFailureState extends VisaState {
  final String message;

  const CreateVisaApplicationFailureState({required this.message});

  @override
  List<Object> get props => [message];
}

final class VisaApplicationListLoadingState extends VisaState {}

final class VisaApplicationListSuccessState extends VisaState {
  final VisaApplicationListResponseEntities visaApplicationListResponseEntities;

  const VisaApplicationListSuccessState({required this.visaApplicationListResponseEntities});

  @override
  List<Object> get props => [visaApplicationListResponseEntities];
}

final class VisaApplicationListFailureState extends VisaState {
  final String message;

  const VisaApplicationListFailureState({required this.message});

  @override
  List<Object> get props => [message];
}

final class VisaApplicationDetailsLoadingState extends VisaState {}

final class VisaApplicationDetailsSuccessState extends VisaState {
  final VisaApplicationDetailsResponseEntities visaApplicationDetailsResponseEntities;

  const VisaApplicationDetailsSuccessState({required this.visaApplicationDetailsResponseEntities});

  @override
  List<Object> get props => [visaApplicationDetailsResponseEntities];
}

final class VisaApplicationDetailsFailureState extends VisaState {
  final String message;

  const VisaApplicationDetailsFailureState({required this.message});

  @override
  List<Object> get props => [message];
}
