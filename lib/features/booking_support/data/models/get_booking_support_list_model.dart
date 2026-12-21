import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/get_booking_support_list_entities.dart';
part 'get_booking_support_list_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class GetbookingSupportListModel {
  final bool? success;
  final dynamic total;
  final List<GetbookingSupportListDataModel>? data;

  const GetbookingSupportListModel({this.success, this.total, this.data});

  factory GetbookingSupportListModel.fromJson(Map<String, dynamic> json) => _$GetbookingSupportListModelFromJson(json);
  Map<String, dynamic> toJson() => _$GetbookingSupportListModelToJson(this);

  GetbookingSupportListEntities toEntities() {
    return GetbookingSupportListEntities(success: success, total: total, data: data?.map((e) => e.toEntities()).toList());
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class GetbookingSupportListDataModel {
  final dynamic id;
  @JsonKey(name: 'booking_id')
  final dynamic bookingId;
  @JsonKey(name: 'pnr_code')
  final dynamic pnrCode;
  @JsonKey(name: 'support_type')
  final dynamic supportType;
  final dynamic status;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'created_by')
  final dynamic createdBy;
  @JsonKey(name: 'closed_by')
  final dynamic closedBy;
  @JsonKey(name: 'ticket_numbers')
  final dynamic ticketNumbers;

  const GetbookingSupportListDataModel({
    this.id,
    this.bookingId,
    this.pnrCode,
    this.supportType,
    this.status,
    this.createdAt,
    this.createdBy,
    this.closedBy,
    this.ticketNumbers,
  });

  factory GetbookingSupportListDataModel.fromJson(Map<String, dynamic> json) => _$GetbookingSupportListDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$GetbookingSupportListDataModelToJson(this);

  GetbookingSupportListDataEntities toEntities() {
    return GetbookingSupportListDataEntities(
      id: id,
      bookingId: bookingId,
      pnrCode: pnrCode,
      supportType: supportType,
      status: status,
      createdAt: createdAt,
      createdBy: createdBy,
      closedBy: closedBy,
      ticketNumbers: ticketNumbers,
    );
  }
}