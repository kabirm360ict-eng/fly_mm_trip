// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../../features/auth/data/data_source/auth_remote_data_source.dart'
    as _i182;
import '../../features/auth/data/repositories_impl/auth_repositories_impl.dart'
    as _i838;
import '../../features/auth/domain/repositories/auth_repositories.dart'
    as _i962;
import '../../features/auth/domain/usecases/change_password_usecase.dart'
    as _i788;
import '../../features/auth/domain/usecases/forgot_password_usecase.dart'
    as _i560;
import '../../features/auth/domain/usecases/match_otp_usecase.dart' as _i563;
import '../../features/auth/domain/usecases/sign_in_usecase.dart' as _i259;
import '../../features/auth/domain/usecases/sign_up_usecase.dart' as _i860;
import '../../features/auth/domain/usecases/verify_otp_usecase.dart' as _i503;
import '../../features/auth/presentation/bloc/auth_bloc.dart' as _i797;
import '../../features/booking_support/data/data_source/booking_support_remote_datasource.dart'
    as _i580;
import '../../features/booking_support/data/repositories_impl/booking_support_repositories_impl.dart'
    as _i340;
import '../../features/booking_support/domain/repositories/booking_support_repositories.dart'
    as _i1022;
import '../../features/booking_support/domain/usecases/create_support_booking_usecase.dart'
    as _i108;
import '../../features/booking_support/domain/usecases/get_booking_support_details_usecase.dart'
    as _i997;
import '../../features/booking_support/domain/usecases/get_booking_support_list_usecase.dart'
    as _i17;
import '../../features/booking_support/domain/usecases/send_message_usecase.dart'
    as _i44;
import '../../features/booking_support/presentation/bloc/booking_support_bloc.dart'
    as _i712;
import '../../features/booking_support/presentation/bloc/booking_support_details_bloc.dart'
    as _i217;
import '../../features/booking_support/presentation/bloc/create_support_booking_bloc.dart'
    as _i364;
import '../../features/booking_support/presentation/bloc/send_message_bloc.dart'
    as _i34;
import '../../features/flight/data/data_source/remote_data_source/flight_remote_data_source.dart'
    as _i62;
import '../../features/flight/data/repositories_impl/flight_repositories_impl.dart'
    as _i195;
import '../../features/flight/domain/repositories/flight_repositories.dart'
    as _i717;
import '../../features/flight/domain/usecases/airlines_usecase.dart' as _i104;
import '../../features/flight/domain/usecases/airport_usecase.dart' as _i78;
import '../../features/flight/domain/usecases/dream_destination_usecase.dart'
    as _i666;
import '../../features/flight/domain/usecases/flight_booking_usecase.dart'
    as _i228;
import '../../features/flight/domain/usecases/get_country_usecase.dart'
    as _i104;
import '../../features/flight/domain/usecases/get_fare_rules_usecase.dart'
    as _i537;
import '../../features/flight/domain/usecases/revalidate_flight_usecase.dart'
    as _i399;
import '../../features/flight/domain/usecases/search_flight_usecase.dart'
    as _i797;
import '../../features/flight/domain/usecases/single_dream_destination_usecase.dart'
    as _i476;
import '../../features/flight/presentation/bloc/airlines/airlines_bloc.dart'
    as _i101;
import '../../features/flight/presentation/bloc/airport/airport_bloc.dart'
    as _i531;
import '../../features/flight/presentation/bloc/dream_destination/dream_destination_bloc.dart'
    as _i808;
import '../../features/flight/presentation/bloc/fare_rules/fare_rules_bloc.dart'
    as _i767;
import '../../features/flight/presentation/bloc/flight_booking/flight_booking_bloc.dart'
    as _i927;
import '../../features/flight/presentation/bloc/flight_revalidate/flight_revalidate_bloc.dart'
    as _i1007;
import '../../features/flight/presentation/bloc/flight_search/flight_search_bloc.dart'
    as _i391;
import '../../features/flight/presentation/bloc/get_country/get_country_bloc.dart'
    as _i767;
import '../../features/flight/presentation/bloc/single_dream_destination/single_dream_destination_bloc.dart'
    as _i356;
import '../../features/flight_booking_history/data/data_source/flight_booking_history_remote_data_source.dart'
    as _i506;
import '../../features/flight_booking_history/data/repositories_impl/cancel_booking_repository_impl.dart'
    as _i719;
import '../../features/flight_booking_history/data/repositories_impl/get_flight_booking_list_repository_impl.dart'
    as _i704;
import '../../features/flight_booking_history/data/repositories_impl/get_single_flight_booking_repository_impl.dart'
    as _i393;
import '../../features/flight_booking_history/domain/repositories/cancel_booking_repository.dart'
    as _i542;
import '../../features/flight_booking_history/domain/repositories/get_flight_booking_list_repository.dart'
    as _i1051;
import '../../features/flight_booking_history/domain/repositories/get_single_flight_booking_repository.dart'
    as _i295;
import '../../features/flight_booking_history/domain/usecase/cancel_booking_usecase.dart'
    as _i322;
import '../../features/flight_booking_history/domain/usecase/get_flight_booking_list_usecase.dart'
    as _i146;
import '../../features/flight_booking_history/domain/usecase/get_single_flight_booking_usecase.dart'
    as _i20;
import '../../features/flight_booking_history/presentation/bloc/cancel_booking/cancel_booking_bloc.dart'
    as _i389;
import '../../features/flight_booking_history/presentation/bloc/flight_booking_list_bloc.dart'
    as _i922;
import '../../features/flight_booking_history/presentation/bloc/single_flight_booking_bloc.dart'
    as _i1073;
import '../../features/holiday/data/data_source/holiday_remote_data_soureces.dart'
    as _i864;
import '../../features/holiday/data/repositories_impl/holiday_repositories_impl.dart'
    as _i1036;
import '../../features/holiday/domain/repositories/holiday_repositories.dart'
    as _i540;
import '../../features/holiday/domain/usecases/holiday_booking_usecases.dart'
    as _i45;
import '../../features/holiday/domain/usecases/holiday_country_name_usecases.dart'
    as _i206;
import '../../features/holiday/domain/usecases/list_of_package_usecases.dart'
    as _i682;
import '../../features/holiday/domain/usecases/single_tour_package_usecases.dart'
    as _i308;
import '../../features/holiday/domain/usecases/tour_package_booking_details_usecase.dart'
    as _i1049;
import '../../features/holiday/domain/usecases/tour_package_booking_list_usecase.dart'
    as _i881;
import '../../features/holiday/presentation/bloc/holiday_bloc.dart' as _i851;
import '../../features/home/data/data_source/home_remote_data_source.dart'
    as _i283;
import '../../features/home/data/repositories_impl/home_repositories_impl.dart'
    as _i650;
import '../../features/home/domain/repositories/home_repositories.dart'
    as _i688;
import '../../features/home/domain/usecases/article_details_usecase.dart'
    as _i762;
import '../../features/home/domain/usecases/delete_review_usecase.dart'
    as _i308;
import '../../features/home/domain/usecases/gallery_usecase.dart' as _i742;
import '../../features/home/domain/usecases/get_articles_usecase.dart' as _i220;
import '../../features/home/domain/usecases/get_my_reviews_usecase.dart'
    as _i41;
import '../../features/home/domain/usecases/get_offer_usecase.dart' as _i253;
import '../../features/home/domain/usecases/get_review_usecase.dart' as _i478;
import '../../features/home/domain/usecases/get_special_offer_usecase.dart'
    as _i245;
import '../../features/home/domain/usecases/special_offer_details_usecase.dart'
    as _i826;
import '../../features/home/presentation/bloc/article/article_bloc.dart'
    as _i264;
import '../../features/home/presentation/bloc/delete_review/delete_review_bloc.dart'
    as _i148;
import '../../features/home/presentation/bloc/gallery/gallery_bloc.dart'
    as _i760;
import '../../features/home/presentation/bloc/my_review/my_review_bloc.dart'
    as _i65;
import '../../features/home/presentation/bloc/offer/offer_bloc.dart' as _i160;
import '../../features/home/presentation/bloc/review/review_bloc.dart' as _i552;
import '../../features/home/presentation/bloc/special_offer/special_offer_bloc.dart'
    as _i641;
import '../../features/hotel/data/data_source/remote_data_source/hotel_remote_data_source.dart'
    as _i878;
import '../../features/hotel/data/repositories_impl/hotel_repositories_impl.dart'
    as _i798;
import '../../features/hotel/domain/repositories/hotel_repositories.dart'
    as _i371;
import '../../features/hotel/domain/usecases/create_hotel_booking_usecase.dart'
    as _i203;
import '../../features/hotel/domain/usecases/get_hotel_location_usecase.dart'
    as _i948;
import '../../features/hotel/domain/usecases/get_hotel_recheck_usecase.dart'
    as _i996;
import '../../features/hotel/domain/usecases/get_hotel_rooms_usecase.dart'
    as _i225;
import '../../features/hotel/domain/usecases/hotel_search_usecase.dart'
    as _i880;
import '../../features/hotel/presentation/bloc/hotel_booking/hotel_booking_bloc.dart'
    as _i521;
import '../../features/hotel/presentation/bloc/hotel_location/hotel_location_bloc.dart'
    as _i80;
import '../../features/hotel/presentation/bloc/hotel_recheck/hotel_recheck_bloc.dart'
    as _i234;
import '../../features/hotel/presentation/bloc/hotel_rooms/hotel_rooms_bloc.dart'
    as _i906;
import '../../features/hotel/presentation/bloc/hotel_search/hotel_search_bloc.dart'
    as _i554;
import '../../features/invoice/data/invoice_remote_datasource/invoice_remotedata_source.dart'
    as _i560;
import '../../features/invoice/data/repositories_impl/invoice_repositories_impl.dart'
    as _i562;
import '../../features/invoice/domain/repositories/invoice_repository.dart'
    as _i339;
import '../../features/invoice/domain/usecase/invoice_usecases.dart' as _i471;
import '../../features/invoice/presentation/bloc/invoice_bloc.dart' as _i269;
import '../../features/manual_bank_transfer/data/data_sources/manual_bank_transfer_remote_datasource.dart'
    as _i1054;
import '../../features/manual_bank_transfer/data/repositories_impl/manual_bank_transfer_repository_impl.dart'
    as _i14;
import '../../features/manual_bank_transfer/domain/repositories/manual_bank_transfer_repository.dart'
    as _i1045;
import '../../features/manual_bank_transfer/domain/usecases/get_bank_details_usecase.dart'
    as _i107;
import '../../features/manual_bank_transfer/domain/usecases/get_manual_bank_transfer_list_usecase.dart'
    as _i806;
import '../../features/manual_bank_transfer/domain/usecases/submit_manual_bank_transfer_usecase.dart'
    as _i229;
import '../../features/manual_bank_transfer/presentation/bloc/manual_bank_transfer_bloc.dart'
    as _i870;
import '../../features/money_receipt/data/data_source/money_receipt_remote_datasource.dart'
    as _i213;
import '../../features/money_receipt/data/repositories_impl/money_receipt_repositories_impl.dart'
    as _i404;
import '../../features/money_receipt/domain/repositories/money_receipt_repositories.dart'
    as _i740;
import '../../features/money_receipt/domain/usecases/get_money_receipt_usecase.dart'
    as _i969;
import '../../features/money_receipt/presentation/bloc/money_receipt_bloc.dart'
    as _i547;
import '../../features/payment/data/data_source/payment_remote_datasource.dart'
    as _i333;
import '../../features/payment/data/repositories_impl/payment_repositories_impl.dart'
    as _i501;
import '../../features/payment/domain/repositories/payment_repositories.dart'
    as _i689;
import '../../features/payment/domain/usecases/ssl_payment_usecase.dart'
    as _i297;
import '../../features/payment/presentation/bloc/payment_bloc.dart' as _i206;
import '../../features/profile/data/data_source/profile_remote_datasource.dart'
    as _i148;
import '../../features/profile/data/repositories_impl/profile_repositories_impl.dart'
    as _i617;
import '../../features/profile/domain/repositories/profile_repositories.dart'
    as _i367;
import '../../features/profile/domain/usecases/change_password_usecase.dart'
    as _i550;
import '../../features/profile/domain/usecases/get_profile_usecases.dart'
    as _i950;
import '../../features/profile/domain/usecases/update_profile_usecases.dart'
    as _i286;
import '../../features/profile/presentation/bloc/profile_bloc.dart' as _i469;
import '../../features/traveler/data/data_source/traveler_remote_data_source.dart'
    as _i548;
import '../../features/traveler/data/repositories_impl/traveler_repositories_impl.dart'
    as _i98;
import '../../features/traveler/domain/repositories/traveler_repositories.dart'
    as _i915;
import '../../features/traveler/domain/usecases/create_traveler_usecase.dart'
    as _i28;
import '../../features/traveler/domain/usecases/delete_traveler_usecase.dart'
    as _i1034;
import '../../features/traveler/domain/usecases/get_travelers_usecase.dart'
    as _i167;
import '../../features/traveler/domain/usecases/update_traveler_usecase.dart'
    as _i38;
import '../../features/traveler/presentation/bloc/create_traveler/create_traveler_bloc.dart'
    as _i668;
import '../../features/traveler/presentation/bloc/delete_traveler/delete_traveler_bloc.dart'
    as _i171;
import '../../features/traveler/presentation/bloc/get_travelers/get_travelers_bloc.dart'
    as _i837;
import '../../features/traveler/presentation/bloc/update_traveler/update_traveler_bloc.dart'
    as _i381;
import '../../features/umrah/data/data_source/umrah_remote_data_source.dart'
    as _i766;
import '../../features/umrah/data/repositories_impl/umrah_repositories_impl.dart'
    as _i802;
import '../../features/umrah/domain/repositories/umrah_repositories.dart'
    as _i533;
import '../../features/umrah/domain/usecase/book_umrah_package_usecase.dart'
    as _i207;
import '../../features/umrah/domain/usecase/search_umrah_package_usecase.dart'
    as _i829;
import '../../features/umrah/domain/usecase/umrah_booking_details_usecase.dart'
    as _i383;
import '../../features/umrah/domain/usecase/umrah_booking_list_usecase.dart'
    as _i463;
import '../../features/umrah/domain/usecase/umrah_package_details_usecase.dart'
    as _i29;
import '../../features/umrah/presentations/bloc/umrah_bloc.dart' as _i884;
import '../../features/update/presentation/bloc/version_bloc.dart' as _i704;
import '../../features/visa/data/data_source/visa_remote_data_source.dart'
    as _i352;
import '../../features/visa/data/repositories_impl/visa_respositories_impl.dart'
    as _i148;
import '../../features/visa/domain/repositories/visa_repositories.dart'
    as _i362;
import '../../features/visa/domain/usecases/create_visa_application_usecase.dart'
    as _i643;
import '../../features/visa/domain/usecases/get_city_usecase.dart' as _i1024;
import '../../features/visa/domain/usecases/get_visa_list_usecase.dart' as _i70;
import '../../features/visa/domain/usecases/single_visa_usecase.dart' as _i359;
import '../../features/visa/domain/usecases/visa_application_details_usecase.dart'
    as _i115;
import '../../features/visa/domain/usecases/visa_application_list_usecase.dart'
    as _i268;
import '../../features/visa/domain/usecases/visa_country_usecase.dart' as _i508;
import '../../features/visa/domain/usecases/visa_type_usecase.dart' as _i108;
import '../../features/visa/presentation/bloc/get_city/get_city_bloc.dart'
    as _i241;
import '../../features/visa/presentation/bloc/visa_bloc.dart' as _i603;
import '../local_db/auth_db.dart' as _i292;
import '../network/api_client.dart' as _i557;
import 'register_module.dart' as _i291;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.factory<_i704.VersionBloc>(() => _i704.VersionBloc());
    gh.lazySingleton<_i361.Dio>(() => registerModule.dio);
    gh.lazySingleton<_i292.AuthLocalDB>(() => _i292.AuthLocalDB());
    gh.lazySingleton<_i557.ApiClient>(() => _i557.ApiClient(gh<_i361.Dio>()));
    gh.lazySingleton<_i182.AuthRemoteDataSource>(
      () => _i182.AuthRemoteDataSource(
        gh<_i557.ApiClient>(),
        gh<_i292.AuthLocalDB>(),
      ),
    );
    gh.lazySingleton<_i580.BookingSupportRemoteDataSource>(
      () => _i580.BookingSupportRemoteDataSource(
        gh<_i557.ApiClient>(),
        gh<_i292.AuthLocalDB>(),
      ),
    );
    gh.lazySingleton<_i864.HolidayRemoteDataSource>(
      () => _i864.HolidayRemoteDataSource(
        gh<_i557.ApiClient>(),
        gh<_i292.AuthLocalDB>(),
      ),
    );
    gh.lazySingleton<_i283.HomeRemoteDataSource>(
      () => _i283.HomeRemoteDataSource(
        gh<_i557.ApiClient>(),
        gh<_i292.AuthLocalDB>(),
      ),
    );
    gh.lazySingleton<_i560.InvoiceRemoteDataSource>(
      () => _i560.InvoiceRemoteDataSource(
        gh<_i557.ApiClient>(),
        gh<_i292.AuthLocalDB>(),
      ),
    );
    gh.lazySingleton<_i1054.ManualBankTransferRemoteDataSource>(
      () => _i1054.ManualBankTransferRemoteDataSource(
        gh<_i557.ApiClient>(),
        gh<_i292.AuthLocalDB>(),
      ),
    );
    gh.lazySingleton<_i213.MoneyReceiptRemoteDataSource>(
      () => _i213.MoneyReceiptRemoteDataSource(
        gh<_i557.ApiClient>(),
        gh<_i292.AuthLocalDB>(),
      ),
    );
    gh.lazySingleton<_i333.PaymentRemoteDataSource>(
      () => _i333.PaymentRemoteDataSource(
        gh<_i557.ApiClient>(),
        gh<_i292.AuthLocalDB>(),
      ),
    );
    gh.lazySingleton<_i148.ProfileRemoteDataSource>(
      () => _i148.ProfileRemoteDataSource(
        gh<_i557.ApiClient>(),
        gh<_i292.AuthLocalDB>(),
      ),
    );
    gh.lazySingleton<_i766.UmrahRemoteDataSource>(
      () => _i766.UmrahRemoteDataSource(
        gh<_i557.ApiClient>(),
        gh<_i292.AuthLocalDB>(),
      ),
    );
    gh.lazySingleton<_i688.HomeRepositories>(
      () => _i650.HomeRepositoriesImpl(gh<_i283.HomeRemoteDataSource>()),
    );
    gh.factory<_i220.GetArticlesUsecase>(
      () => _i220.GetArticlesUsecase(gh<_i688.HomeRepositories>()),
    );
    gh.lazySingleton<_i1045.ManualBankTransferRepository>(
      () => _i14.ManualBankTransferRepositoryImpl(
        gh<_i1054.ManualBankTransferRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i339.InvoiceRepository>(
      () => _i562.InvoiceRepositoryImpl(
        invoiceRemoteDataSource: gh<_i560.InvoiceRemoteDataSource>(),
      ),
    );
    gh.factory<_i471.InvoiceUseCases>(
      () => _i471.InvoiceUseCases(
        invoiceRepository: gh<_i339.InvoiceRepository>(),
      ),
    );
    gh.factory<_i229.SubmitManualBankTransferUsecase>(
      () => _i229.SubmitManualBankTransferUsecase(
        repository: gh<_i1045.ManualBankTransferRepository>(),
      ),
    );
    gh.lazySingleton<_i806.GetManualBankTransferListUsecase>(
      () => _i806.GetManualBankTransferListUsecase(
        repository: gh<_i1045.ManualBankTransferRepository>(),
      ),
    );
    gh.lazySingleton<_i533.UmrahRepositories>(
      () => _i802.UmrahRepositoriesImpl(gh<_i766.UmrahRemoteDataSource>()),
    );
    gh.lazySingleton<_i740.MoneyReceiptRepositories>(
      () => _i404.MoneyReceiptRepositoriesImpl(
        gh<_i213.MoneyReceiptRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i962.AuthRepositories>(
      () => _i838.AuthRepositoriesImpl(
        gh<_i182.AuthRemoteDataSource>(),
        gh<_i292.AuthLocalDB>(),
      ),
    );
    gh.lazySingleton<_i367.ProfileRepositories>(
      () => _i617.ProfileRepositoriesImpl(gh<_i148.ProfileRemoteDataSource>()),
    );
    gh.lazySingleton<_i540.HolidayRepositories>(
      () => _i1036.HolidayRepositoriesImpl(gh<_i864.HolidayRemoteDataSource>()),
    );
    gh.factory<_i762.ArticleDetailsUsecase>(
      () => _i762.ArticleDetailsUsecase(gh<_i688.HomeRepositories>()),
    );
    gh.lazySingleton<_i689.PaymentRepositories>(
      () => _i501.PaymentRepositoriesImpl(gh<_i333.PaymentRemoteDataSource>()),
    );
    gh.lazySingleton<_i950.GetProfileUseCase>(
      () => _i950.GetProfileUseCase(gh<_i367.ProfileRepositories>()),
    );
    gh.lazySingleton<_i286.UpdateProfileUseCase>(
      () => _i286.UpdateProfileUseCase(gh<_i367.ProfileRepositories>()),
    );
    gh.lazySingleton<_i107.GetBankDetailsUsecase>(
      () => _i107.GetBankDetailsUsecase(
        gh<_i1045.ManualBankTransferRepository>(),
      ),
    );
    gh.lazySingleton<_i788.ChangePasswordUsecase>(
      () => _i788.ChangePasswordUsecase(gh<_i962.AuthRepositories>()),
    );
    gh.lazySingleton<_i560.ForgotPasswordUsecase>(
      () => _i560.ForgotPasswordUsecase(gh<_i962.AuthRepositories>()),
    );
    gh.lazySingleton<_i563.MatchOtpUsecase>(
      () => _i563.MatchOtpUsecase(gh<_i962.AuthRepositories>()),
    );
    gh.lazySingleton<_i860.SignUpUsecase>(
      () => _i860.SignUpUsecase(gh<_i962.AuthRepositories>()),
    );
    gh.lazySingleton<_i503.VerifyOtpUsecase>(
      () => _i503.VerifyOtpUsecase(gh<_i962.AuthRepositories>()),
    );
    gh.factory<_i383.UmrahBookingDetailsUsecase>(
      () => _i383.UmrahBookingDetailsUsecase(gh<_i533.UmrahRepositories>()),
    );
    gh.factory<_i463.UmrahBookingListUsecase>(
      () => _i463.UmrahBookingListUsecase(gh<_i533.UmrahRepositories>()),
    );
    gh.factory<_i29.UmrahPackageDetailsUsecase>(
      () => _i29.UmrahPackageDetailsUsecase(gh<_i533.UmrahRepositories>()),
    );
    gh.lazySingleton<_i1022.BookingSupportRepositories>(
      () => _i340.BookingSupportRepositoriesImpl(
        gh<_i580.BookingSupportRemoteDataSource>(),
      ),
    );
    gh.factory<_i269.InvoiceBloc>(
      () => _i269.InvoiceBloc(gh<_i471.InvoiceUseCases>()),
    );
    gh.lazySingleton<_i62.FlightRemoteDataSource>(
      () => _i62.FlightRemoteDataSource(gh<_i557.ApiClient>()),
    );
    gh.lazySingleton<_i506.FlightBookingHistoryRemoteDataSource>(
      () => _i506.FlightBookingHistoryRemoteDataSource(gh<_i557.ApiClient>()),
    );
    gh.lazySingleton<_i878.HotelRemoteDataSource>(
      () => _i878.HotelRemoteDataSource(gh<_i557.ApiClient>()),
    );
    gh.lazySingleton<_i548.TravelerRemoteDataSource>(
      () => _i548.TravelerRemoteDataSource(gh<_i557.ApiClient>()),
    );
    gh.lazySingleton<_i352.VisaRemoteDataSource>(
      () => _i352.VisaRemoteDataSource(gh<_i557.ApiClient>()),
    );
    gh.factory<_i45.HolidayBookingUsecases>(
      () => _i45.HolidayBookingUsecases(gh<_i540.HolidayRepositories>()),
    );
    gh.factory<_i206.HolidayCountryNameUsecases>(
      () => _i206.HolidayCountryNameUsecases(gh<_i540.HolidayRepositories>()),
    );
    gh.factory<_i682.ListOfPackageUsecases>(
      () => _i682.ListOfPackageUsecases(gh<_i540.HolidayRepositories>()),
    );
    gh.factory<_i308.SingleTourPackageUsecases>(
      () => _i308.SingleTourPackageUsecases(gh<_i540.HolidayRepositories>()),
    );
    gh.factory<_i1049.TourPackageBookingDetailsUsecase>(
      () => _i1049.TourPackageBookingDetailsUsecase(
        gh<_i540.HolidayRepositories>(),
      ),
    );
    gh.factory<_i41.GetMyReviewsUseCase>(
      () => _i41.GetMyReviewsUseCase(gh<_i688.HomeRepositories>()),
    );
    gh.factory<_i826.SpecialOfferDetailsUsecase>(
      () => _i826.SpecialOfferDetailsUsecase(gh<_i688.HomeRepositories>()),
    );
    gh.factory<_i308.DeleteReviewUsecase>(
      () => _i308.DeleteReviewUsecase(
        homeRepositories: gh<_i688.HomeRepositories>(),
      ),
    );
    gh.factory<_i742.GalleryUsecase>(
      () =>
          _i742.GalleryUsecase(homeRepositories: gh<_i688.HomeRepositories>()),
    );
    gh.factory<_i253.GetOfferUsecase>(
      () =>
          _i253.GetOfferUsecase(homeRepositories: gh<_i688.HomeRepositories>()),
    );
    gh.factory<_i478.GetReviewUsecase>(
      () => _i478.GetReviewUsecase(
        homeRepositories: gh<_i688.HomeRepositories>(),
      ),
    );
    gh.factory<_i245.GetSpecialOfferUsecase>(
      () => _i245.GetSpecialOfferUsecase(
        homeRepositories: gh<_i688.HomeRepositories>(),
      ),
    );
    gh.factory<_i259.SignInUsecase>(
      () => _i259.SignInUsecase(repositories: gh<_i962.AuthRepositories>()),
    );
    gh.factory<_i207.BookUmrahPackageUsecase>(
      () => _i207.BookUmrahPackageUsecase(gh<_i533.UmrahRepositories>()),
    );
    gh.lazySingleton<_i108.CreateSupportBookingUseCase>(
      () => _i108.CreateSupportBookingUseCase(
        gh<_i1022.BookingSupportRepositories>(),
      ),
    );
    gh.lazySingleton<_i997.GetBookingSupportDetailsUseCase>(
      () => _i997.GetBookingSupportDetailsUseCase(
        gh<_i1022.BookingSupportRepositories>(),
      ),
    );
    gh.lazySingleton<_i17.GetBookingSupportListUseCase>(
      () => _i17.GetBookingSupportListUseCase(
        gh<_i1022.BookingSupportRepositories>(),
      ),
    );
    gh.lazySingleton<_i44.SendMessageUseCase>(
      () => _i44.SendMessageUseCase(gh<_i1022.BookingSupportRepositories>()),
    );
    gh.lazySingleton<_i371.HotelRepositories>(
      () => _i798.HotelRepositoriesImpl(gh<_i878.HotelRemoteDataSource>()),
    );
    gh.factory<_i948.GetHotelLocationUseCase>(
      () => _i948.GetHotelLocationUseCase(gh<_i371.HotelRepositories>()),
    );
    gh.lazySingleton<_i996.GetHotelRecheckUsecase>(
      () => _i996.GetHotelRecheckUsecase(gh<_i371.HotelRepositories>()),
    );
    gh.lazySingleton<_i225.GetHotelRoomsUsecase>(
      () => _i225.GetHotelRoomsUsecase(gh<_i371.HotelRepositories>()),
    );
    gh.factory<_i797.AuthBloc>(
      () => _i797.AuthBloc(
        gh<_i259.SignInUsecase>(),
        gh<_i860.SignUpUsecase>(),
        gh<_i503.VerifyOtpUsecase>(),
        gh<_i560.ForgotPasswordUsecase>(),
        gh<_i563.MatchOtpUsecase>(),
        gh<_i788.ChangePasswordUsecase>(),
      ),
    );
    gh.factory<_i881.GetTourPackageBookingListUseCase>(
      () => _i881.GetTourPackageBookingListUseCase(
        gh<_i540.HolidayRepositories>(),
      ),
    );
    gh.factory<_i297.SslPaymentUsecase>(
      () => _i297.SslPaymentUsecase(
        paymentRepositories: gh<_i689.PaymentRepositories>(),
      ),
    );
    gh.factory<_i641.SpecialOfferBloc>(
      () => _i641.SpecialOfferBloc(
        gh<_i245.GetSpecialOfferUsecase>(),
        gh<_i826.SpecialOfferDetailsUsecase>(),
      ),
    );
    gh.factory<_i870.ManualBankTransferBloc>(
      () => _i870.ManualBankTransferBloc(
        gh<_i229.SubmitManualBankTransferUsecase>(),
        gh<_i806.GetManualBankTransferListUsecase>(),
        gh<_i107.GetBankDetailsUsecase>(),
      ),
    );
    gh.factory<_i829.SearchUmrahPackageUsecase>(
      () => _i829.SearchUmrahPackageUsecase(gh<_i533.UmrahRepositories>()),
    );
    gh.factory<_i80.HotelLocationBloc>(
      () => _i80.HotelLocationBloc(gh<_i948.GetHotelLocationUseCase>()),
    );
    gh.factory<_i552.ReviewBloc>(
      () => _i552.ReviewBloc(gh<_i478.GetReviewUsecase>()),
    );
    gh.factory<_i264.ArticleBloc>(
      () => _i264.ArticleBloc(
        gh<_i220.GetArticlesUsecase>(),
        gh<_i762.ArticleDetailsUsecase>(),
      ),
    );
    gh.factory<_i550.ChangePasswordUseCase>(
      () => _i550.ChangePasswordUseCase(gh<_i367.ProfileRepositories>()),
    );
    gh.factory<_i34.SendMessageBloc>(
      () => _i34.SendMessageBloc(gh<_i44.SendMessageUseCase>()),
    );
    gh.lazySingleton<_i969.GetMoneyReceiptUseCase>(
      () => _i969.GetMoneyReceiptUseCase(gh<_i740.MoneyReceiptRepositories>()),
    );
    gh.lazySingleton<_i915.TravelerRepositories>(
      () => _i98.TravelerRepositoriesImpl(gh<_i548.TravelerRemoteDataSource>()),
    );
    gh.factory<_i884.UmrahBloc>(
      () => _i884.UmrahBloc(
        gh<_i829.SearchUmrahPackageUsecase>(),
        gh<_i29.UmrahPackageDetailsUsecase>(),
        gh<_i207.BookUmrahPackageUsecase>(),
        gh<_i463.UmrahBookingListUsecase>(),
        gh<_i383.UmrahBookingDetailsUsecase>(),
      ),
    );
    gh.factory<_i160.OfferBloc>(
      () => _i160.OfferBloc(gh<_i253.GetOfferUsecase>()),
    );
    gh.lazySingleton<_i1051.GetFlightBookingListRepository>(
      () => _i704.GetFlightBookingListRepositoryImpl(
        gh<_i506.FlightBookingHistoryRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i362.VisaRepositories>(
      () => _i148.VisaRespositoriesImpl(gh<_i352.VisaRemoteDataSource>()),
    );
    gh.factory<_i906.HotelRoomsBloc>(
      () => _i906.HotelRoomsBloc(gh<_i225.GetHotelRoomsUsecase>()),
    );
    gh.lazySingleton<_i542.CancelBookingRepository>(
      () => _i719.CancelBookingRepositoryImpl(
        gh<_i506.FlightBookingHistoryRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i203.CreateHotelBookingUsecase>(
      () => _i203.CreateHotelBookingUsecase(gh<_i371.HotelRepositories>()),
    );
    gh.lazySingleton<_i880.HotelSearchUsecase>(
      () => _i880.HotelSearchUsecase(gh<_i371.HotelRepositories>()),
    );
    gh.factory<_i851.HolidayBloc>(
      () => _i851.HolidayBloc(
        gh<_i682.ListOfPackageUsecases>(),
        gh<_i206.HolidayCountryNameUsecases>(),
        gh<_i308.SingleTourPackageUsecases>(),
        gh<_i45.HolidayBookingUsecases>(),
        gh<_i881.GetTourPackageBookingListUseCase>(),
        gh<_i1049.TourPackageBookingDetailsUsecase>(),
      ),
    );
    gh.factory<_i364.CreateSupportBookingBloc>(
      () => _i364.CreateSupportBookingBloc(
        gh<_i108.CreateSupportBookingUseCase>(),
      ),
    );
    gh.lazySingleton<_i717.FlightRepositories>(
      () => _i195.FlightRepositoriesImpl(gh<_i62.FlightRemoteDataSource>()),
    );
    gh.lazySingleton<_i295.GetSingleFlightBookingRepository>(
      () => _i393.GetSingleFlightBookingRepositoryImpl(
        gh<_i506.FlightBookingHistoryRemoteDataSource>(),
      ),
    );
    gh.factory<_i554.HotelSearchBloc>(
      () => _i554.HotelSearchBloc(gh<_i880.HotelSearchUsecase>()),
    );
    gh.factory<_i206.PaymentBloc>(
      () => _i206.PaymentBloc(gh<_i297.SslPaymentUsecase>()),
    );
    gh.factory<_i234.HotelRecheckBloc>(
      () => _i234.HotelRecheckBloc(gh<_i996.GetHotelRecheckUsecase>()),
    );
    gh.factory<_i712.BookingSupportBloc>(
      () => _i712.BookingSupportBloc(gh<_i17.GetBookingSupportListUseCase>()),
    );
    gh.factory<_i65.MyReviewBloc>(
      () => _i65.MyReviewBloc(gh<_i41.GetMyReviewsUseCase>()),
    );
    gh.lazySingleton<_i666.DreamDestinationUsecase>(
      () => _i666.DreamDestinationUsecase(gh<_i717.FlightRepositories>()),
    );
    gh.factory<_i537.GetFareRulesUsecase>(
      () => _i537.GetFareRulesUsecase(gh<_i717.FlightRepositories>()),
    );
    gh.factory<_i228.FlightBookingUseCase>(
      () => _i228.FlightBookingUseCase(gh<_i717.FlightRepositories>()),
    );
    gh.factory<_i476.SingleDreamDestinationUseCase>(
      () => _i476.SingleDreamDestinationUseCase(gh<_i717.FlightRepositories>()),
    );
    gh.factory<_i148.DeleteReviewBloc>(
      () => _i148.DeleteReviewBloc(gh<_i308.DeleteReviewUsecase>()),
    );
    gh.factory<_i217.BookingSupportDetailsBloc>(
      () => _i217.BookingSupportDetailsBloc(
        gh<_i997.GetBookingSupportDetailsUseCase>(),
      ),
    );
    gh.factory<_i547.MoneyReceiptBloc>(
      () => _i547.MoneyReceiptBloc(gh<_i969.GetMoneyReceiptUseCase>()),
    );
    gh.factory<_i104.AirlinesUsecase>(
      () => _i104.AirlinesUsecase(repositories: gh<_i717.FlightRepositories>()),
    );
    gh.factory<_i78.AirportUsecase>(
      () => _i78.AirportUsecase(repositories: gh<_i717.FlightRepositories>()),
    );
    gh.factory<_i399.RevalidateFlightUsecase>(
      () => _i399.RevalidateFlightUsecase(
        repositories: gh<_i717.FlightRepositories>(),
      ),
    );
    gh.factory<_i797.SearchFlightUsecase>(
      () => _i797.SearchFlightUsecase(
        repositories: gh<_i717.FlightRepositories>(),
      ),
    );
    gh.factory<_i38.UpdateTravelerUseCase>(
      () => _i38.UpdateTravelerUseCase(
        repositories: gh<_i915.TravelerRepositories>(),
      ),
    );
    gh.factory<_i167.GetTravelersUsecase>(
      () => _i167.GetTravelersUsecase(gh<_i915.TravelerRepositories>()),
    );
    gh.factory<_i760.GalleryBloc>(
      () => _i760.GalleryBloc(gh<_i742.GalleryUsecase>()),
    );
    gh.factory<_i1034.DeleteTravelerUseCase>(
      () => _i1034.DeleteTravelerUseCase(gh<_i915.TravelerRepositories>()),
    );
    gh.factory<_i356.SingleDreamDestinationBloc>(
      () => _i356.SingleDreamDestinationBloc(
        gh<_i476.SingleDreamDestinationUseCase>(),
      ),
    );
    gh.factory<_i115.VisaApplicationDetailsUsecase>(
      () => _i115.VisaApplicationDetailsUsecase(gh<_i362.VisaRepositories>()),
    );
    gh.lazySingleton<_i146.GetFlightBookingListUseCase>(
      () => _i146.GetFlightBookingListUseCase(
        gh<_i1051.GetFlightBookingListRepository>(),
      ),
    );
    gh.factory<_i521.HotelBookingBloc>(
      () => _i521.HotelBookingBloc(gh<_i203.CreateHotelBookingUsecase>()),
    );
    gh.factory<_i469.ProfileBloc>(
      () => _i469.ProfileBloc(
        gh<_i950.GetProfileUseCase>(),
        gh<_i286.UpdateProfileUseCase>(),
        gh<_i550.ChangePasswordUseCase>(),
      ),
    );
    gh.lazySingleton<_i28.CreateTravelerUsecase>(
      () => _i28.CreateTravelerUsecase(gh<_i915.TravelerRepositories>()),
    );
    gh.factory<_i101.AirlinesBloc>(
      () => _i101.AirlinesBloc(gh<_i104.AirlinesUsecase>()),
    );
    gh.factory<_i668.CreateTravelerBloc>(
      () => _i668.CreateTravelerBloc(gh<_i28.CreateTravelerUsecase>()),
    );
    gh.factory<_i767.FareRulesBloc>(
      () => _i767.FareRulesBloc(
        getFareRulesUsecase: gh<_i537.GetFareRulesUsecase>(),
      ),
    );
    gh.lazySingleton<_i20.GetSingleFlightBookingUseCase>(
      () => _i20.GetSingleFlightBookingUseCase(
        gh<_i295.GetSingleFlightBookingRepository>(),
      ),
    );
    gh.factory<_i322.CancelBookingUseCase>(
      () => _i322.CancelBookingUseCase(gh<_i542.CancelBookingRepository>()),
    );
    gh.factory<_i381.UpdateTravelerBloc>(
      () => _i381.UpdateTravelerBloc(gh<_i38.UpdateTravelerUseCase>()),
    );
    gh.factory<_i268.GetVisaApplicationListUseCase>(
      () => _i268.GetVisaApplicationListUseCase(gh<_i362.VisaRepositories>()),
    );
    gh.factory<_i922.FlightBookingListBloc>(
      () =>
          _i922.FlightBookingListBloc(gh<_i146.GetFlightBookingListUseCase>()),
    );
    gh.factory<_i808.DreamDestinationBloc>(
      () => _i808.DreamDestinationBloc(gh<_i666.DreamDestinationUsecase>()),
    );
    gh.factory<_i643.CreateVisaApplicationUsecase>(
      () => _i643.CreateVisaApplicationUsecase(
        repositories: gh<_i362.VisaRepositories>(),
      ),
    );
    gh.factory<_i1024.GetCityUsecase>(
      () => _i1024.GetCityUsecase(repositories: gh<_i362.VisaRepositories>()),
    );
    gh.factory<_i70.GetVisaListUsecase>(
      () => _i70.GetVisaListUsecase(repositories: gh<_i362.VisaRepositories>()),
    );
    gh.factory<_i359.SingleVisaUsecase>(
      () => _i359.SingleVisaUsecase(repositories: gh<_i362.VisaRepositories>()),
    );
    gh.factory<_i508.VisaCountryUsecase>(
      () =>
          _i508.VisaCountryUsecase(repositories: gh<_i362.VisaRepositories>()),
    );
    gh.factory<_i108.VisaTypeUsecase>(
      () => _i108.VisaTypeUsecase(repositories: gh<_i362.VisaRepositories>()),
    );
    gh.factory<_i531.AirportBloc>(
      () => _i531.AirportBloc(gh<_i78.AirportUsecase>()),
    );
    gh.factory<_i1073.SingleFlightBookingBloc>(
      () => _i1073.SingleFlightBookingBloc(
        gh<_i20.GetSingleFlightBookingUseCase>(),
      ),
    );
    gh.factory<_i1007.FlightRevalidateBloc>(
      () => _i1007.FlightRevalidateBloc(gh<_i399.RevalidateFlightUsecase>()),
    );
    gh.factory<_i837.GetTravelersBloc>(
      () => _i837.GetTravelersBloc(gh<_i167.GetTravelersUsecase>()),
    );
    gh.factory<_i171.DeleteTravelerBloc>(
      () => _i171.DeleteTravelerBloc(gh<_i1034.DeleteTravelerUseCase>()),
    );
    gh.lazySingleton<_i104.GetCountryUseCase>(
      () => _i104.GetCountryUseCase(gh<_i717.FlightRepositories>()),
    );
    gh.factory<_i927.FlightBookingBloc>(
      () => _i927.FlightBookingBloc(gh<_i228.FlightBookingUseCase>()),
    );
    gh.factory<_i603.VisaBloc>(
      () => _i603.VisaBloc(
        gh<_i508.VisaCountryUsecase>(),
        gh<_i108.VisaTypeUsecase>(),
        gh<_i70.GetVisaListUsecase>(),
        gh<_i359.SingleVisaUsecase>(),
        gh<_i643.CreateVisaApplicationUsecase>(),
        gh<_i268.GetVisaApplicationListUseCase>(),
        gh<_i115.VisaApplicationDetailsUsecase>(),
      ),
    );
    gh.factory<_i391.FlightSearchBloc>(
      () => _i391.FlightSearchBloc(gh<_i797.SearchFlightUsecase>()),
    );
    gh.factory<_i389.CancelBookingBloc>(
      () => _i389.CancelBookingBloc(gh<_i322.CancelBookingUseCase>()),
    );
    gh.factory<_i241.GetCityBloc>(
      () => _i241.GetCityBloc(getCityUsecase: gh<_i1024.GetCityUsecase>()),
    );
    gh.factory<_i767.GetCountryBloc>(
      () => _i767.GetCountryBloc(gh<_i104.GetCountryUseCase>()),
    );
    return this;
  }
}

class _$RegisterModule extends _i291.RegisterModule {}
