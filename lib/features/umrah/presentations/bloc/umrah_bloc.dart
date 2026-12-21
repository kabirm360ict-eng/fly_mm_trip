import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/book_umrah_package_request_entities.dart';
import '../../domain/entities/book_umrah_package_response_entities.dart';
import '../../domain/entities/get_umrah_package_response_entities.dart';
import '../../domain/entities/umrah_booking_details_response_entities.dart';
import '../../domain/entities/umrah_booking_list_response_entities.dart';
import '../../domain/entities/umrah_package_details_response_entities.dart';
import '../../domain/usecase/book_umrah_package_usecase.dart';
import '../../domain/usecase/search_umrah_package_usecase.dart';
import '../../domain/usecase/umrah_booking_details_usecase.dart';
import '../../domain/usecase/umrah_booking_list_usecase.dart';
import '../../domain/usecase/umrah_package_details_usecase.dart';

part 'umrah_event.dart';
part 'umrah_state.dart';

@injectable
class UmrahBloc extends Bloc<UmrahEvent, UmrahState> {
  final SearchUmrahPackageUsecase _searchUmrahPackageUsecase;
  final UmrahPackageDetailsUsecase _umrahPackageDetailsUsecase;
  final BookUmrahPackageUsecase _bookUmrahPackageUsecase;
  final UmrahBookingListUsecase _umrahBookingListUsecase;
  final UmrahBookingDetailsUsecase _umrahBookingDetailsUsecase;

  UmrahBloc(
    this._searchUmrahPackageUsecase,
    this._umrahPackageDetailsUsecase,
    this._bookUmrahPackageUsecase,
    this._umrahBookingListUsecase,
    this._umrahBookingDetailsUsecase,
  ) : super(UmrahInitialState()) {
    on<SearchUmrahPackageEvent>(_onSearchUmrahPackage);
    on<GetUmrahPackageDetailsEvent>(_onGetUmrahPackageDetails);
    on<BookUmrahPackageEvent>(_onBookUmrahPackage);
    on<GetUmrahBookingListEvent>(_onGetUmrahBookingList);
    on<GetUmrahBookingDetailsEvent>(_onGetUmrahBookingDetails);
  }

  // for umrah packages
  Future<void> _onSearchUmrahPackage(SearchUmrahPackageEvent event, Emitter<UmrahState> emit) async {
    emit(UmrahPackageLoadingState());
    final result = await _searchUmrahPackageUsecase(queryParams: event.queryParams);
    result.fold(
      (failure) => emit(UmrahPackageFailureState(message: failure.message)),
      (data) => emit(UmrahPackageSuccessState(umrahPackageEntities: data)),
    );
  }

  // for umrah package details
  Future<void> _onGetUmrahPackageDetails(GetUmrahPackageDetailsEvent event, Emitter<UmrahState> emit) async {
    emit(UmrahPackageDetailsLoadingState());
    final result = await _umrahPackageDetailsUsecase(event.slug);
    result.fold(
      (failure) => emit(UmrahPackageDetailsFailureState(message: failure.message)),
      (data) => emit(UmrahPackageDetailsSuccessState(umrahPackageDetailsEntities: data)),
    );
  }

  // for book umrah package
  Future<void> _onBookUmrahPackage(BookUmrahPackageEvent event, Emitter<UmrahState> emit) async {
    emit(BookUmrahPackageLoadingState());
    final result = await _bookUmrahPackageUsecase(event.params);
    result.fold(
      (failure) => emit(BookUmrahPackageFailureState(message: failure.message)),
      (data) => emit(BookUmrahPackageSuccessState(response: data)),
    );
  }

  // for umrah booking list
  Future<void> _onGetUmrahBookingList(GetUmrahBookingListEvent event, Emitter<UmrahState> emit) async {
    emit(UmrahBookingListLoadingState());
    final result = await _umrahBookingListUsecase();
    result.fold(
      (failure) => emit(UmrahBookingListFailureState(message: failure.message)),
      (data) => emit(UmrahBookingListSuccessState(umrahBookingListEntities: data)),
    );
  }

  // for umrah booking details
  Future<void> _onGetUmrahBookingDetails(GetUmrahBookingDetailsEvent event, Emitter<UmrahState> emit) async {
    emit(UmrahBookingDetailsLoadingState());
    final result = await _umrahBookingDetailsUsecase(event.id);
    result.fold(
      (failure) => emit(UmrahBookingDetailsFailureState(message: failure.message)),
      (data) => emit(UmrahBookingDetailsSuccessState(umrahBookingDetailsEntities: data)),
    );
  }
}
