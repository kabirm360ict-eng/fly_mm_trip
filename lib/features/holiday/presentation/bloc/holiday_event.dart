part of 'holiday_bloc.dart';

sealed class HolidayEvent extends Equatable {
  const HolidayEvent();

  @override
  List<Object?> get props => [];
}

class GetTourPackageListEvent extends HolidayEvent {
  final Map<String, dynamic>? queryParams;

  const GetTourPackageListEvent({this.queryParams});

  @override
  List<Object?> get props => [queryParams];
}

class GetHolidayCountryNameEvent extends HolidayEvent {
  final Map<String, dynamic>? queryParams;

  const GetHolidayCountryNameEvent({this.queryParams});

  @override
  List<Object?> get props => [queryParams];
}

class GetSingleTourPackageEvent extends HolidayEvent {
  final dynamic id;

  const GetSingleTourPackageEvent({required this.id});

  @override
  List<Object?> get props => [id];
}

class CreateHolidayBookingEvent extends HolidayEvent {
  final HolidayBookingRequestEntities request;

  const CreateHolidayBookingEvent({required this.request});

  @override
  List<Object?> get props => [request];
}

class GetTourPackageBookingListEvent extends HolidayEvent {
  final Map<String, dynamic>? queryParams;

  const GetTourPackageBookingListEvent({this.queryParams});

  @override
  List<Object?> get props => [queryParams];
}

class GetTourPackageBookingDetailsEvent extends HolidayEvent {
  final dynamic id;

  const GetTourPackageBookingDetailsEvent({required this.id});

  @override
  List<Object?> get props => [id];
}
