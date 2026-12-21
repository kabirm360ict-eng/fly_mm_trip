part of 'booking_support_bloc.dart';

sealed class BookingSupportEvent extends Equatable {
  const BookingSupportEvent();

  @override
  List<Object> get props => [];
}

class GetBookingSupportListEvent extends BookingSupportEvent {
  const GetBookingSupportListEvent();

  @override
  List<Object> get props => [];
}
