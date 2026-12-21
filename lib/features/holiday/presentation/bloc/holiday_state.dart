part of 'holiday_bloc.dart';

sealed class HolidayState extends Equatable {
  const HolidayState();

  @override
  List<Object?> get props => [];
}

final class HolidayInitialState extends HolidayState {}

final class TourPackageListLoadingState extends HolidayState {}

final class TourPackageListSuccessState extends HolidayState {
  final ListOfTourPackageEntities tourPackageEntities;

  const TourPackageListSuccessState({required this.tourPackageEntities});

  @override
  List<Object?> get props => [tourPackageEntities];
}

final class TourPackageListFailureState extends HolidayState {
  final String message;

  const TourPackageListFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}

final class HolidayCountryNameLoadingState extends HolidayState {}

final class HolidayCountryNameSuccessState extends HolidayState {
  final HolidayCountryNameEntities countryNameEntities;

  const HolidayCountryNameSuccessState({required this.countryNameEntities});

  @override
  List<Object?> get props => [countryNameEntities];
}

final class HolidayCountryNameFailureState extends HolidayState {
  final String message;

  const HolidayCountryNameFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}

final class SingleTourPackageLoadingState extends HolidayState {}

final class SingleTourPackageSuccessState extends HolidayState {
  final SingleTourPackageEntities singleTourPackageEntities;

  const SingleTourPackageSuccessState({required this.singleTourPackageEntities});

  @override
  List<Object?> get props => [singleTourPackageEntities];
}

final class SingleTourPackageFailureState extends HolidayState {
  final String message;

  const SingleTourPackageFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}

final class HolidayBookingLoadingState extends HolidayState {}

final class HolidayBookingSuccessState extends HolidayState {
  final HolidayBookingResponseEntities response;

  const HolidayBookingSuccessState({required this.response});

  @override
  List<Object?> get props => [response];
}

final class HolidayBookingFailureState extends HolidayState {
  final String message;

  const HolidayBookingFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}

final class TourPackageBookingListLoadingState extends HolidayState {}

final class TourPackageBookingListSuccessState extends HolidayState {
  final TourPackageBookingListResponseEntities response;

  const TourPackageBookingListSuccessState({required this.response});

  @override
  List<Object?> get props => [response];
}

final class TourPackageBookingListFailureState extends HolidayState {
  final String message;

  const TourPackageBookingListFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}

final class TourPackageBookingDetailsLoadingState extends HolidayState {}

final class TourPackageBookingDetailsSuccessState extends HolidayState {
  final TourPackageBookingDetailsResponseEntities response;

  const TourPackageBookingDetailsSuccessState({required this.response});

  @override
  List<Object?> get props => [response];
}

final class TourPackageBookingDetailsFailureState extends HolidayState {
  final String message;

  const TourPackageBookingDetailsFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}
