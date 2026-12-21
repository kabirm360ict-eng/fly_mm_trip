// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_booking_support_list_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetbookingSupportListModel _$GetbookingSupportListModelFromJson(
  Map<String, dynamic> json,
) => GetbookingSupportListModel(
  success: json['success'] as bool?,
  total: json['total'],
  data: (json['data'] as List<dynamic>?)
      ?.map(
        (e) =>
            GetbookingSupportListDataModel.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$GetbookingSupportListModelToJson(
  GetbookingSupportListModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'total': ?instance.total,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};

GetbookingSupportListDataModel _$GetbookingSupportListDataModelFromJson(
  Map<String, dynamic> json,
) => GetbookingSupportListDataModel(
  id: json['id'],
  bookingId: json['booking_id'],
  pnrCode: json['pnr_code'],
  supportType: json['support_type'],
  status: json['status'],
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  createdBy: json['created_by'],
  closedBy: json['closed_by'],
  ticketNumbers: json['ticket_numbers'],
);

Map<String, dynamic> _$GetbookingSupportListDataModelToJson(
  GetbookingSupportListDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'booking_id': ?instance.bookingId,
  'pnr_code': ?instance.pnrCode,
  'support_type': ?instance.supportType,
  'status': ?instance.status,
  'created_at': ?instance.createdAt?.toIso8601String(),
  'created_by': ?instance.createdBy,
  'closed_by': ?instance.closedBy,
  'ticket_numbers': ?instance.ticketNumbers,
};
