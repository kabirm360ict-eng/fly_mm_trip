import 'package:equatable/equatable.dart';

import '../../../domain/entities/hotel_booking_request_entities.dart';

abstract class HotelBookingEvent extends Equatable {
  const HotelBookingEvent();

  @override
  List<Object?> get props => [];
}

class CreateHotelBookingEvent extends HotelBookingEvent {
  final HotelBookingRequestEntities params;

  const CreateHotelBookingEvent(this.params);

  @override
  List<Object?> get props => [params];
}
