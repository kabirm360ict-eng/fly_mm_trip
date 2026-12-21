import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/holiday_booking_request_entities.dart';
import '../../domain/entities/holiday_booking_response_entities.dart';
import '../../domain/entities/holiday_country_name_entities.dart';
import '../../domain/entities/list_of_tour_package_entities.dart';
import '../../domain/entities/single_tour_package_entities.dart';
import '../../domain/entities/tour_package_booking_details_response_entities.dart';
import '../../domain/entities/tour_package_booking_list_response_entities.dart';
import '../../domain/usecases/holiday_booking_usecases.dart';
import '../../domain/usecases/holiday_country_name_usecases.dart';
import '../../domain/usecases/list_of_package_usecases.dart';
import '../../domain/usecases/single_tour_package_usecases.dart';
import '../../domain/usecases/tour_package_booking_details_usecase.dart';
import '../../domain/usecases/tour_package_booking_list_usecase.dart';

part 'holiday_event.dart';
part 'holiday_state.dart';

@injectable
class HolidayBloc extends Bloc<HolidayEvent, HolidayState> {
  final ListOfPackageUsecases _listOfPackageUsecases;
  final HolidayCountryNameUsecases _holidayCountryNameUsecases;
  final SingleTourPackageUsecases _singleTourPackageUsecases;
  final HolidayBookingUsecases _holidayBookingUsecases;
  final GetTourPackageBookingListUseCase _tourPackageBookingListUsecase;
  final TourPackageBookingDetailsUsecase _tourPackageBookingDetailsUseCase;

  HolidayBloc(
    this._listOfPackageUsecases,
    this._holidayCountryNameUsecases,
    this._singleTourPackageUsecases,
    this._holidayBookingUsecases,
    this._tourPackageBookingListUsecase,
    this._tourPackageBookingDetailsUseCase,
  ) : super(HolidayInitialState()) {
    on<GetTourPackageListEvent>(_onGetTourPackageList);
    on<GetHolidayCountryNameEvent>(_onGetHolidayCountryName);
    on<GetSingleTourPackageEvent>(_onGetSingleTourPackage);
    on<CreateHolidayBookingEvent>(_onCreateHolidayBooking);
    on<GetTourPackageBookingListEvent>(_onGetTourPackageBookingList);
    on<GetTourPackageBookingDetailsEvent>(_onGetTourPackageBookingDetails);
  }

  Future<void> _onGetTourPackageList(GetTourPackageListEvent event, Emitter<HolidayState> emit) async {
    emit(TourPackageListLoadingState());
    final result = await _listOfPackageUsecases(queryParams: event.queryParams);
    result.fold(
      (failure) => emit(TourPackageListFailureState(message: failure.message)),
      (data) => emit(TourPackageListSuccessState(tourPackageEntities: data)),
    );
  }

  Future<void> _onGetHolidayCountryName(GetHolidayCountryNameEvent event, Emitter<HolidayState> emit) async {
    emit(HolidayCountryNameLoadingState());
    final result = await _holidayCountryNameUsecases(queryParams: event.queryParams);
    result.fold(
      (failure) => emit(HolidayCountryNameFailureState(message: failure.message)),
      (data) => emit(HolidayCountryNameSuccessState(countryNameEntities: data)),
    );
  }

  Future<void> _onGetSingleTourPackage(GetSingleTourPackageEvent event, Emitter<HolidayState> emit) async {
    emit(SingleTourPackageLoadingState());
    final result = await _singleTourPackageUsecases(id: event.id);
    result.fold(
      (failure) => emit(SingleTourPackageFailureState(message: failure.message)),
      (data) => emit(SingleTourPackageSuccessState(singleTourPackageEntities: data)),
    );
  }

  Future<void> _onCreateHolidayBooking(CreateHolidayBookingEvent event, Emitter<HolidayState> emit) async {
    emit(HolidayBookingLoadingState());
    final result = await _holidayBookingUsecases(request: event.request);
    result.fold((failure) => emit(HolidayBookingFailureState(message: failure.message)), (data) => emit(HolidayBookingSuccessState(response: data)));
  }

  Future<void> _onGetTourPackageBookingList(GetTourPackageBookingListEvent event, Emitter<HolidayState> emit) async {
    emit(TourPackageBookingListLoadingState());
    final result = await _tourPackageBookingListUsecase(queryParams: event.queryParams);
    result.fold(
      (failure) => emit(TourPackageBookingListFailureState(message: failure.message)),
      (data) => emit(TourPackageBookingListSuccessState(response: data)),
    );
  }

  Future<void> _onGetTourPackageBookingDetails(GetTourPackageBookingDetailsEvent event, Emitter<HolidayState> emit) async {
    emit(TourPackageBookingDetailsLoadingState());
    final result = await _tourPackageBookingDetailsUseCase(id: event.id);
    result.fold(
      (failure) => emit(TourPackageBookingDetailsFailureState(message: failure.message)),
      (data) => emit(TourPackageBookingDetailsSuccessState(response: data)),
    );
  }
}
