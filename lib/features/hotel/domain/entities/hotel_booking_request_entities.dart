import 'package:equatable/equatable.dart';

class HotelBookingRequestEntities extends Equatable {
  final String searchId;
  final String hotelCode;
  final String cityCode;
  final String groupCode;
  final String checkin;
  final String checkout;
  final String bookingComments;
  final List<HotelBookingItemEntity> bookingItems;
  final HotelBookingHolderEntity holder;

  const HotelBookingRequestEntities({
    required this.searchId,
    required this.hotelCode,
    required this.cityCode,
    required this.groupCode,
    required this.checkin,
    required this.checkout,
    required this.bookingComments,
    required this.bookingItems,
    required this.holder,
  });

  @override
  List<Object?> get props => [
        searchId,
        hotelCode,
        cityCode,
        groupCode,
        checkin,
        checkout,
        bookingComments,
        bookingItems,
        holder,
      ];
}

class HotelBookingItemEntity extends Equatable {
  final String roomCode;
  final String rateKey;
  final List<HotelBookingRoomEntity> rooms;

  const HotelBookingItemEntity({
    required this.roomCode,
    required this.rateKey,
    required this.rooms,
  });

  @override
  List<Object?> get props => [roomCode, rateKey, rooms];
}

class HotelBookingRoomEntity extends Equatable {
  final String roomReference;
  final List<HotelBookingPaxEntity> paxes;

  const HotelBookingRoomEntity({
    required this.roomReference,
    required this.paxes,
  });

  @override
  List<Object?> get props => [roomReference, paxes];
}

class HotelBookingPaxEntity extends Equatable {
  final String title;
  final String name;
  final String surname;
  final String type;

  const HotelBookingPaxEntity({
    required this.title,
    required this.name,
    required this.surname,
    required this.type,
  });

  @override
  List<Object?> get props => [title, name, surname, type];
}

class HotelBookingHolderEntity extends Equatable {
  final String title;
  final String name;
  final String surname;
  final String email;
  final String phoneNumber;
  final String clientNationality;

  const HotelBookingHolderEntity({
    required this.title,
    required this.name,
    required this.surname,
    required this.email,
    required this.phoneNumber,
    required this.clientNationality,
  });

  @override
  List<Object?> get props => [title, name, surname, email, phoneNumber, clientNationality];
}
