import '../../env/env.dart';

const bool isLive = false;

class AppUrls {
  // static String currentVersion = "1.0.0";   ///must same too pubspec.yaml version number 
  static String currentVersion = "0.9.9";   ///only for test
  static const String baseUrl = isLive ? Env.liveBaseUrl : Env.localBaseUrl;
  static const String imageBaseUrl = Env.imageBaseUrl;

  static String versionManager = Env.versionManager;

  // auth
  static const String signIn = '/auth/user/login';
  static const String refreshToken = '/auth/user/refresh-token';
  static const String signUp = '/auth/user/registration';
  static const String verifyOtp = '/auth/user/registration-verify';
  static const String forgotPassword = '/public/email-otp/send';
  static const String matchOtp = '/public/email-otp/match';
  static const String changePassword = '/auth/user/forget-password';

  // common
  static const String airport = "/public/common/airport";
  static const String airlines = "/public/common/airlines";
  static const String dreamDestination = "/public/common/dream-destination";
  static const String country = "/public/common/country";
  static const String city = "/public/common/city";
  static const String hotelLocation = "/public/common/location-hotel";
  static const String galleryList = "/public/common/gallery";
  static const String getReviews = "/public/review";
  static const String offer = "/public/common/offer";
  static const String specialOffer = "/b2c/special-offer";
  static const String article = "/public/common/article";

  // review
  static const String review = "/public/review";

  // hotel
  static const String hotelSearch = "/b2c/hotel/search";
  static const String hotelRooms = "/b2c/hotel/rooms";
  static const String hotelRecheck = "/b2c/hotel/room/recheck";
  static const String hotelBooking = "/b2c/hotel/booking";

  // flight
  static const String searchSse = "/b2c/flight/search/sse";
  static const String revalidateFlight = "/b2c/flight/revalidate";
  static const String fareRules = "/b2c/flight/fare-rules";
  static const String travelers = "/b2c/traveler";
  static const String getBookingList = "/b2c/flight/booking";
  static const String cancelBooking = "/b2c/flight/booking";

  // invoice
  static const String invoiceUrl = "/b2c/payment/invoice";

  // payment
  static const String sslPayment = "/b2c/payment/ssl";
  static const String manualBankTransfer = "/b2c/manual-bank-transfer";
  static const String bankDetails = "/public/common/bank-details";

  // profile
  static const String getProfile = "/b2c/profile";
  static const String changePasswordacc = "/b2c/profile/change-password";

  // money receipt
  static const String getMoneyReceipt = "/b2c/payment/money-receipt";

  // booking support
  static const String getBookingSupport = "/b2c/booking-support";

  // visa
  static const String visaCountry = "/public/common/visa-country";
  static const String visaType = "/public/common/visa-type";
  static const String getVisaList = "/public/common/visa";
  static const String createVisaApplication = "/b2c/visa-application";

  // holiday
  static const String tourPackage = '/b2c/tour-package';
  static const String holidayCountryName = '/b2c/tour-package/country-name';
  static const String holidayBooking = "/b2c/tour-package-booking";
  static const String tourPackageBookingList = "/b2c/tour-package-booking/history";

  // umrah
  static const String umrahPackageSearch = "/b2c/umrah-package/search";
  static const String umrahPackageDetails = "/b2c/umrah-package";
  static const String umrahPackageBooking = "/b2c/umrah-package-booking";
  static const String umrahBookingList = "/b2c/umrah-package-booking/history";
}
