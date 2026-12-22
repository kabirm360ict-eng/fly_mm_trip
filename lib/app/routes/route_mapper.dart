import 'package:flutter/material.dart';
import '../../core/di/injection_container.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/account/presentation/widgets/booking_policy_page.dart';
import '../../features/account/presentation/widgets/cancellation_refund_policy_page.dart';
import '../../features/account/presentation/widgets/privacy_policy_page.dart';
import '../../features/account/presentation/widgets/terms_and_conditions_page.dart';
import '../../features/flight/presentation/pages/tour_details_page.dart';
import '../../features/flight_booking_history/domain/entities/get_single_flight_booking_entities.dart';
import '../../features/flight_booking_history/presentation/bloc/single_flight_booking_bloc.dart';
import '../../features/holiday/domain/entities/single_tour_package_entities.dart';
import '../../features/holiday/domain/entities/tour_package_booking_list_response_entities.dart';
import '../../features/holiday/presentation/bloc/holiday_bloc.dart';
import '../../features/home/domain/entities/articles_response_entities.dart';
import '../../features/home/domain/entities/special_offer_entities.dart';
import '../../features/home/presentation/pages/article_details_page.dart';
import '../../features/home/presentation/pages/exclusive_deals_details_page.dart';
import '../../features/invoice/domain/entities/invoice_details_response_entities.dart';
import '../../features/invoice/presentation/bloc/invoice_bloc.dart';
import '../../features/traveler/domain/entities/get_travelers_entities.dart';
import '../../features/umrah/domain/entities/umrah_package_details_response_entities.dart';
import '../../features/manual_bank_transfer/presentation/pages/booking_request_received_page.dart';
import '../../features/money_receipt/domain/entities/money_receipt_response_entities.dart';
import '../../features/visa/domain/entities/visa_application_details_response_entities.dart';
import '../../features/umrah/domain/entities/umrah_booking_details_response_entities.dart';
import '../../features/umrah/presentations/bloc/umrah_bloc.dart';
import '../../pages.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RouteMapper {
  static Widget getPage(String routeName, BuildContext context, {dynamic arguments}) {
    switch (routeName) {
      case AppRoutes.splash:
        return const SplashScreen();
      case AppRoutes.signIn:
        final args = arguments as SignInPageArgs?;
        return SignInPage(args: args);
      case AppRoutes.signUp:
        return const SignUpPage();
      case AppRoutes.verifyOtp:
        final args = arguments as VerifyOtpArgs;
        return VerifyOtpScreen(args: args);
      case AppRoutes.forgotPassword:
        final initialEmail = arguments as String?;
        return ForgotPasswordPage(initialEmail: initialEmail);
      case AppRoutes.changePassword:
        final args = arguments as ChangePasswordArgs;
        return ChangePasswordPage(args: args);
      case AppRoutes.flightSearchFormPage:
        return const FlightSearchFormPage();
      case AppRoutes.flightSearchResultPage:
        return const FlightSearchResultPage();
      case AppRoutes.bookingFlowPage:
        final args = arguments as BookingFlowPageArgs;
        return BookingFlowPage(args: args);
      case AppRoutes.accountPage:
        return const HomePage(initialIndex: 3);
      case AppRoutes.supportCenterPage:
        return const SupportCenterScreen();
      case AppRoutes.flightBookingListScreen:
        return const FlightBookingListScreen(showBackButton: true, fromBottomNav: false);
      case AppRoutes.myBookingLists:
        return const HomePage(initialIndex: 2);
      case AppRoutes.singleFlightBookingScreen:
        return SingleFlightBookingScreen(id: arguments);
      case AppRoutes.singleFlightBookingPdfPreview:
        if (arguments is GetSingleFlightBookingDataEntities) {
          return SingleFlightBookingPdfPreviewScreen(data: arguments);
        } else if (arguments != null) {
          return BlocProvider(
            create: (_) => getIt<SingleFlightBookingBloc>(),
            child: SingleFlightBookingPdfPreviewScreen(id: arguments),
          );
        }
        return const SingleFlightBookingPdfPreviewScreen();
      case AppRoutes.invoiceListScreen:
        return const InvoiceListScreen();
      case AppRoutes.invoiceDetailsScreen:
        return BlocProvider(
          create: (_) => getIt<InvoiceBloc>(),
          child: InvoiceDetailsPage(invoiceId: arguments.toString()),
        );
      case AppRoutes.invoiceDetailsPdfPreview:
        if (arguments is InvoiceDetailsDataEntities) {
          return InvoiceDetailsPdfPreviewPage(invoiceData: arguments);
        } else if (arguments != null) {
          return BlocProvider(
            create: (_) => getIt<InvoiceBloc>(),
            child: InvoiceDetailsPdfPreviewPage(invoiceId: arguments.toString()),
          );
        }
        return const InvoiceDetailsPdfPreviewPage();
      case AppRoutes.paymentSuccessPage:
        return const PaymentSuccessPage();
      case AppRoutes.paymentFailedPage:
        return const PaymentFailedPage();
      case AppRoutes.paymentCancelPage:
        return const PaymentCancelPage();
      case AppRoutes.bookingRequestReceivedPage:
        final args = arguments as BookingRequestReceivedArgs;
        return BookingRequestReceivedPage(args: args);
      case AppRoutes.manualBankTransferListPage:
        return const ManualBankTransferListPage();
      case AppRoutes.sslWebviewPage:
        return SslWebviewPage(url: arguments.toString());
      case AppRoutes.profileSettings:
        return const ProfileSettingsPage();
      case AppRoutes.changePasswordacc:
        return const ChangePasswordaccPage();
      case AppRoutes.home:
        int initialIndex = 0;
        bool showGreeting = false;
        if (arguments is int) {
          initialIndex = arguments;
        } else if (arguments is bool) {
          showGreeting = arguments;
        } else if (arguments is Map) {
          initialIndex = arguments['initialIndex'] as int? ?? 0;
          showGreeting = arguments['showGreeting'] as bool? ?? false;
        }
        return HomePage(initialIndex: initialIndex, showGreeting: showGreeting);
      case AppRoutes.travelerListPage:
        return const TraverlersListPage();
      case AppRoutes.addTravelerPage:
        return const AddTravelerPage();
      case AppRoutes.editTravelerPage:
        final traveler = arguments as GetTravelersDataEntities;
        return UpdateTravelerPage(traveler: traveler);
      case AppRoutes.hotelSearchFormPage:
        return const HotelSearchFormPage();
      case AppRoutes.hotelSearchResultPage:
        return const HotelSearchResultPage();
      case AppRoutes.hotelDetailsPage:
        final args = arguments as HotelDetailsPageArgs;
        return HotelDetailsPage(hotel: args.hotel, noOfNights: args.noOfNights);
      case AppRoutes.hotelAvailableRoomPage:
        final args = arguments as HotelAvailableRoomPageArgs;
        return HotelAvailableRoomPage(args: args);
      case AppRoutes.hotelRoomRecheckPage:
        final args = arguments as HotelRoomRecheckPageArgs;
        return HotelRoomRecheckPage(args: args);
      case AppRoutes.moneyReceiptListPage:
        return const MoneyReceiptListPage();
      case AppRoutes.moneyReceiptPdfPreview:
        final receipt = arguments as MoneyReceiptResponseDataEntities;
        return MoneyReceiptPdfPreviewPage(receipt: receipt);
      case AppRoutes.bookingSupportListPage:
        return const BookingSupportListPage();
      case AppRoutes.bookingSupportDetailsPage:
        return BookingSupportDetailsPage(id: arguments);
      case AppRoutes.visaSearchFormPage:
        return const VisaSearchFormPage();
      case AppRoutes.visaListPage:
        final args = arguments as VisaListPageArgs;
        return VisaListPage(args: args);
      case AppRoutes.visaDetailsPage:
        final args = arguments as VisaDetailsPageArgs;
        return VisaDetailsPage(args: args);
      case AppRoutes.passengerDetailsPage:
        final args = arguments as PassengerDetailsPageArgs?;
        return PassengerDetailsPage(args: args);
      case AppRoutes.visaApplicationListPage:
        return const VisaApplicationListPage();
      case AppRoutes.visaApplicationDetailsPage:
        String? applicationId;
        if (arguments is String) {
          applicationId = arguments;
        } else if (arguments is Map) {
          applicationId = arguments['id']?.toString();
        } else if (arguments != null) {
          applicationId = arguments.toString();
        }
        return VisaApplicationDetailsPage(id: applicationId);
      case AppRoutes.visaApplicationPdfPreview:
        final data = arguments as VisaApplicationDetailsResponseDataEntities;
        return VisaApplicationPdfPreviewPage(data: data);
      case AppRoutes.holidaySearchFormPage:
        return const HolidaySearchFormPage();
      case AppRoutes.holidaySearchListPage:
        return const HolidaySearchListPage();
      case AppRoutes.singleTourPackagePage:
        return SingleTourPackagePage(id: arguments);
      case AppRoutes.confirmTourBookingPage:
        return ConfirmTourBookingPage(packageData: arguments as SingleTourPackageDataEntities?);
      case AppRoutes.tourDetailsPage:
        return TourDetailsPage(id: arguments);
      case AppRoutes.tourPackageBookingListPage:
        return const TourPackageBookingListPage();
      case AppRoutes.tourPackageBookingDetailsPage:
        String? bookingId;
        if (arguments is String) {
          bookingId = arguments;
        } else if (arguments is Map) {
          bookingId = arguments['id']?.toString() ?? arguments['bookingId']?.toString() ?? arguments['booking_id']?.toString();
        } else if (arguments is TourPackageBookingListResponseDataEntities) {
          bookingId = arguments.bookingId?.toString() ?? arguments.tourId?.toString();
        } else if (arguments != null) {
          bookingId = arguments.toString();
        }
        return BlocProvider(
          create: (_) => getIt<HolidayBloc>(),
          child: TourPackageBookingDetailsPage(id: bookingId),
        );
      case AppRoutes.umrahPage:
        return const UmrahPage();
      case AppRoutes.umrahPackageDetailsPage:
        return BlocProvider(
          create: (_) => getIt<UmrahBloc>(),
          child: UmrahPackageDetailsPage(slug: arguments?.toString()),
        );
      case AppRoutes.confirmUmrahBookingPage:
        return BlocProvider(
          create: (_) => getIt<UmrahBloc>(),
          child: ConfirmUmrahBookingPage(packageData: arguments as UmrahPackageDetailsResponseDataEntities?),
        );
      case AppRoutes.umrahBookingListPage:
        return BlocProvider(create: (_) => getIt<UmrahBloc>(), child: const UmrahBookingListPage());
      case AppRoutes.umrahBookingDetailsPage:
        String? bookingId;
        UmrahBookingDetailsResponseDataEntities? initialData;
        if (arguments is String) {
          bookingId = arguments;
        } else if (arguments is UmrahBookingDetailsResponseDataEntities) {
          initialData = arguments;
          bookingId = arguments.bookingId?.toString() ?? arguments.id?.toString();
        } else if (arguments is Map) {
          bookingId = arguments['id']?.toString() ?? arguments['bookingId']?.toString();
        } else if (arguments != null) {
          bookingId = arguments.toString();
        }
        return BlocProvider(
          create: (_) => getIt<UmrahBloc>(),
          child: UmrahBookingDetailsPage(id: bookingId, initialData: initialData),
        );
      case AppRoutes.umrahBookingPdfPreview:
        final data = arguments as UmrahBookingDetailsResponseDataEntities;
        return UmrahBookingPdfPreviewPage(data: data);
      case AppRoutes.offerPage:
        return const HomePage(initialIndex: 1);
      case AppRoutes.termsAndConditions:
        return const TermsAndConditionsPage();
      case AppRoutes.privacyPolicy:
        return const PrivacyPolicyPage();
      case AppRoutes.bookingPolicy:
        return const BookingPolicyPage();
      case AppRoutes.cancellationRefundPolicy:
        return const CancellationRefundPolicyPage();
      case AppRoutes.exclusiveDealsDetails:
        dynamic dealId;
        SpecialOfferDataEntities? initialData;
        if (arguments is SpecialOfferDataEntities) {
          initialData = arguments;
          dealId = arguments.id;
        } else if (arguments is Map) {
          dealId = arguments['id'];
          initialData = arguments['initialData'] as SpecialOfferDataEntities?;
        } else {
          dealId = arguments;
        }
        return ExclusiveDealsDetailsPage(id: dealId, initialData: initialData);
      case AppRoutes.articleDetails:
        dynamic slug;
        ArticlesResponseDataEntities? initialData;
        if (arguments is ArticlesResponseDataEntities) {
          initialData = arguments;
          slug = arguments.slug;
        } else if (arguments is Map) {
          slug = arguments['slug'] ?? arguments['id'];
          initialData = arguments['initialData'] as ArticlesResponseDataEntities?;
        } else {
          slug = arguments;
        }
        return ArticleDetailsPage(slug: slug, initialData: initialData);
      case AppRoutes.blog:
        List<ArticlesResponseDataEntities>? initialArticles;
        if (arguments is List<ArticlesResponseDataEntities>) {
          initialArticles = arguments;
        } else if (arguments is ArticlesResponseEntities) {
          initialArticles = arguments.data;
        }
        return BlogPage(initialArticles: initialArticles);
      default:
        return const SplashScreen();
    }
  }
}
