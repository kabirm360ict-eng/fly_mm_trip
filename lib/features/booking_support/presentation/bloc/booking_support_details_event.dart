part of 'booking_support_details_bloc.dart';

sealed class BookingSupportDetailsEvent extends Equatable {
  const BookingSupportDetailsEvent();

  @override
  List<Object?> get props => [];
}

class GetBookingSupportDetailsEvent extends BookingSupportDetailsEvent {
  final dynamic id;

  const GetBookingSupportDetailsEvent(this.id);

  @override
  List<Object?> get props => [id];
}
