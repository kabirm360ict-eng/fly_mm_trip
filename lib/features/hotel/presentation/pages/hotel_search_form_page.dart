import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../../../../core/utilities/format_date_range.dart';
import '../../../../core/widgets/booking_countdown_service.dart';
import '../../../flight/presentation/bloc/dream_destination/dream_destination_bloc.dart';
import '../../domain/entities/hotel_room_form_helper_entity.dart';
import '../../domain/entities/hotel_search_request_entities.dart';
import '../bloc/hotel_search/hotel_search_bloc.dart';
import '../widgets/hotel_guest_room_bottom_sheet.dart';
import '../widgets/hotel_location_search_bottom_sheet.dart';
import '../widgets/popular_hotel_destinations_section.dart';

class HotelSearchFormPage extends StatefulWidget {
  const HotelSearchFormPage({super.key});

  @override
  State<HotelSearchFormPage> createState() => _HotelSearchFormPageState();
}

class _HotelSearchFormPageState extends State<HotelSearchFormPage> {
  final ValueNotifier<String> destinationName = ValueNotifier("Cox's Bazar");
  final ValueNotifier<String> destinationType = ValueNotifier("City");
  final ValueNotifier<String> destinationCountry = ValueNotifier("Bangladesh");
  final ValueNotifier<String> destinationCode = ValueNotifier("156857");
  final ValueNotifier<String> destinationCountryCode = ValueNotifier("BD");
  final ValueNotifier<DateTimeRange?> dateRange = ValueNotifier(
    DateTimeRange(
      start: DateTime.now().add(const Duration(days: 1)),
      end: DateTime.now().add(const Duration(days: 3)),
    ),
  );
  final ValueNotifier<List<HotelRoomFormHelper>> hotelRooms = ValueNotifier([
    const HotelRoomFormHelper(adults: 1, children: 0, infants: 0),
  ]);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DreamDestinationBloc>().add(GetDreamDestinationsEvent());
    });
  }

  @override
  void dispose() {
    destinationName.dispose();
    destinationType.dispose();
    destinationCountry.dispose();
    destinationCode.dispose();
    destinationCountryCode.dispose();
    dateRange.dispose();
    hotelRooms.dispose();
    super.dispose();
  }

  void _onPopularHotelDestinationSelected(HotelDestination destination) {
    destinationName.value = destination.name;
    destinationCountry.value = destination.countryName;
    destinationCode.value = destination.code;
    destinationCountryCode.value = destination.countryCode;
    destinationType.value = destination.type;
    _performSearch();
  }

  void _performSearch() async {
    HapticFeedback.lightImpact();
    final checkin = dateRange.value?.start;
    final checkout = dateRange.value?.end;
    if (checkin == null || checkout == null) return;

    final bloc = context.read<HotelSearchBloc>();

    final roomsModel = hotelRooms.value
        .map(
          (e) => RoomRequestEntities(
            adults: e.adults,
            noOfInfants: e.infants,
            childrenAges: e.childAges.where((age) => age != null).cast<int>().toList(),
          ),
        )
        .toList();

    bloc.add(
      SearchHotelsEvent(
        HotelSearchRequestEntities(
          clientNationality: destinationCountryCode.value,
          destination: destinationType.value,
          name: destinationName.value,
          code: destinationCode.value,
          checkin: DateFormat('yyyy-MM-dd').format(checkin),
          checkout: DateFormat('yyyy-MM-dd').format(checkout),
          rooms: roomsModel,
        ),
      ),
    );

    BookingCountdownService.instance.stop();

    final result = await Navigator.pushNamed(context, AppRoutes.hotelSearchResultPage);

    // When returning to this page, ensure timer is stopped
    BookingCountdownService.instance.stop();

    if (result == true) {
      _performSearch();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.only(bottom: 48.h),
          child: Stack(
            children: [
              // Unified Deep Navy Curved Hero Band (matches Search Flights & Visa Services)
              Container(
                width: double.infinity,
                height: 230.h,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.heroDarkStart, AppColors.heroDarkEnd],
                  ),
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(30.r)),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Opacity(
                        opacity: 0.11,
                        child: Image.asset(AppImages.bg, fit: BoxFit.cover),
                      ),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: const Alignment(0.95, -0.9),
                            radius: 1.1,
                            colors: [
                              AppColors.seed.withValues(alpha: 0.28),
                              AppColors.seed.withValues(alpha: 0.06),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.45, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Foreground Content
              SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTopBar(),
                    SizedBox(height: 18.h),
                    _buildSearchForm(),
                    SizedBox(height: 16.h),
                    _buildTrustChips(),
                    SizedBox(height: 22.h),
                    PopularHotelDestinationsSection(onSelectDestination: _onPopularHotelDestinationSelected),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    final canPop = Navigator.canPop(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
      child: Row(
        children: [
          if (canPop)
            Material(
              color: AppColors.surface.withValues(alpha: 0.14),
              shape: CircleBorder(
                side: BorderSide(color: AppColors.surface.withValues(alpha: 0.24), width: 1.0),
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.pop(context),
                child: SizedBox(
                  width: 38.w,
                  height: 38.w,
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: AppColors.surface,
                    size: 16.sp,
                  ),
                ),
              ),
            )
          else
            SizedBox(width: 38.w),
          Expanded(
            child: Text(
              'Search Hotels',
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.surface,
                letterSpacing: -0.2,
              ),
            ),
          ),
          SizedBox(width: 38.w),
        ],
      ),
    );
  }

  Widget _buildSearchForm() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.65), width: 1.0),
          boxShadow: [
            BoxShadow(
              color: AppColors.heroDarkStart.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildLocationField(),
            SizedBox(height: 12.h),
            _buildDateField(),
            SizedBox(height: 12.h),
            _buildGuestField(),
            SizedBox(height: 18.h),
            SizedBox(
              height: 50.h,
              child: ElevatedButton.icon(
                onPressed: _performSearch,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.seed,
                  foregroundColor: AppColors.surface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
                  elevation: 0,
                ),
                icon: Icon(Icons.search_rounded, size: 20.sp),
                label: Text(
                  'Search Hotels',
                  style: GoogleFonts.montserrat(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationField() {
    return Material(
      color: AppColors.scaffoldBg,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: () {
          HapticFeedback.selectionClick();
          HotelLocationSearchBottomSheet.show(
            context,
            title: "Select Destination",
            onSelect: (locationName, country, code, countryCode, type) {
              destinationName.value = locationName;
              destinationCountry.value = country;
              destinationCode.value = code;
              destinationCountryCode.value = countryCode;
              destinationType.value = type;
            },
          );
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.85)),
          ),
          child: Row(
            children: [
              Container(
                width: 38.w,
                height: 38.w,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Center(
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedLocation01,
                    color: AppColors.seed,
                    size: 19.sp,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: ValueListenableBuilder<String>(
                  valueListenable: destinationName,
                  builder: (context, location, _) {
                    return ValueListenableBuilder<String>(
                      valueListenable: destinationCountry,
                      builder: (context, country, _) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'DESTINATION',
                              style: GoogleFonts.montserrat(
                                color: AppColors.textSecondary,
                                fontSize: 9.5.sp,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.6,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    location,
                                    style: GoogleFonts.montserrat(
                                      color: AppColors.textPrimary,
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (country.isNotEmpty) ...[
                                  SizedBox(width: 6.w),
                                  Flexible(
                                    child: Text(
                                      country,
                                      style: GoogleFonts.montserrat(
                                        color: AppColors.textSecondary,
                                        fontSize: 12.5.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
              Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary, size: 22.sp),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateField() {
    return Material(
      color: AppColors.scaffoldBg,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: () async {
          HapticFeedback.selectionClick();
          final DateTimeRange? picked = await showDateRangePicker(
            context: context,
            firstDate: DateTime.now(),
            lastDate: DateTime.now().add(const Duration(days: 365)),
            initialDateRange: dateRange.value,
            builder: (context, child) {
              return Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: const ColorScheme.light(
                    primary: AppColors.seed,
                    onPrimary: AppColors.surface,
                    onSurface: AppColors.textPrimary,
                  ),
                  datePickerTheme: DatePickerThemeData(
                    rangeSelectionBackgroundColor: AppColors.seed.withValues(alpha: 0.14),
                  ),
                ),
                child: child!,
              );
            },
          );
          if (picked != null) {
            dateRange.value = picked;
          }
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border.withValues(alpha: 0.85)),
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Row(
            children: [
              Container(
                width: 38.w,
                height: 38.w,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Center(
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedCalendar01,
                    color: AppColors.seed,
                    size: 19.sp,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CHECK-IN – CHECK-OUT',
                      style: GoogleFonts.montserrat(
                        color: AppColors.textSecondary,
                        fontSize: 9.5.sp,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    ValueListenableBuilder<DateTimeRange?>(
                      valueListenable: dateRange,
                      builder: (context, range, _) {
                        return Text(
                          formatDateRange(range),
                          style: GoogleFonts.montserrat(
                            color: AppColors.textPrimary,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        );
                      },
                    ),
                  ],
                ),
              ),
              Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary, size: 22.sp),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGuestField() {
    return Material(
      color: AppColors.scaffoldBg,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: () {
          HapticFeedback.selectionClick();
          HotelGuestRoomBottomSheet.show(
            context,
            rooms: hotelRooms.value,
            onConfirm: (rooms) {
              hotelRooms.value = rooms;
            },
          );
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border.withValues(alpha: 0.85)),
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Row(
            children: [
              Container(
                width: 38.w,
                height: 38.w,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Center(
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedUserGroup,
                    color: AppColors.seed,
                    size: 19.sp,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ROOMS & GUESTS',
                      style: GoogleFonts.montserrat(
                        color: AppColors.textSecondary,
                        fontSize: 9.5.sp,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    ValueListenableBuilder<List<HotelRoomFormHelper>>(
                      valueListenable: hotelRooms,
                      builder: (context, rooms, _) {
                        final totalGuests = rooms.fold(0, (sum, room) => sum + room.adults + room.children + room.infants);
                        final roomsCount = rooms.length;
                        return Text(
                          '$roomsCount ${roomsCount == 1 ? 'Room' : 'Rooms'} • $totalGuests ${totalGuests == 1 ? 'Guest' : 'Guests'}',
                          style: GoogleFonts.montserrat(
                            color: AppColors.textPrimary,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        );
                      },
                    ),
                  ],
                ),
              ),
              Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary, size: 22.sp),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrustChips() {
    const chips = [
      (Icons.verified_rounded, 'Free Cancellation'),
      (Icons.local_offer_outlined, 'Best Price Guarantee'),
      (Icons.shield_outlined, 'No Booking Fees'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: chips.map((chip) {
          return Container(
            margin: EdgeInsets.only(right: 8.w),
            padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 7.h),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: AppColors.border.withValues(alpha: 0.75)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(chip.$1, color: AppColors.seed, size: 14.sp),
                SizedBox(width: 5.w),
                Text(
                  chip.$2,
                  style: GoogleFonts.montserrat(
                    color: AppColors.textPrimary,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
