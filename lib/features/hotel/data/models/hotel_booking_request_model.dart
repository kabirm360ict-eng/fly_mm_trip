import 'dart:convert';

import '../../domain/entities/hotel_booking_request_entities.dart';

class HotelBookingRequestModel {
  final String searchId;
  final String hotelCode;
  final String cityCode;
  final String groupCode;
  final String checkin;
  final String checkout;
  final String bookingComments;
  final List<HotelBookingItemModel> bookingItems;
  final HotelBookingHolderModel holder;

  const HotelBookingRequestModel({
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

  factory HotelBookingRequestModel.fromEntity(HotelBookingRequestEntities entity) {
    return HotelBookingRequestModel(
      searchId: entity.searchId,
      hotelCode: entity.hotelCode,
      cityCode: entity.cityCode,
      groupCode: entity.groupCode,
      checkin: entity.checkin,
      checkout: entity.checkout,
      bookingComments: entity.bookingComments,
      bookingItems: entity.bookingItems.map(HotelBookingItemModel.fromEntity).toList(),
      holder: HotelBookingHolderModel.fromEntity(entity.holder),
    );
  }

  Map<String, dynamic> toJson() => {
        'search_id': searchId,
        'hotel_code': hotelCode,
        'city_code': cityCode,
        'group_code': groupCode,
        'checkin': checkin,
        'checkout': checkout,
        'booking_comments': bookingComments,
        'booking_items': jsonEncode(bookingItems.map((e) => e.toJson()).toList()),
        'holder': jsonEncode(holder.toJson()),
      };
}

class HotelBookingItemModel {
  final String roomCode;
  final String rateKey;
  final List<HotelBookingRoomModel> rooms;

  const HotelBookingItemModel({
    required this.roomCode,
    required this.rateKey,
    required this.rooms,
  });

  factory HotelBookingItemModel.fromEntity(HotelBookingItemEntity entity) {
    return HotelBookingItemModel(
      roomCode: entity.roomCode,
      rateKey: entity.rateKey,
      rooms: entity.rooms.map(HotelBookingRoomModel.fromEntity).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'room_code': roomCode,
        'rate_key': rateKey,
        'rooms': rooms.map((e) => e.toJson()).toList(),
      };
}

class HotelBookingRoomModel {
  final String roomReference;
  final List<HotelBookingPaxModel> paxes;

  const HotelBookingRoomModel({
    required this.roomReference,
    required this.paxes,
  });

  factory HotelBookingRoomModel.fromEntity(HotelBookingRoomEntity entity) {
    return HotelBookingRoomModel(
      roomReference: entity.roomReference,
      paxes: entity.paxes.map(HotelBookingPaxModel.fromEntity).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'room_reference': roomReference,
        'paxes': paxes.map((e) => e.toJson()).toList(),
      };
}

class HotelBookingPaxModel {
  final String title;
  final String name;
  final String surname;
  final String type;

  const HotelBookingPaxModel({
    required this.title,
    required this.name,
    required this.surname,
    required this.type,
  });

  factory HotelBookingPaxModel.fromEntity(HotelBookingPaxEntity entity) {
    return HotelBookingPaxModel(
      title: entity.title,
      name: entity.name,
      surname: entity.surname,
      type: entity.type,
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'name': name,
        'surname': surname,
        'type': type,
      };
}

class HotelBookingHolderModel {
  final String title;
  final String name;
  final String surname;
  final String email;
  final String phoneNumber;
  final String clientNationality;

  const HotelBookingHolderModel({
    required this.title,
    required this.name,
    required this.surname,
    required this.email,
    required this.phoneNumber,
    required this.clientNationality,
  });

  factory HotelBookingHolderModel.fromEntity(HotelBookingHolderEntity entity) {
    return HotelBookingHolderModel(
      title: entity.title,
      name: entity.name,
      surname: entity.surname,
      email: entity.email,
      phoneNumber: entity.phoneNumber,
      clientNationality: entity.clientNationality,
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'name': name,
        'surname': surname,
        'email': email,
        'phone_number': phoneNumber,
        'client_nationality': clientNationality,
      };
}
