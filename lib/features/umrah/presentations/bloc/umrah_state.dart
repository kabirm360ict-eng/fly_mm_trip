part of 'umrah_bloc.dart';

sealed class UmrahState extends Equatable {
  const UmrahState();

  @override
  List<Object?> get props => [];
}

// for umrah packages
final class UmrahInitialState extends UmrahState {}

final class UmrahPackageLoadingState extends UmrahState {}

final class UmrahPackageSuccessState extends UmrahState {
  final GetUmrahPackageResponseEntities umrahPackageEntities;

  const UmrahPackageSuccessState({required this.umrahPackageEntities});

  @override
  List<Object?> get props => [umrahPackageEntities];
}

final class UmrahPackageFailureState extends UmrahState {
  final String message;

  const UmrahPackageFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}

// for umrah package details
final class UmrahPackageDetailsLoadingState extends UmrahState {}

final class UmrahPackageDetailsSuccessState extends UmrahState {
  final UmrahPackageDetailsResponseEntities umrahPackageDetailsEntities;

  const UmrahPackageDetailsSuccessState({required this.umrahPackageDetailsEntities});

  @override
  List<Object?> get props => [umrahPackageDetailsEntities];
}

final class UmrahPackageDetailsFailureState extends UmrahState {
  final String message;

  const UmrahPackageDetailsFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}

// for book umrah package
final class BookUmrahPackageLoadingState extends UmrahState {}

final class BookUmrahPackageSuccessState extends UmrahState {
  final BookUmrahPackageResponseEntities response;

  const BookUmrahPackageSuccessState({required this.response});

  @override
  List<Object?> get props => [response];
}

final class BookUmrahPackageFailureState extends UmrahState {
  final String message;

  const BookUmrahPackageFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}

// for umrah booking list
final class UmrahBookingListLoadingState extends UmrahState {}

final class UmrahBookingListSuccessState extends UmrahState {
  final UmrahBookingListResponseEntities umrahBookingListEntities;

  const UmrahBookingListSuccessState({required this.umrahBookingListEntities});

  @override
  List<Object?> get props => [umrahBookingListEntities];
}

final class UmrahBookingListFailureState extends UmrahState {
  final String message;

  const UmrahBookingListFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}

// for umrah booking details
final class UmrahBookingDetailsLoadingState extends UmrahState {}

final class UmrahBookingDetailsSuccessState extends UmrahState {
  final UmrahBookingDetailsResponseEntities umrahBookingDetailsEntities;

  const UmrahBookingDetailsSuccessState({required this.umrahBookingDetailsEntities});

  @override
  List<Object?> get props => [umrahBookingDetailsEntities];
}

final class UmrahBookingDetailsFailureState extends UmrahState {
  final String message;

  const UmrahBookingDetailsFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}
