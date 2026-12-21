import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../core/constant/app_values.dart';
import '../core/di/injection_container.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/booking_support/presentation/bloc/booking_support_bloc.dart';
import '../features/booking_support/presentation/bloc/booking_support_details_bloc.dart';
import '../features/booking_support/presentation/bloc/send_message_bloc.dart';
import '../features/flight/presentation/bloc/airlines/airlines_bloc.dart';
import '../features/flight/presentation/bloc/airport/airport_bloc.dart';
import '../features/flight/presentation/bloc/dream_destination/dream_destination_bloc.dart';
import '../features/flight/presentation/bloc/fare_rules/fare_rules_bloc.dart';
import '../features/flight/presentation/bloc/flight_booking/flight_booking_bloc.dart';
import '../features/flight/presentation/bloc/flight_revalidate/flight_revalidate_bloc.dart';
import '../features/flight/presentation/bloc/flight_search/flight_search_bloc.dart';
import '../features/flight/presentation/bloc/get_country/get_country_bloc.dart';
import '../features/flight/presentation/bloc/single_dream_destination/single_dream_destination_bloc.dart';
import '../features/flight_booking_history/presentation/bloc/cancel_booking/cancel_booking_bloc.dart';
import '../features/flight_booking_history/presentation/bloc/flight_booking_list_bloc.dart';
import '../features/flight_booking_history/presentation/bloc/single_flight_booking_bloc.dart';
import '../features/holiday/presentation/bloc/holiday_bloc.dart';
import '../features/home/presentation/bloc/delete_review/delete_review_bloc.dart';
import '../features/home/presentation/bloc/gallery/gallery_bloc.dart';
import '../features/home/presentation/bloc/my_review/my_review_bloc.dart';
import '../features/home/presentation/bloc/offer/offer_bloc.dart';
import '../features/home/presentation/bloc/review/review_bloc.dart';
import '../features/home/presentation/bloc/special_offer/special_offer_bloc.dart';
import '../features/hotel/presentation/bloc/hotel_location/hotel_location_bloc.dart';
import '../features/hotel/presentation/bloc/hotel_search/hotel_search_bloc.dart';
import '../features/invoice/presentation/bloc/invoice_bloc.dart';
import '../features/manual_bank_transfer/presentation/bloc/manual_bank_transfer_bloc.dart';
import '../features/money_receipt/presentation/bloc/money_receipt_bloc.dart';
import '../features/payment/presentation/bloc/payment_bloc.dart';
import '../features/profile/presentation/bloc/profile_bloc.dart';
import '../features/traveler/presentation/bloc/create_traveler/create_traveler_bloc.dart';
import '../features/traveler/presentation/bloc/delete_traveler/delete_traveler_bloc.dart';
import '../features/traveler/presentation/bloc/get_travelers/get_travelers_bloc.dart';
import '../features/traveler/presentation/bloc/update_traveler/update_traveler_bloc.dart';
import '../features/update/presentation/bloc/version_bloc.dart';
import '../features/visa/presentation/bloc/get_city/get_city_bloc.dart';
import '../features/visa/presentation/bloc/visa_bloc.dart';
import '../features/umrah/presentations/bloc/umrah_bloc.dart';
import '../features/home/presentation/bloc/article/article_bloc.dart';
import 'app_theme.dart';
import 'routes/app_routes.dart';
import 'routes/route_mapper.dart';

class MyApp extends StatelessWidget {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  final String initialRoute;
  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<AuthBloc>()),
        BlocProvider(create: (_) => getIt<AirportBloc>()),
        BlocProvider(create: (_) => getIt<AirlinesBloc>()),
        BlocProvider(create: (_) => getIt<FlightSearchBloc>()),
        BlocProvider(create: (_) => getIt<FlightRevalidateBloc>()),
        BlocProvider(create: (_) => getIt<FlightBookingBloc>()),
        BlocProvider(create: (_) => getIt<VisaBloc>()),
        BlocProvider(create: (_) => getIt<GetCityBloc>()),
        BlocProvider(create: (_) => getIt<DreamDestinationBloc>()),
        BlocProvider(create: (_) => getIt<CreateTravelerBloc>()),
        BlocProvider(create: (_) => getIt<GetTravelersBloc>()),
        BlocProvider(create: (_) => getIt<GetCountryBloc>()),
        BlocProvider(create: (_) => getIt<FlightBookingListBloc>()),
        BlocProvider(create: (_) => getIt<SingleFlightBookingBloc>()),
        BlocProvider(create: (_) => getIt<CancelBookingBloc>()),
        BlocProvider(create: (_) => getIt<InvoiceBloc>()),
        BlocProvider(create: (_) => getIt<PaymentBloc>()),
        BlocProvider(create: (_) => getIt<ProfileBloc>()),
        BlocProvider(create: (_) => getIt<DeleteTravelerBloc>()),
        BlocProvider(create: (_) => getIt<UpdateTravelerBloc>()),
        BlocProvider(create: (_) => getIt<HotelLocationBloc>()),
        BlocProvider(create: (_) => getIt<HotelSearchBloc>()),
        BlocProvider(create: (_) => getIt<MoneyReceiptBloc>()),
        BlocProvider(create: (_) => getIt<BookingSupportBloc>()),
        BlocProvider(create: (_) => getIt<BookingSupportDetailsBloc>()),
        BlocProvider(create: (_) => getIt<SendMessageBloc>()),
        BlocProvider(create: (_) => getIt<HolidayBloc>()),
        BlocProvider(create: (_) => getIt<SingleDreamDestinationBloc>()),
        BlocProvider(create: (_) => getIt<FareRulesBloc>()),
        BlocProvider(create: (_) => getIt<VersionBloc>()),
        BlocProvider(create: (_) => getIt<GalleryBloc>()),
        BlocProvider(create: (_) => getIt<ReviewBloc>()),
        BlocProvider(create: (_) => getIt<MyReviewBloc>()),
        BlocProvider(create: (_) => getIt<DeleteReviewBloc>()),
        BlocProvider(create: (_) => getIt<OfferBloc>()),
        BlocProvider(create: (_) => getIt<SpecialOfferBloc>()),
        BlocProvider(create: (_) => getIt<ArticleBloc>()),
        BlocProvider(create: (_) => getIt<UmrahBloc>()),
        BlocProvider(create: (_) => getIt<ManualBankTransferBloc>()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        splitScreenMode: true,
        useInheritedMediaQuery: true,
        builder: (context, child) {
          return MaterialApp(
            navigatorKey: navigatorKey,
            title: AppValues.appName,
            theme: AppTheme.lightTheme,
            debugShowCheckedModeBanner: false,
            home: RouteMapper.getPage(initialRoute, context),
            onGenerateRoute: (settings) {
              return MaterialPageRoute(
                settings: settings,
                builder: (context) => RouteMapper.getPage(settings.name ?? AppRoutes.splash, context, arguments: settings.arguments),
              );
            },
          );
        },
      ),
    );
  }
}