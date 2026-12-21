import 'package:equatable/equatable.dart';

class GetbookingSupportListEntities extends Equatable {
  final bool? success;
  final dynamic total;
  final List<GetbookingSupportListDataEntities>? data;

  const GetbookingSupportListEntities({this.success, this.total, this.data});

  @override
  List<Object?> get props => [success, total, data];
}

class GetbookingSupportListDataEntities extends Equatable {
  final dynamic id;
  final dynamic bookingId;
  final dynamic pnrCode;
  final dynamic supportType;
  final dynamic status;
  final DateTime? createdAt;
  final dynamic createdBy;
  final dynamic closedBy;
  final dynamic ticketNumbers;

  const GetbookingSupportListDataEntities({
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

  @override
  List<Object?> get props => [id, bookingId, pnrCode, supportType, status, createdAt, createdBy, closedBy, ticketNumbers];
}
