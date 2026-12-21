part of 'booking_support_details_bloc.dart';

sealed class BookingSupportDetailsState extends Equatable {
  const BookingSupportDetailsState();

  @override
  List<Object?> get props => [];
}

class BookingSupportDetailsInitialState extends BookingSupportDetailsState {}

class BookingSupportDetailsLoadingState extends BookingSupportDetailsState {}

class BookingSupportDetailsSuccessState extends BookingSupportDetailsState {
  final GetbookingSupportDetailsEntities bookingSupportDetailsEntities;

  const BookingSupportDetailsSuccessState({required this.bookingSupportDetailsEntities});

  @override
  List<Object?> get props => [bookingSupportDetailsEntities];
}

class BookingSupportDetailsFailureState extends BookingSupportDetailsState {
  final String message;

  const BookingSupportDetailsFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}
