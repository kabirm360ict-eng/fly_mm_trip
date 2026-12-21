import 'package:fly_mm_trip/features/visa/domain/usecases/visa_application_list_usecase.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:fly_mm_trip/features/visa/domain/entities/visa_country_response_entities.dart';
import 'package:fly_mm_trip/features/visa/domain/usecases/visa_country_usecase.dart';
import '../../domain/entities/create_visa_application_response_entities.dart';
import '../../domain/entities/get_visa_list_response_entities.dart';
import '../../domain/entities/single_visa_response_entities.dart';
import '../../domain/entities/visa_application_details_response_entities.dart';
import '../../domain/entities/visa_application_list_response_entities.dart';
import '../../domain/entities/visa_type_response_entities.dart';
import '../../domain/usecases/visa_application_details_usecase.dart';
import '../../domain/usecases/visa_type_usecase.dart';
import '../../domain/usecases/get_visa_list_usecase.dart';
import '../../domain/usecases/single_visa_usecase.dart';
import '../../domain/usecases/create_visa_application_usecase.dart';

part 'visa_event.dart';
part 'visa_state.dart';

@injectable
class VisaBloc extends Bloc<VisaEvent, VisaState> {
  final VisaCountryUsecase getVisaCountriesUsecase;
  final VisaTypeUsecase getVisaTypesUsecase;
  final GetVisaListUsecase getVisaListUsecase;
  final SingleVisaUsecase getSingleVisaUsecase;
  final CreateVisaApplicationUsecase createVisaApplicationUsecase;
  final GetVisaApplicationListUseCase getVisaApplicationListUseCase;
  final VisaApplicationDetailsUsecase getVisaApplicationDetailsUseCase;

  VisaBloc(
    this.getVisaCountriesUsecase,
    this.getVisaTypesUsecase,
    this.getVisaListUsecase,
    this.getSingleVisaUsecase,
    this.createVisaApplicationUsecase,
    this.getVisaApplicationListUseCase,
    this.getVisaApplicationDetailsUseCase,
  ) : super(VisaInitial()) {
    on<GetVisaCountriesEvent>(_onGetVisaCountries);
    on<GetVisaTypesEvent>(_onGetVisaTypes);
    on<GetVisaListEvent>(_onGetVisaList);
    on<GetSingleVisaEvent>(_onGetSingleVisa);
    on<CreateVisaApplicationEvent>(_onCreateVisaApplication);
    on<VisaApplicationListEvent>(_onGetVisaApplicationList);
    on<VisaApplicationDetailsEvent>(_onGetVisaApplicationDetails);
  }

  Future<void> _onGetVisaCountries(GetVisaCountriesEvent event, Emitter<VisaState> emit) async {
    emit(VisaCountryLoadingState());
    final result = await getVisaCountriesUsecase(skip: event.skip, limit: event.limit);
    result.fold(
      (failure) => emit(VisaCountryFailureState(message: failure.message)),
      (response) => emit(VisaCountrySuccessState(visaCountryResponseEntities: response)),
    );
  }

  Future<void> _onGetVisaTypes(GetVisaTypesEvent event, Emitter<VisaState> emit) async {
    emit(VisaTypeLoadingState());
    final result = await getVisaTypesUsecase();
    result.fold(
      (failure) => emit(VisaTypeFailureState(message: failure.message)),
      (response) => emit(VisaTypeSuccessState(visaTypeResponseEntities: response)),
    );
  }

  Future<void> _onGetVisaList(GetVisaListEvent event, Emitter<VisaState> emit) async {
    emit(VisaListLoadingState());
    final result = await getVisaListUsecase(countryId: event.countryId, visaType: event.visaType);
    result.fold(
      (failure) => emit(VisaListFailureState(message: failure.message)),
      (response) => emit(VisaListSuccessState(getVisaListResponseEntities: response)),
    );
  }

  Future<void> _onGetSingleVisa(GetSingleVisaEvent event, Emitter<VisaState> emit) async {
    emit(SingleVisaLoadingState());
    final result = await getSingleVisaUsecase(id: event.id);
    result.fold(
      (failure) => emit(SingleVisaFailureState(message: failure.message)),
      (response) => emit(SingleVisaSuccessState(singleVisaResponseEntities: response)),
    );
  }

  Future<void> _onCreateVisaApplication(CreateVisaApplicationEvent event, Emitter<VisaState> emit) async {
    emit(CreateVisaApplicationLoadingState());
    final result = await createVisaApplicationUsecase(body: event.body, files: event.files);
    result.fold(
      (failure) => emit(CreateVisaApplicationFailureState(message: failure.message)),
      (response) => emit(CreateVisaApplicationSuccessState(createVisaApplicationResponseEntities: response)),
    );
  }

  Future<void> _onGetVisaApplicationList(VisaApplicationListEvent event, Emitter<VisaState> emit) async {
    emit(VisaApplicationListLoadingState());
    final result = await getVisaApplicationListUseCase();
    result.fold(
      (failure) => emit(VisaApplicationListFailureState(message: failure.message)),
      (response) => emit(VisaApplicationListSuccessState(visaApplicationListResponseEntities: response)),
    );
  }

  Future<void> _onGetVisaApplicationDetails(VisaApplicationDetailsEvent event, Emitter<VisaState> emit) async {
    emit(VisaApplicationDetailsLoadingState());
    final result = await getVisaApplicationDetailsUseCase(id: event.id);
    result.fold(
      (failure) => emit(VisaApplicationDetailsFailureState(message: failure.message)),
      (response) => emit(VisaApplicationDetailsSuccessState(visaApplicationDetailsResponseEntities: response)),
    );
  }
}
