import 'package:equatable/equatable.dart';
import '../../../domain/entities/hotel_recheck_request_entities.dart';

abstract class HotelRecheckEvent extends Equatable {
  const HotelRecheckEvent();

  @override
  List<Object?> get props => [];
}

class GetHotelRecheckEvent extends HotelRecheckEvent {
  final HotelRecheckRequestEntities params;

  const GetHotelRecheckEvent(this.params);

  @override
  List<Object?> get props => [params];
}
