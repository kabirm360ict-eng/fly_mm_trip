part of 'booking_support_bloc.dart';

sealed class BookingSupportState extends Equatable {
  const BookingSupportState();

  @override
  List<Object?> get props => [];
}

class BookingSupportInitialState extends BookingSupportState {}

class BookingSupportLoadingState extends BookingSupportState {}

class BookingSupportSuccessState extends BookingSupportState {
  final GetbookingSupportListEntities bookingSupportListEntities;

  const BookingSupportSuccessState({required this.bookingSupportListEntities});

  @override
  List<Object?> get props => [bookingSupportListEntities];
}

class BookingSupportFailureState extends BookingSupportState {
  final String message;

  const BookingSupportFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}
