// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_flight_booking_list_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetFlightBookingListModel _$GetFlightBookingListModelFromJson(
  Map<String, dynamic> json,
) => GetFlightBookingListModel(
  success: json['success'] as bool?,
  message: json['message'],
  data: (json['data'] as List<dynamic>?)
      ?.map(
        (e) =>
            GetFlightBookingListDataModel.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
  total: json['total'],
);

Map<String, dynamic> _$GetFlightBookingListModelToJson(
  GetFlightBookingListModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
  'total': ?instance.total,
};

GetFlightBookingListDataModel _$GetFlightBookingListDataModelFromJson(
  Map<String, dynamic> json,
) => GetFlightBookingListDataModel(
  bookingId: json['booking_id'],
  bookingRef: json['booking_ref'],
  totalPassenger: json['total_passenger'],
  status: $enumDecodeNullable(
    _$StatusEnumMap,
    json['status'],
    unknownValue: JsonKey.nullForUndefinedEnumValue,
  ),
  payableAmount: json['payable_amount'],
  discount: json['discount'],
  convenienceFee: json['convenience_fee'],
  journeyType: $enumDecodeNullable(
    _$JourneyTypeEnumMap,
    json['journey_type'],
    unknownValue: JsonKey.nullForUndefinedEnumValue,
  ),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  route: json['route'],
  pnrCode: json['pnr_code'],
  due: json['due'],
  invoiceId: json['invoice_id'],
  departureDate: json['departure_date'] == null
      ? null
      : DateTime.parse(json['departure_date'] as String),
);

Map<String, dynamic> _$GetFlightBookingListDataModelToJson(
  GetFlightBookingListDataModel instance,
) => <String, dynamic>{
  'booking_id': ?instance.bookingId,
  'booking_ref': ?instance.bookingRef,
  'total_passenger': ?instance.totalPassenger,
  'status': ?_$StatusEnumMap[instance.status],
  'payable_amount': ?instance.payableAmount,
  'discount': ?instance.discount,
  'convenience_fee': ?instance.convenienceFee,
  'journey_type': ?_$JourneyTypeEnumMap[instance.journeyType],
  'created_at': ?instance.createdAt?.toIso8601String(),
  'route': ?instance.route,
  'pnr_code': ?instance.pnrCode,
  'due': ?instance.due,
  'invoice_id': ?instance.invoiceId,
  'departure_date': ?instance.departureDate?.toIso8601String(),
};

const _$StatusEnumMap = {
  Status.BOOKED: 'BOOKED',
  Status.BOOKING_IN_PROCESS: 'BOOKING IN PROCESS',
  Status.BOOKING_CANCELLED: 'BOOKING CANCELLED',
  Status.CANCELLED: 'CANCELLED',
  Status.PAID: 'PAID',
  Status.ISSUED: 'ISSUED',
  Status.VOIDED: 'VOIDED',
  Status.ON_HOLD: 'ON HOLD',
  Status.TICKET_HOLD: 'TICKET HOLD',
  Status.PENDING: 'PENDING',
  Status.REFUNDED: 'REFUNDED',
  Status.REISSUED: 'REISSUED',
  Status.TICKET_IN_PROCESS: 'TICKET IN PROCESS',
};

const _$JourneyTypeEnumMap = {
  JourneyType.MULTI_CITY: 'MULTI CITY',
  JourneyType.ONE_WAY: 'ONE WAY',
  JourneyType.ROUND_TRIP: 'ROUND TRIP',
};
