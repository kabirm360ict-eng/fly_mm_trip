import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/local_db/auth_db.dart';
import '../../../../core/utilities/amount_formatter.dart';
import '../../../../core/widgets/booking_countdown_service.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../flight/presentation/widgets/flight_countdown_timer.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../domain/entities/hotel_booking_request_entities.dart';
import '../../domain/entities/hotel_recheck_request_entities.dart';
import '../../domain/entities/hotel_recheck_response_entities.dart';
import '../../domain/entities/hotel_rooms_response_entitites.dart';
import '../../domain/entities/hotel_search_response_entities.dart';
import '../../domain/repositories/hotel_repositories.dart';
import '../../domain/usecases/create_hotel_booking_usecase.dart';
import '../bloc/hotel_booking/hotel_booking_bloc.dart';
import '../bloc/hotel_booking/hotel_booking_event.dart';
import '../bloc/hotel_booking/hotel_booking_state.dart';
import '../bloc/hotel_recheck/hotel_recheck_bloc.dart';
import '../bloc/hotel_recheck/hotel_recheck_event.dart';
import '../bloc/hotel_recheck/hotel_recheck_state.dart';
import '../bloc/hotel_search/hotel_search_bloc.dart';

class HotelRoomRecheckPageArgs {
  final dynamic searchId;
  final dynamic hotelCode;
  final int noOfNights;
  final String? hotelName;
  final String? hotelAddress;
  final String? hotelImage;
  final HotelRoomsResponseDataEntities? selectedRoomOffer;
  final HotelResponseEntity? hotel;
  final DateTime? checkInDate;
  final DateTime? checkOutDate;

  const HotelRoomRecheckPageArgs({
    this.searchId,
    this.hotelCode,
    this.noOfNights = 1,
    this.hotelName,
    this.hotelAddress,
    this.hotelImage,
    this.selectedRoomOffer,
    this.hotel,
    this.checkInDate,
    this.checkOutDate,
  });
}

class HotelRoomRecheckPage extends StatelessWidget {
  final HotelRoomRecheckPageArgs args;

  const HotelRoomRecheckPage({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) {
            final bloc = getIt<HotelRecheckBloc>();
            final searchId = args.searchId ?? args.hotel?.searchId;
            final roomOffer = args.selectedRoomOffer;

            // Force reset the countdown timer after the current frame to avoid setState during build
            WidgetsBinding.instance.addPostFrameCallback((_) {
              BookingCountdownService.instance.resetAndRestart();
            });

            if (searchId != null && roomOffer != null) {
              bloc.add(
                GetHotelRecheckEvent(
                  HotelRecheckRequestEntities(
                    searchId: searchId,
                    nights: args.noOfNights,
                    rooms: [RoomRecheckEntitites(rateKey: roomOffer.rateKey, groupCode: roomOffer.groupCode)],
                  ),
                ),
              );
            }
            return bloc;
          },
        ),
        BlocProvider(
          create: (_) => HotelBookingBloc(CreateHotelBookingUsecase(getIt<HotelRepositories>())),
        ),
      ],
      child: _HotelRoomRecheckView(args: args),
    );
  }
}

class _HotelRoomRecheckView extends StatefulWidget {
  final HotelRoomRecheckPageArgs args;

  const _HotelRoomRecheckView({required this.args});

  @override
  State<_HotelRoomRecheckView> createState() => _HotelRoomRecheckViewState();
}

class _RoomGuestConfig {
  final int roomIndex;
  final int adults;
  final int children;

  const _RoomGuestConfig({required this.roomIndex, required this.adults, required this.children});
}

class _GuestItemState {
  final String key;
  final int roomNumber;
  final int guestNumber;
  final bool isAdult;
  final ValueNotifier<String> titleNotifier;
  final TextEditingController givenNameController;
  final TextEditingController surnameController;

  String get title => titleNotifier.value;

  _GuestItemState({required this.key, required this.roomNumber, required this.guestNumber, required this.isAdult, String title = 'Mr.'})
    : titleNotifier = ValueNotifier<String>(title),
      givenNameController = TextEditingController(),
      surnameController = TextEditingController();

  void dispose() {
    titleNotifier.dispose();
    givenNameController.dispose();
    surnameController.dispose();
  }
}

class _HotelRoomRecheckViewState extends State<_HotelRoomRecheckView> {
  // Accordion expansion state
  final ValueNotifier<bool> _isRoomExpandedNotifier = ValueNotifier<bool>(true);

  // Terms and condition confirmation
  final ValueNotifier<bool> _agreeToTermsNotifier = ValueNotifier<bool>(false);

  // Contact Details controllers (prefilled from ProfileBloc if available)
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _commentsController = TextEditingController();

  // Guest Information form controllers
  final _formKey = GlobalKey<FormState>();
  final Map<int, List<_GuestItemState>> _roomGuests = {};
  final Map<int, ValueNotifier<int>> _leadGuestPerRoom = {};

  void _ensureGuestsInitialized(List<_RoomGuestConfig> roomConfigs) {
    bool needsUpdate = false;
    if (_roomGuests.length != roomConfigs.length) {
      needsUpdate = true;
    } else {
      for (final config in roomConfigs) {
        final existing = _roomGuests[config.roomIndex];
        final expectedCount = config.adults + config.children;
        if (existing == null || existing.length != expectedCount) {
          needsUpdate = true;
          break;
        }
      }
    }

    if (!needsUpdate) return;

    for (final guests in _roomGuests.values) {
      for (final g in guests) {
        g.dispose();
      }
    }
    for (final notifier in _leadGuestPerRoom.values) {
      notifier.dispose();
    }
    _roomGuests.clear();
    _leadGuestPerRoom.clear();

    for (final config in roomConfigs) {
      final List<_GuestItemState> guests = [];
      int guestNum = 1;
      for (int a = 0; a < config.adults; a++) {
        guests.add(
          _GuestItemState(
            key: 'r${config.roomIndex}_g$guestNum',
            roomNumber: config.roomIndex,
            guestNumber: guestNum,
            isAdult: true,
            title: 'Mr.',
          ),
        );
        guestNum++;
      }
      for (int c = 0; c < config.children; c++) {
        guests.add(
          _GuestItemState(
            key: 'r${config.roomIndex}_g$guestNum',
            roomNumber: config.roomIndex,
            guestNumber: guestNum,
            isAdult: false,
            title: 'Mstr.',
          ),
        );
        guestNum++;
      }
      _roomGuests[config.roomIndex] = guests;
      _leadGuestPerRoom[config.roomIndex] = ValueNotifier<int>(0); // Default first adult is lead
    }
  }

  @override
  void initState() {
    super.initState();
    _loadProfileIfNeeded();
  }

  Future<void> _loadProfileIfNeeded() async {
    final profileBloc = context.read<ProfileBloc>();
    final state = profileBloc.state;
    if (state is ProfileSuccessState) {
      _fillContactFromProfile(state);
      return;
    }
    final token = await getIt<AuthLocalDB>().getToken();
    if (token != null && token.isNotEmpty && mounted) {
      profileBloc.add(GetProfileEvent());
    }
  }

  void _fillContactFromProfile(ProfileSuccessState state) {
    final p = state.profileEntities.data;
    if (p == null) return;

    final email = p.email?.toString().trim() ?? '';
    if (_emailController.text.isEmpty && email.isNotEmpty && email.toLowerCase() != 'null') {
      _emailController.text = email;
    }

    final phone = p.phoneNumber?.toString().trim() ?? '';
    if (_phoneController.text.isEmpty && phone.isNotEmpty && phone.toLowerCase() != 'null') {
      _phoneController.text = phone;
    }
  }

  @override
  void dispose() {
    _isRoomExpandedNotifier.dispose();
    _agreeToTermsNotifier.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _commentsController.dispose();
    for (final notifier in _leadGuestPerRoom.values) {
      notifier.dispose();
    }
    for (final guests in _roomGuests.values) {
      for (final g in guests) {
        g.dispose();
      }
    }
    super.dispose();
  }

  void _onTimerRefresh() {
    Navigator.popUntil(context, ModalRoute.withName(AppRoutes.hotelSearchFormPage));
  }

  @override
  Widget build(BuildContext context) {
    final hotelName = widget.args.hotel?.name?.toString() ?? widget.args.hotelName ?? 'Hotel Sea Queen';
    // Checkin/Checkout dates from args, falling back to last search request
    final lastSearchRequest = context.read<HotelSearchBloc>().lastRequest;
    final DateTime? searchedCheckIn = DateTime.tryParse(lastSearchRequest?.checkin ?? '');
    final DateTime? searchedCheckOut = DateTime.tryParse(lastSearchRequest?.checkout ?? '');

    final DateTime checkIn = widget.args.checkInDate ?? searchedCheckIn ?? DateTime.now();
    final int fallbackNights = widget.args.noOfNights > 0 ? widget.args.noOfNights : 1;
    final DateTime checkOut = widget.args.checkOutDate ?? searchedCheckOut ?? checkIn.add(Duration(days: fallbackNights));
    final int diffNights = checkOut.difference(checkIn).inDays;
    final int noOfNights = diffNights > 0 ? diffNights : fallbackNights;

    final String checkInFormatted = DateFormat('EEE, dd MMM, yyyy').format(checkIn);
    final String checkOutFormatted = DateFormat('EEE, dd MMM, yyyy').format(checkOut);

    return BlocListener<ProfileBloc, ProfileState>(
      listener: (context, profileState) {
        if (profileState is ProfileSuccessState) {
          _fillContactFromProfile(profileState);
        }
      },
      child: Scaffold(
      appBar: CustomAppBar(
        title: 'Review Booking',
        subtitle: '$hotelName • $noOfNights Night${noOfNights > 1 ? 's' : ''}',
        // backgroundColor: Colors.white,
        actions: [
          Center(child: FlightCountdownTimer(onRefresh: _onTimerRefresh, isDarkTheme: false)),
          SizedBox(width: 16.w),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: BlocBuilder<HotelRecheckBloc, HotelRecheckState>(
                builder: (context, state) {
                  if (state is HotelRecheckLoadingState) {
                    return _buildShimmerLoading();
                  }

                  if (state is HotelRecheckFailureState) {
                    return _buildErrorView(context, state.message);
                  }

                  // Data source from success or fallback to initial args
                  final recheckData = (state is HotelRecheckSuccessState) ? state.response.data : null;
                  return _buildRecheckContent(
                    recheckData: recheckData,
                    checkIn: checkIn,
                    checkOut: checkOut,
                    checkInFormatted: checkInFormatted,
                    checkOutFormatted: checkOutFormatted,
                    noOfNights: noOfNights,
                  );
                },
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildRecheckContent({
    HotelRecheckResponseDataEntities? recheckData,
    required DateTime checkIn,
    required DateTime checkOut,
    required String checkInFormatted,
    required String checkOutFormatted,
    required int noOfNights,
  }) {
    // Hotel Name & Address
    final hotelName = recheckData?.name?.toString() ?? widget.args.hotelName ?? widget.args.hotel?.name?.toString() ?? 'Hotel Sea Queen';
    final address =
        recheckData?.contactDetails?.address?.toString() ??
        widget.args.hotelAddress ??
        widget.args.hotel?.contactDetails?.address?.toString() ??
        "Main Road, Jhautala, Cox's Bazar 4700";

    // Image URL resolution
    String rawImageUrl = '';
    if (recheckData?.images?.mainImage != null && recheckData!.images!.mainImage.toString().trim().isNotEmpty) {
      rawImageUrl = recheckData.images!.mainImage.toString().trim();
    } else if (recheckData?.images?.additionalImages != null && recheckData!.images!.additionalImages!.isNotEmpty) {
      rawImageUrl = recheckData.images!.additionalImages!.first.imageUrl?.toString().trim() ?? '';
    } else if (widget.args.hotelImage != null && widget.args.hotelImage!.isNotEmpty) {
      rawImageUrl = widget.args.hotelImage!;
    }
    final String imageUrl = rawImageUrl.isNotEmpty
        ? (rawImageUrl.startsWith('http') ? rawImageUrl : 'https://images.grnconnect.com/$rawImageUrl')
        : '';

    // Room & Rate resolution
    final rates = recheckData?.rates;
    final rate = (rates != null && rates.isNotEmpty) ? rates.first : null;
    final fallbackOffer = widget.args.selectedRoomOffer;

    final rateRooms = rate?.rooms;
    final recheckRoom = (rateRooms != null && rateRooms.isNotEmpty) ? rateRooms.first : null;
    final fallbackRooms = fallbackOffer?.rooms;
    final fallbackRoom = (fallbackRooms != null && fallbackRooms.isNotEmpty) ? fallbackRooms.first : null;

    final roomTitle =
        recheckRoom?.roomType?.toString().trim() ??
        recheckRoom?.description?.toString().trim() ??
        fallbackRoom?.roomType?.toString().trim() ??
        fallbackRoom?.description?.toString().trim() ??
        'Economy Twin Room';

    // Room count & configuration
    final int noOfRooms = rate?.noOfRooms ?? int.tryParse(fallbackOffer?.noOfRooms?.toString() ?? '1') ?? 1;
    final int resolvedNoOfRooms = noOfRooms > 0 ? noOfRooms : 1;

    int getAdults(dynamic room) {
      if (room is RoomEntities) {
        return int.tryParse(room.noOfAdults?.toString() ?? '1') ?? 1;
      } else if (room is RoomEntites) {
        return int.tryParse(room.noOfAdults?.toString() ?? '1') ?? 1;
      }
      return 1;
    }

    int getChildren(dynamic room) {
      if (room is RoomEntities) {
        return int.tryParse(room.noOfChildren?.toString() ?? '0') ?? 0;
      } else if (room is RoomEntites) {
        return int.tryParse(room.noOfChildren?.toString() ?? '0') ?? 0;
      }
      return 0;
    }

    final List<_RoomGuestConfig> roomConfigs = [];
    final activeRooms = (rateRooms != null && rateRooms.isNotEmpty) ? rateRooms : fallbackRooms;

    if (activeRooms != null && activeRooms.length >= resolvedNoOfRooms) {
      for (int i = 0; i < resolvedNoOfRooms; i++) {
        final r = activeRooms[i];
        final a = getAdults(r);
        final c = getChildren(r);
        roomConfigs.add(_RoomGuestConfig(roomIndex: i + 1, adults: a > 0 ? a : 1, children: c));
      }
    } else if (activeRooms != null && activeRooms.isNotEmpty) {
      final firstRoom = activeRooms.first;
      final a = getAdults(firstRoom);
      final c = getChildren(firstRoom);
      for (int i = 0; i < resolvedNoOfRooms; i++) {
        roomConfigs.add(_RoomGuestConfig(roomIndex: i + 1, adults: a > 0 ? a : 1, children: c));
      }
    } else {
      for (int i = 0; i < resolvedNoOfRooms; i++) {
        roomConfigs.add(_RoomGuestConfig(roomIndex: i + 1, adults: 1, children: 0));
      }
    }

    final int totalAdults = roomConfigs.fold(0, (sum, r) => sum + r.adults);
    final int totalChildren = roomConfigs.fold(0, (sum, r) => sum + r.children);
    final int totalGuests = totalAdults + totalChildren;

    // Refundability
    final bool isRefundable = rate?.refundable ?? fallbackOffer?.refundable ?? false;

    // Boarding details
    String boardingText = 'Room Only';
    if (rate?.boardingDetails != null && rate!.boardingDetails!.isNotEmpty) {
      boardingText = rate.boardingDetails!.join(', ');
    } else if (rate?.rateComments?.mealplan != null && rate!.rateComments!.mealplan.toString().trim().isNotEmpty) {
      boardingText = rate.rateComments!.mealplan.toString().trim();
    } else if (fallbackOffer?.boardingDetails != null && fallbackOffer!.boardingDetails!.isNotEmpty) {
      boardingText = fallbackOffer.boardingDetails!.join(', ');
    } else if (fallbackOffer?.rateComments?.mealplan != null && fallbackOffer!.rateComments!.mealplan.toString().trim().isNotEmpty) {
      boardingText = fallbackOffer.rateComments!.mealplan.toString().trim();
    }

    // Pricing resolution
    final currency = rate?.currency?.toString() ?? fallbackOffer?.currency?.toString() ?? 'BDT';
    final priceDetails = rate?.priceDetails ?? recheckData?.fee;
    final double roomRate =
        double.tryParse(priceDetails?.price?.toString() ?? fallbackOffer?.priceDetails?.price?.toString() ?? '3486') ?? 3486.0;
    final double tax = double.tryParse(priceDetails?.tax?.toString() ?? fallbackOffer?.priceDetails?.tax?.toString() ?? '0') ?? 0.0;
    final double totalPrice =
        double.tryParse(
          priceDetails?.totalPrice?.toString() ?? fallbackOffer?.priceDetails?.totalPrice?.toString() ?? '${roomRate + tax}',
        ) ??
        (roomRate + tax);

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Hotel Overview Card
          _buildHotelInfoCard(
            hotelName: hotelName,
            address: address,
            totalGuests: totalGuests,
            noOfRooms: resolvedNoOfRooms,
            imageUrl: imageUrl,
          ),
          SizedBox(height: 14.h),

          // 2. Check-In / Check-Out Card
          _buildCheckInOutCard(checkInFormatted: checkInFormatted, checkOutFormatted: checkOutFormatted),
          SizedBox(height: 14.h),

          // 3. Room & Rate Information Card (Expandable Green Accent Card)
          _buildRoomAndRateCard(
            roomTitle: roomTitle,
            adults: totalAdults,
            children: totalChildren,
            noOfRooms: resolvedNoOfRooms,
            boardingText: boardingText,
            isRefundable: isRefundable,
            currency: currency,
            totalPrice: totalPrice,
            rate: rate,
          ),
          SizedBox(height: 16.h),

          // 4. Guest Information Section
          _buildGuestInformationCard(roomConfigs: roomConfigs),
          SizedBox(height: 14.h),

          // 4b. Contact Details Card (matches Web)
          _buildContactDetailsCard(),
          SizedBox(height: 14.h),

          // 5. Notes Card
          _buildNotesCard(),
          SizedBox(height: 14.h),

          // 6. Fare Summary Card
          _buildFareSummaryCard(
            checkInFormatted: checkInFormatted,
            checkOutFormatted: checkOutFormatted,
            noOfNights: noOfNights,
            roomTitle: roomTitle,
            currency: currency,
            roomRate: roomRate,
            tax: tax,
            totalPrice: totalPrice,
          ),
          SizedBox(height: 14.h),

          // 7. Terms Confirmation & Book Now Button Card
          _buildTermsAndBookingCard(
            recheckData: recheckData,
            rate: rate,
            roomConfigs: roomConfigs,
            checkIn: checkIn,
            checkOut: checkOut,
            noOfNights: noOfNights,
            totalPrice: totalPrice,
            currency: currency,
          ),
          SizedBox(height: 30.h),
        ],
      ),
    );
  }

  // 1. Hotel Overview Card
  Widget _buildHotelInfoCard({
    required String hotelName,
    required String address,
    required int totalGuests,
    required int noOfRooms,
    required String imageUrl,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Red badge: CITY
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                  decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(4.r)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.apartment_rounded, color: Colors.red.shade700, size: 12.sp),
                      SizedBox(width: 4.w),
                      Text(
                        'CITY',
                        style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: Colors.red.shade700, letterSpacing: 0.5),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  hotelName,
                  style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.bold, color: Colors.black87, height: 1.25),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 6.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 1.h),
                      child: Icon(Icons.location_on_rounded, color: Colors.red.shade500, size: 14.sp),
                    ),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        address,
                        style: TextStyle(fontSize: 11.5.sp, color: Colors.red.shade700, fontWeight: FontWeight.w500),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  '$totalGuests Guest(s) | $noOfRooms Room(s)',
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: CachedNetworkImage(
              imageUrl: imageUrl.isNotEmpty ? imageUrl : 'https://via.placeholder.com/150',
              width: 80.w,
              height: 75.h,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(color: Colors.grey.shade100),
              errorWidget: (context, url, error) => Container(
                color: Colors.grey.shade100,
                child: Icon(Icons.hotel_rounded, color: Colors.grey.shade400, size: 28.sp),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 2. Check-In / Check-Out Card
  Widget _buildCheckInOutCard({required String checkInFormatted, required String checkOutFormatted}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, size: 13.sp, color: Colors.grey.shade500),
                    SizedBox(width: 5.w),
                    Text(
                      'Check In',
                      style: TextStyle(fontSize: 11.5.sp, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                Text(
                  checkInFormatted,
                  style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            height: 36.h,
            width: 1,
            color: Colors.grey.shade200,
            margin: EdgeInsets.symmetric(horizontal: 12.w),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, size: 13.sp, color: Colors.grey.shade500),
                    SizedBox(width: 5.w),
                    Text(
                      'Check Out',
                      style: TextStyle(fontSize: 11.5.sp, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                Text(
                  checkOutFormatted,
                  style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 3. Room & Rate Card (Expandable Green Accent Card)
  Widget _buildRoomAndRateCard({
    required String roomTitle,
    required int adults,
    required int children,
    required int noOfRooms,
    required String boardingText,
    required bool isRefundable,
    required String currency,
    required double totalPrice,
    RateEntities? rate,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9FDF9),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFC8E6C9), width: 1.2),
      ),
      padding: EdgeInsets.all(14.w),
      child: ValueListenableBuilder<bool>(
        valueListenable: _isRoomExpandedNotifier,
        builder: (context, isExpanded, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Row: Refundability Badge & Accordion Toggle
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _isRoomExpandedNotifier.value = !_isRoomExpandedNotifier.value,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: isRefundable ? Colors.green.shade50 : Colors.red.shade50,
                        borderRadius: BorderRadius.circular(4.r),
                        border: Border.all(color: isRefundable ? Colors.green.shade200 : Colors.red.shade200),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isRefundable ? Icons.check_circle_outline_rounded : Icons.cancel_outlined,
                            size: 13.sp,
                            color: isRefundable ? Colors.green.shade700 : Colors.red.shade700,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            isRefundable ? 'Refundable' : 'Non refundable',
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              color: isRefundable ? Colors.green.shade800 : Colors.red.shade800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.all(4.w),
                      decoration: BoxDecoration(color: Colors.green.shade50, shape: BoxShape.circle),
                      child: Icon(
                        isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                        color: Colors.green.shade700,
                        size: 22.sp,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Total: $currency ${amountFormatter(totalPrice.toStringAsFixed(0))}',
                style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: const Color(0xFF2E7D32)),
              ),
              AnimatedCrossFade(
                firstChild: const SizedBox(width: double.infinity, height: 0),
                secondChild: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 10.h),
                    // Inner white room details container
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(color: const Color(0xFFE8F5E9)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            roomTitle,
                            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: const Color(0xFF2E7D32)),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            '$noOfRooms Room | $adults Adult | $children Children',
                            style: TextStyle(fontSize: 11.5.sp, color: Colors.grey.shade600),
                          ),
                          SizedBox(height: 6.h),
                          Row(
                            children: [
                              Icon(Icons.restaurant_menu_rounded, size: 14.sp, color: Colors.grey.shade700),
                              SizedBox(width: 5.w),
                              Text(
                                boardingText,
                                style: TextStyle(fontSize: 11.5.sp, color: Colors.grey.shade800, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                          if (rate?.otherInclusions != null && rate!.otherInclusions!.isNotEmpty) ...[
                            SizedBox(height: 6.h),
                            Row(
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(top: 1.h),
                                  child: Icon(Icons.check_circle_outline_rounded, size: 14.sp, color: Colors.green.shade700),
                                ),
                                SizedBox(width: 5.w),
                                Expanded(
                                  child: Text(
                                    rate.otherInclusions!.join(', '),
                                    style: TextStyle(fontSize: 11.5.sp, color: Colors.grey.shade700),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 250),
              ),
            ],
          );
        },
      ),
    );
  }

  // 4. Guest Information Card
  Widget _buildGuestInformationCard({required List<_RoomGuestConfig> roomConfigs}) {
    _ensureGuestsInitialized(roomConfigs);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Guest Information',
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            SizedBox(height: 14.h),
            ...roomConfigs.map((config) {
              final guests = _roomGuests[config.roomIndex] ?? [];
              final leadNotifier = _leadGuestPerRoom[config.roomIndex] ?? ValueNotifier<int>(0);

              return ValueListenableBuilder<int>(
                valueListenable: leadNotifier,
                builder: (context, selectedLeadIndex, _) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (roomConfigs.length > 1) ...[
                        if (config.roomIndex > 1) SizedBox(height: 16.h),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(6.r),
                            border: Border.all(color: Colors.red.shade100),
                          ),
                          child: Text(
                            'Room ${config.roomIndex}',
                            style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: Colors.red.shade700),
                          ),
                        ),
                        SizedBox(height: 12.h),
                      ],
                      ...guests.asMap().entries.map((entry) {
                        final g = entry.key;
                        final guest = entry.value;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (g > 0 || (config.roomIndex > 1 && roomConfigs.length > 1))
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 14.h),
                                child: Divider(height: 1, color: Colors.grey.shade200),
                              ),
                            _buildSingleGuestForm(
                              guest: guest,
                              guestIndex: g,
                              isLeadGuest: selectedLeadIndex == g,
                              canBeLead: guest.isAdult,
                              onSelectLead: () {
                                leadNotifier.value = g;
                              },
                            ),
                          ],
                        );
                      }),
                    ],
                  );
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSingleGuestForm({
    required _GuestItemState guest,
    required int guestIndex,
    required bool isLeadGuest,
    required bool canBeLead,
    required VoidCallback onSelectLead,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.person_outline_rounded, size: 18.sp, color: Colors.grey.shade700),
                SizedBox(width: 6.w),
                Text(
                  'Guest - ${guest.guestNumber} (${guest.isAdult ? 'Adult' : 'Child'})',
                  style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
              ],
            ),
            if (isLeadGuest)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(4.r)),
                child: Text(
                  'Lead Guest',
                  style: TextStyle(fontSize: 11.sp, color: Colors.red.shade600, fontWeight: FontWeight.w600),
                ),
              ),
          ],
        ),
        SizedBox(height: 14.h),

        // Guest Title
        Text(
          'Guest Title',
          style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
        ),
        SizedBox(height: 6.h),
        ValueListenableBuilder<String>(
          valueListenable: guest.titleNotifier,
          builder: (context, currentTitle, _) {
            return DropdownButtonFormField<String>(
              initialValue: currentTitle,
              items: (guest.isAdult ? ['Mr.', 'Ms.', 'Mrs.'] : ['Mstr.', 'Ms.']).map((title) {
                return DropdownMenuItem(
                  value: title,
                  child: Text(title, style: TextStyle(fontSize: 13.sp)),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  guest.titleNotifier.value = val;
                }
              },
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            );
          },
        ),
        SizedBox(height: 14.h),

        // Given Name
        Text(
          'Given Name',
          style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
        ),
        SizedBox(height: 6.h),
        TextFormField(
          autovalidateMode: AutovalidateMode.onUserInteraction,
          controller: guest.givenNameController,
          validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter given name' : null,
          decoration: InputDecoration(
            hintText: 'Given Name',
            hintStyle: TextStyle(fontSize: 13.sp, color: Colors.grey.shade400),
            contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
          ),
        ),
        SizedBox(height: 14.h),

        // Surname
        Text(
          'Surname',
          style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
        ),
        SizedBox(height: 6.h),
        TextFormField(
          autovalidateMode: AutovalidateMode.onUserInteraction,
          controller: guest.surnameController,
          validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter surname' : null,
          decoration: InputDecoration(
            hintText: 'Surname',
            hintStyle: TextStyle(fontSize: 13.sp, color: Colors.grey.shade400),
            contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
          ),
        ),
        SizedBox(height: 14.h),

        // Lead Guest Radio selection
        if (canBeLead)
          GestureDetector(
            onTap: onSelectLead,
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: [
                Icon(
                  isLeadGuest ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                  color: isLeadGuest ? Colors.red.shade600 : Colors.grey.shade400,
                  size: 18.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  'Lead Guest',
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    color: isLeadGuest ? Colors.grey.shade900 : Colors.grey.shade600,
                    fontWeight: isLeadGuest ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
                if (!isLeadGuest) ...[
                  SizedBox(width: 6.w),
                  Text(
                    '(Tap to select as Lead Guest)',
                    style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade400),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  // 5. Notes Card
  Widget _buildNotesCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Notes',
            style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          SizedBox(height: 10.h),
          _buildBulletItem('You will get a confirmation email after completing the booking.'),
          SizedBox(height: 6.h),
          _buildBulletItem('Booking reference and guest info will be sent via email.'),
          SizedBox(height: 6.h),
          _buildBulletItem('Make sure to bring your valid ID card at check-in.'),
        ],
      ),
    );
  }

  Widget _buildBulletItem(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '•  ',
          style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade700, fontWeight: FontWeight.bold),
        ),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade700, height: 1.35),
          ),
        ),
      ],
    );
  }

  // 6. Fare Summary Card
  Widget _buildFareSummaryCard({
    required String checkInFormatted,
    required String checkOutFormatted,
    required int noOfNights,
    required String roomTitle,
    required String currency,
    required double roomRate,
    required double tax,
    required double totalPrice,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Fare Summary',
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: const Color(0xFFE65100)),
          ),
          SizedBox(height: 14.h),
          // Check-in / Out overview row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.calendar_today_outlined, size: 12.sp, color: Colors.grey.shade600),
                      SizedBox(width: 4.w),
                      Text(
                        'Check In',
                        style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    checkInFormatted,
                    style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.calendar_today_outlined, size: 12.sp, color: Colors.grey.shade600),
                      SizedBox(width: 4.w),
                      Text(
                        'Check Out',
                        style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    checkOutFormatted,
                    style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 10.h),
          // 2 Nights Chip (Clip)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.bedtime_outlined, size: 12.sp, color: Colors.grey.shade700),
                SizedBox(width: 5.w),
                Text(
                  '$noOfNights Night${noOfNights > 1 ? 's' : ''}',
                  style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w600, color: Colors.grey.shade800),
                ),
              ],
            ),
          ),
          SizedBox(height: 14.h),

          // Room line item
          Text(
            '1. $roomTitle',
            style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade800, fontWeight: FontWeight.w500),
          ),
          SizedBox(height: 8.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Room Rate',
                style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade600),
              ),
              Text(
                '$currency ${amountFormatter(roomRate.toStringAsFixed(0))}',
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
            ],
          ),
          SizedBox(height: 6.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tax & Fees',
                style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade600),
              ),
              Text(
                '$currency ${amountFormatter(tax.toStringAsFixed(0))}',
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
            ],
          ),
          SizedBox(height: 14.h),

          // Teal Payable Amount banner
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(color: const Color(0xFF2B8DA6), borderRadius: BorderRadius.circular(8.r)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.account_balance_wallet_outlined, color: Colors.white, size: 18.sp),
                    SizedBox(width: 6.w),
                    Text(
                      'Payable Amount',
                      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ],
                ),
                Text(
                  '$currency ${amountFormatter(totalPrice.toStringAsFixed(0))}',
                  style: TextStyle(fontSize: 15.5.sp, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Contact Details Card
  Widget _buildContactDetailsCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.75)),
        boxShadow: [
          BoxShadow(color: AppColors.textPrimary.withValues(alpha: 0.025), blurRadius: 10, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Contact Details',
            style: GoogleFonts.montserrat(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 14.h),
          Text(
            'Email *',
            style: GoogleFonts.montserrat(fontSize: 12.sp, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
          SizedBox(height: 6.h),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            style: GoogleFonts.montserrat(fontSize: 13.5.sp, color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Enter email address',
              hintStyle: GoogleFonts.montserrat(fontSize: 13.sp, color: AppColors.textSecondary.withValues(alpha: 0.65)),
              prefixIcon: Icon(Icons.email_outlined, size: 18.sp, color: AppColors.textSecondary),
              contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: AppColors.seed, width: 1.3),
              ),
            ),
            validator: (val) {
              if (val == null || val.trim().isEmpty) return 'Email is required';
              if (!val.contains('@')) return 'Enter a valid email';
              return null;
            },
          ),
          SizedBox(height: 14.h),
          Text(
            'Phone Number *',
            style: GoogleFonts.montserrat(fontSize: 12.sp, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
          SizedBox(height: 6.h),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            style: GoogleFonts.montserrat(fontSize: 13.5.sp, color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: '+8801XXXXXXXXX',
              hintStyle: GoogleFonts.montserrat(fontSize: 13.sp, color: AppColors.textSecondary.withValues(alpha: 0.65)),
              prefixIcon: Icon(Icons.phone_outlined, size: 18.sp, color: AppColors.textSecondary),
              contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: AppColors.seed, width: 1.3),
              ),
            ),
            validator: (val) {
              if (val == null || val.trim().isEmpty) return 'Phone number is required';
              return null;
            },
          ),
          SizedBox(height: 14.h),
          Text(
            'Special Request / Comments (optional)',
            style: GoogleFonts.montserrat(fontSize: 12.sp, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
          SizedBox(height: 6.h),
          TextFormField(
            controller: _commentsController,
            maxLines: 3,
            style: GoogleFonts.montserrat(fontSize: 13.sp, color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Any special request for the hotel...',
              hintStyle: GoogleFonts.montserrat(fontSize: 12.5.sp, color: AppColors.textSecondary.withValues(alpha: 0.65)),
              contentPadding: EdgeInsets.all(14.w),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: AppColors.seed, width: 1.3),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 7. Terms Confirmation & Book Now Button Card
  Widget _buildTermsAndBookingCard({
    HotelRecheckResponseDataEntities? recheckData,
    RateEntities? rate,
    required List<_RoomGuestConfig> roomConfigs,
    required DateTime checkIn,
    required DateTime checkOut,
    required int noOfNights,
    required double totalPrice,
    required String currency,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.75)),
        boxShadow: [BoxShadow(color: AppColors.textPrimary.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: BlocConsumer<HotelBookingBloc, HotelBookingState>(
        listener: (context, bookingState) {
          if (bookingState is HotelBookingFailureState) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.error_outline_rounded, color: AppColors.surface, size: 18.sp),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          bookingState.message,
                          style: GoogleFonts.montserrat(fontSize: 12.5.sp, color: AppColors.surface),
                        ),
                      ),
                    ],
                  ),
                  backgroundColor: AppColors.seed,
                  behavior: SnackBarBehavior.floating,
                  margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
              );
          } else if (bookingState is HotelBookingSuccessState) {
            BookingCountdownService.instance.stop();
            final bookingData = bookingState.response.data;
            final message = bookingState.response.message ?? 'Your hotel booking request has been submitted successfully!';
            final bookingRef = bookingData?.bookingRef;
            final invoiceNo = bookingData?.invoiceNo;

            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (ctx) => AlertDialog(
                backgroundColor: AppColors.surface,
                surfaceTintColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                title: Column(
                  children: [
                    Container(
                      width: 56.w,
                      height: 56.w,
                      decoration: const BoxDecoration(color: Color(0xFFECFDF5), shape: BoxShape.circle),
                      child: Icon(Icons.check_circle_rounded, color: AppColors.success, size: 32.sp),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      'Booking Request Sent!',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.montserrat(
                        fontSize: 16.5.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.montserrat(fontSize: 13.sp, color: AppColors.textSecondary, height: 1.45),
                    ),
                    if ((bookingRef != null && bookingRef.isNotEmpty) || (invoiceNo != null && invoiceNo.isNotEmpty)) ...[
                      SizedBox(height: 14.h),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                        decoration: BoxDecoration(
                          color: AppColors.scaffoldBg,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: Column(
                          children: [
                            if (bookingRef != null && bookingRef.isNotEmpty)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Booking Ref',
                                    style: GoogleFonts.montserrat(fontSize: 11.5.sp, color: AppColors.textSecondary),
                                  ),
                                  Text(
                                    bookingRef,
                                    style: GoogleFonts.montserrat(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            if (bookingRef != null && bookingRef.isNotEmpty && invoiceNo != null && invoiceNo.isNotEmpty)
                              SizedBox(height: 6.h),
                            if (invoiceNo != null && invoiceNo.isNotEmpty)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Invoice No',
                                    style: GoogleFonts.montserrat(fontSize: 11.5.sp, color: AppColors.textSecondary),
                                  ),
                                  Text(
                                    invoiceNo,
                                    style: GoogleFonts.montserrat(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.seed,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                actions: [
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.seed,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                      ),
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false);
                      },
                      child: Text(
                        'Back to Home',
                        style: GoogleFonts.montserrat(fontSize: 13.5.sp, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
        },
        builder: (context, bookingState) {
          final isSubmitting = bookingState is HotelBookingLoadingState;

          return ValueListenableBuilder<bool>(
            valueListenable: _agreeToTermsNotifier,
            builder: (context, agreeToTerms, _) {
              return Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 22.w,
                        height: 22.w,
                        child: Checkbox(
                          value: agreeToTerms,
                          onChanged: isSubmitting ? null : (val) => _agreeToTermsNotifier.value = val ?? false,
                          activeColor: AppColors.seed,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.r)),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: GestureDetector(
                          onTap: isSubmitting ? null : () => _agreeToTermsNotifier.value = !agreeToTerms,
                          child: Text(
                            'I confirm all information is correct and I agree to the hotel\'s terms and conditions.',
                            style: GoogleFonts.montserrat(fontSize: 12.sp, color: AppColors.textPrimary, height: 1.35),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  SizedBox(
                    width: double.infinity,
                    height: 48.h,
                    child: ElevatedButton(
                      onPressed: (agreeToTerms && !isSubmitting)
                          ? () => _handleBookingSubmit(
                                recheckData: recheckData,
                                rate: rate,
                                roomConfigs: roomConfigs,
                                checkIn: checkIn,
                                checkOut: checkOut,
                                noOfNights: noOfNights,
                                currency: currency,
                              )
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.seed,
                        disabledBackgroundColor: isSubmitting ? AppColors.seed.withValues(alpha: 0.65) : AppColors.border,
                        foregroundColor: AppColors.surface,
                        disabledForegroundColor: AppColors.textSecondary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
                        elevation: 0,
                      ),
                      child: isSubmitting
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 18.w,
                                  height: 18.w,
                                  child: const CircularProgressIndicator(color: AppColors.surface, strokeWidth: 2),
                                ),
                                SizedBox(width: 10.w),
                                Text(
                                  'Submitting Booking...',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.surface,
                                  ),
                                ),
                              ],
                            )
                          : Text(
                              'Submit Booking Request',
                              style: GoogleFonts.montserrat(
                                fontSize: 14.5.sp,
                                fontWeight: FontWeight.w700,
                                color: agreeToTerms ? AppColors.surface : AppColors.textSecondary,
                              ),
                            ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _handleBookingSubmit({
    HotelRecheckResponseDataEntities? recheckData,
    RateEntities? rate,
    required List<_RoomGuestConfig> roomConfigs,
    required DateTime checkIn,
    required DateTime checkOut,
    required int noOfNights,
    required String currency,
  }) async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    // Require login before creating a booking
    final token = await getIt<AuthLocalDB>().getToken();
    if (token == null || token.isEmpty) {
      if (!mounted) return;
      Navigator.pushNamed(context, AppRoutes.signIn);
      return;
    }

    final searchId = (widget.args.searchId ?? widget.args.hotel?.searchId ?? '').toString();
    final hotelCode = (recheckData?.hotelCode ?? widget.args.hotelCode ?? widget.args.hotel?.hotelCode ?? '').toString();
    final cityCode = (recheckData?.contactDetails?.cityCode ?? widget.args.hotel?.contactDetails?.cityCode ?? '').toString();
    final groupCode = (rate?.groupCode ?? widget.args.selectedRoomOffer?.groupCode ?? '').toString();
    final rateKey = (rate?.rateKey ?? widget.args.selectedRoomOffer?.rateKey ?? '').toString();
    final roomCode = (rate?.roomCode ?? '').toString();
    if (!mounted) return;
    final lastRequest = context.read<HotelSearchBloc>().lastRequest;
    final clientNationality = lastRequest?.clientNationality ?? 'BD';

    final dateFmt = DateFormat('yyyy-MM-dd');
    final checkInStr = dateFmt.format(checkIn);
    final checkOutStr = dateFmt.format(checkOut);

    // Build typed rooms payload
    final List<HotelBookingRoomEntity> roomsPayload = [];
    final rateRooms = rate?.rooms ?? [];
    for (int i = 0; i < roomConfigs.length; i++) {
      final config = roomConfigs[i];
      final roomGuests = _roomGuests[config.roomIndex] ?? [];
      final roomRef = i < rateRooms.length ? (rateRooms[i].roomReference?.toString() ?? '') : '';

      final paxes = roomGuests
          .map(
            (g) => HotelBookingPaxEntity(
              title: g.title,
              name: g.givenNameController.text.trim(),
              surname: g.surnameController.text.trim(),
              type: g.isAdult ? 'AD' : 'CH',
            ),
          )
          .toList();

      roomsPayload.add(
        HotelBookingRoomEntity(
          roomReference: roomRef,
          paxes: paxes,
        ),
      );
    }

    final leadIndex = _leadGuestPerRoom[1]?.value ?? 0;
    final leadGuest = _roomGuests[1]?[leadIndex];

    final request = HotelBookingRequestEntities(
      searchId: searchId,
      hotelCode: hotelCode,
      cityCode: cityCode,
      groupCode: groupCode,
      checkin: checkInStr,
      checkout: checkOutStr,
      bookingComments: _commentsController.text.trim(),
      bookingItems: [
        HotelBookingItemEntity(
          roomCode: roomCode,
          rateKey: rateKey,
          rooms: roomsPayload,
        ),
      ],
      holder: HotelBookingHolderEntity(
        title: leadGuest?.title ?? 'Mr.',
        name: leadGuest?.givenNameController.text.trim() ?? '',
        surname: leadGuest?.surnameController.text.trim() ?? '',
        email: _emailController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        clientNationality: clientNationality,
      ),
    );

    HapticFeedback.lightImpact();
    context.read<HotelBookingBloc>().add(CreateHotelBookingEvent(request));
  }

  // Shimmer loading matching the layout
  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          // Hotel Overview Card Skeleton
          Container(
            height: 120.h,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.r)),
          ),
          SizedBox(height: 14.h),
          // Check-in/out Skeleton
          Container(
            height: 110.h,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.r)),
          ),
          SizedBox(height: 14.h),
          // Room & Rate Skeleton
          Container(
            height: 140.h,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14.r)),
          ),
          SizedBox(height: 14.h),
          // Guest Information Skeleton
          Container(
            height: 250.h,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.r)),
          ),
        ],
      ),
    );
  }

  // Error view with retry option
  Widget _buildErrorView(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: 54.sp, color: Colors.red.shade400),
            SizedBox(height: 14.h),
            Text(
              'Failed to verify room availability',
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 6.h),
            Text(
              message,
              style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),
            ElevatedButton.icon(
              onPressed: () {
                final searchId = widget.args.searchId ?? widget.args.hotel?.searchId;
                final roomOffer = widget.args.selectedRoomOffer;
                if (searchId != null && roomOffer != null) {
                  context.read<HotelRecheckBloc>().add(
                    GetHotelRecheckEvent(
                      HotelRecheckRequestEntities(
                        searchId: searchId,
                        nights: widget.args.noOfNights,
                        rooms: [RoomRecheckEntitites(rateKey: roomOffer.rateKey, groupCode: roomOffer.groupCode)],
                      ),
                    ),
                  );
                }
              },
              icon: Icon(Icons.refresh_rounded, size: 18.sp),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.r)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
