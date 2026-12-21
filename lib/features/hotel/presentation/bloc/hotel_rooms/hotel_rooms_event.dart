import 'package:equatable/equatable.dart';
import '../../../domain/entities/hotel_rooms_request_entitites.dart';

abstract class HotelRoomsEvent extends Equatable {
  const HotelRoomsEvent();

  @override
  List<Object?> get props => [];
}

class GetHotelRoomsEvent extends HotelRoomsEvent {
  final HotelRoomsRequestEntities params;

  const GetHotelRoomsEvent(this.params);

  @override
  List<Object?> get props => [params];
}
