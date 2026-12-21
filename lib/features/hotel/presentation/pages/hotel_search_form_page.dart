import 'package:fly_mm_trip/core/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:intl/intl.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/utilities/format_date_range.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../flight/presentation/bloc/dream_destination/dream_destination_bloc.dart';
import '../bloc/hotel_search/hotel_search_bloc.dart';
import '../../domain/entities/hotel_search_request_entities.dart';
import '../widgets/hotel_location_search_bottom_sheet.dart';
import '../widgets/hotel_guest_room_bottom_sheet.dart';
import '../../domain/entities/hotel_room_form_helper_entity.dart';

import '../widgets/popular_hotel_destinations_section.dart';
import '../../../../core/widgets/booking_countdown_service.dart';
import '../../../../core/utilities/ticket_painter.dart';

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
    DateTimeRange(start: DateTime.now().add(const Duration(days: 1)), end: DateTime.now().add(const Duration(days: 3))),
  );
  final ValueNotifier<List<HotelRoomFormHelper>> hotelRooms = ValueNotifier([const HotelRoomFormHelper(adults: 1, children: 0, infants: 0)]);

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'Search Hotels', backgroundColor: AppColors.seed, isDarkTheme: true),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.seed, AppColors.seedLightest, Colors.white],
            stops: const [0.0, 0.4, 0.7],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(bottom: 100.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20.h),
                _buildSearchForm(),
                SizedBox(height: 24.h),
                _buildChips(),
                SizedBox(height: 24.h),
                PopularHotelDestinationsSection(onSelectDestination: _onPopularHotelDestinationSelected),
              ],
            ),
          ),
        ),
      ),
    );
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

  Widget _buildSearchForm() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: CustomPaint(
        painter: TicketPainter(),
        child: Container(
          padding: EdgeInsets.all(16.w),
          child: Column(
            children: [
              _buildLocationField(),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                child: Divider(color: Colors.grey.shade200, height: 1),
              ),
              _buildDateAndGuestFields(),
              SizedBox(height: 16.h),
              ElevatedButton(
                onPressed: _performSearch,
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 44.h),
                  backgroundColor: AppColors.seed,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
                  elevation: 0,
                ),
                child: Text(
                  "Search",
                  style: TextStyle(color: Colors.white, fontSize: 15.sp, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocationField() {
    return GestureDetector(
      onTap: () {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Destination",
            style: TextStyle(color: Colors.grey, fontSize: 12.sp),
          ),
          SizedBox(height: 4.h),
          Row(
            children: [
              HugeIcon(icon: HugeIcons.strokeRoundedLocation01, color: Colors.black87, size: 20.sp),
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
                              location,
                              style: TextStyle(color: Colors.black, fontSize: 16.sp, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (country.isNotEmpty)
                              Text(
                                country,
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 13.sp),
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDateAndGuestFields() {
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: GestureDetector(
            onTap: () async {
              final DateTimeRange? picked = await showDateRangePicker(
                context: context,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
                initialDateRange: dateRange.value,
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: ColorScheme.light(primary: AppColors.seed, onPrimary: Colors.white, onSurface: Colors.black),
                      datePickerTheme: DatePickerThemeData(rangeSelectionBackgroundColor: AppColors.seed.withValues(alpha: 0.15)),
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
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade200),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Check-in - Check-out",
                    style: TextStyle(color: Colors.grey, fontSize: 11.sp),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      HugeIcon(icon: HugeIcons.strokeRoundedCalendar01, color: AppColors.seed, size: 16.sp),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: ValueListenableBuilder<DateTimeRange?>(
                          valueListenable: dateRange,
                          builder: (context, range, _) {
                            return Text(
                              formatDateRange(range),
                              style: TextStyle(color: Colors.black87, fontSize: 12.sp, fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          flex: 4,
          child: GestureDetector(
            onTap: () {
              HotelGuestRoomBottomSheet.show(
                context,
                rooms: hotelRooms.value,
                onConfirm: (rooms) {
                  hotelRooms.value = rooms;
                },
              );
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade200),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Rooms & Guests",
                    style: TextStyle(color: Colors.grey, fontSize: 11.sp),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      HugeIcon(icon: HugeIcons.strokeRoundedUserGroup, color: AppColors.seed, size: 16.sp),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: ValueListenableBuilder<List<HotelRoomFormHelper>>(
                          valueListenable: hotelRooms,
                          builder: (context, rooms, _) {
                            final totalGuests = rooms.fold(0, (sum, room) => sum + room.adults + room.children + room.infants);
                            final roomsCount = rooms.length;
                            return Text(
                              "$roomsCount Room, $totalGuests Guest",
                              style: TextStyle(color: Colors.black87, fontSize: 12.sp, fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChips() {
    final chips = ["Free cancellation", "Best price guarantee", "No booking fees"];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Wrap(
        spacing: 10.w,
        runSpacing: 10.h,
        children: chips.map((label) {
          return Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 4, offset: const Offset(0, 2))],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_rounded, color: AppColors.seed, size: 14.sp),
                SizedBox(width: 6.w),
                Text(
                  label,
                  style: TextStyle(color: Colors.grey.shade800, fontSize: 11.sp, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
