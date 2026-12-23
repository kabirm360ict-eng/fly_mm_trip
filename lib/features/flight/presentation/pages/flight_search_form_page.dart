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
import '../../../../core/widgets/booking_countdown_service.dart';
import '../bloc/flight_search/flight_search_bloc.dart';
import '../manager/flight_search_state_manager.dart';
import '../widgets/airport_search_bottom_sheet.dart';
import '../widgets/most_popular_destinations_section.dart';
import '../widgets/swap_button.dart';
import '../widgets/traveler_class_bottom_sheet.dart';

class FlightSearchFormPage extends StatefulWidget {
  const FlightSearchFormPage({super.key});

  @override
  State<FlightSearchFormPage> createState() => _FlightSearchFormPageState();
}

class _FlightSearchFormPageState extends State<FlightSearchFormPage> {
  final ValueNotifier<int> _selectedTripType = ValueNotifier(0); // 0: One Way, 1: Round Trip, 2: Multi City

  final ValueNotifier<String> fromCity = ValueNotifier('Dhaka');
  final ValueNotifier<String> fromCode = ValueNotifier('DAC');
  final ValueNotifier<String> toCity = ValueNotifier('Kuala Lumpur');
  final ValueNotifier<String> toCode = ValueNotifier('KUL');

  final ValueNotifier<DateTime> departureDate = ValueNotifier(DateTime.now().add(const Duration(days: 1)));
  final ValueNotifier<int> adultsCount = ValueNotifier(1);
  final ValueNotifier<int> childrenCount = ValueNotifier(0);
  final ValueNotifier<int> infantsCount = ValueNotifier(0);
  final ValueNotifier<String> travelClass = ValueNotifier('Economy');
  final ValueNotifier<List<int?>> childAges = ValueNotifier([]);
  final ValueNotifier<String> selectedFareType = ValueNotifier('Regular Fare');

  late final ValueNotifier<List<MultiCityLeg>> multiCityLegs;
  late final FlightSearchStateManager stateManager;

  @override
  void initState() {
    super.initState();
    multiCityLegs = ValueNotifier([
      MultiCityLeg(
        from: fromCity.value,
        fromCode: fromCode.value,
        to: toCity.value,
        toCode: toCode.value,
        date: departureDate.value,
      ),
      MultiCityLeg(
        from: toCity.value,
        fromCode: toCode.value,
        to: 'Select Destination',
        toCode: '',
        date: departureDate.value.add(const Duration(days: 2)),
      ),
    ]);

    stateManager = FlightSearchStateManager(
      initialDate: departureDate.value,
      multiCityLegs: multiCityLegs,
    );

    departureDate.addListener(() {
      final depDate = DateTime(departureDate.value.year, departureDate.value.month, departureDate.value.day);
      final retDate = DateTime(
        stateManager.returnDate.value.year,
        stateManager.returnDate.value.month,
        stateManager.returnDate.value.day,
      );

      if (depDate.isAfter(retDate)) {
        stateManager.returnDate.value = depDate.add(const Duration(days: 2));
      }
    });
  }

  @override
  void dispose() {
    _selectedTripType.dispose();
    fromCity.dispose();
    fromCode.dispose();
    toCity.dispose();
    toCode.dispose();
    departureDate.dispose();
    adultsCount.dispose();
    childrenCount.dispose();
    infantsCount.dispose();
    travelClass.dispose();
    childAges.dispose();
    selectedFareType.dispose();
    multiCityLegs.dispose();
    stateManager.dispose();
    super.dispose();
  }

  void _showValidationSnackBar(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error_outline_rounded, color: AppColors.surface, size: 18.sp),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  message,
                  style: GoogleFonts.montserrat(
                    color: AppColors.surface,
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w500,
                  ),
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
  }

  Future<void> _onSearchPressed(int tripType) async {
    FocusScope.of(context).unfocus();
    if (tripType == 2) {
      for (int i = 0; i < multiCityLegs.value.length; i++) {
        final leg = multiCityLegs.value[i];
        if (leg.fromCode.isEmpty || leg.from.isEmpty || leg.from == 'Select Origin' || leg.fromCode == 'Select') {
          _showValidationSnackBar('Please select origin for Flight ${i + 1}');
          return;
        }
        if (leg.toCode.isEmpty || leg.to.isEmpty || leg.to == 'Select Destination' || leg.toCode == 'Select') {
          _showValidationSnackBar('Please select destination for Flight ${i + 1}');
          return;
        }
      }
    } else {
      if (fromCode.value.isEmpty || fromCity.value == 'Select Origin') {
        _showValidationSnackBar('Please select an origin airport');
        return;
      }
      if (toCode.value.isEmpty || toCity.value == 'Select Destination') {
        _showValidationSnackBar('Please select a destination airport');
        return;
      }
    }

    HapticFeedback.lightImpact();
    final bloc = context.read<FlightSearchBloc>();

    List<Map<String, dynamic>> multiLegs = [];
    if (tripType == 2) {
      multiLegs = multiCityLegs.value
          .map((leg) => {
                'fromCode': leg.fromCode,
                'toCode': leg.toCode,
                'departureDate': leg.date.toIso8601String(),
              })
          .toList();
    }

    bloc.add(
      GetFlightSearchEvent(
        tripType: tripType,
        fromCode: fromCode.value,
        toCode: toCode.value,
        departureDate: departureDate.value,
        returnDate: tripType == 1 ? stateManager.returnDate.value : null,
        multiCityLegs: multiLegs,
        adults: adultsCount.value,
        children: childrenCount.value,
        infants: infantsCount.value,
        seatClass: travelClass.value,
        childAges: childAges.value.whereType<int>().toList(),
        fareType: selectedFareType.value,
      ),
    );

    BookingCountdownService.instance.stop();
    await Navigator.pushNamed(context, AppRoutes.flightSearchResultPage);
    BookingCountdownService.instance.stop();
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
              // Unified Fly MM Trip Deep Navy Hero Band
              Container(
                width: double.infinity,
                height: 270.h,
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTopBar(),
                    SizedBox(height: 14.h),
                    _buildTripTypeSelector(),
                    SizedBox(height: 16.h),
                    _buildSearchForm(),
                    SizedBox(height: 24.h),
                    PopularFlightRoutes(
                      departureDateNotifier: departureDate,
                      onRouteSelected: (fCode, tCode, tCity) {
                        fromCode.value = fCode;
                        fromCity.value = 'Dhaka';
                        toCode.value = tCode;
                        toCity.value = tCity;
                      },
                    ),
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
              'Search Flights',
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

  Widget _buildTripTypeSelector() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      child: Container(
        height: 46.h,
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(28.r),
          border: Border.all(color: AppColors.surface.withValues(alpha: 0.16), width: 1.0),
        ),
        child: ValueListenableBuilder<int>(
          valueListenable: _selectedTripType,
          builder: (context, tripType, _) {
            return Row(
              children: [
                _buildTripTypeItem('One Way', 0, tripType),
                _buildTripTypeItem('Round Trip', 1, tripType),
                _buildTripTypeItem('Multi City', 2, tripType),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTripTypeItem(String title, int index, int currentTripType) {
    final isSelected = currentTripType == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          _selectedTripType.value = index;
        },
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.seed : Colors.transparent,
            borderRadius: BorderRadius.circular(24.r),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: GoogleFonts.montserrat(
              color: isSelected ? AppColors.surface : AppColors.surface.withValues(alpha: 0.80),
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 12.5.sp,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchForm() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      child: ValueListenableBuilder<int>(
        valueListenable: _selectedTripType,
        builder: (context, tripType, _) {
          return Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22.r),
              border: Border.all(color: AppColors.border, width: 1.0),
              boxShadow: [
                BoxShadow(
                  color: AppColors.textPrimary.withValues(alpha: 0.08),
                  blurRadius: 22,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (tripType == 2) _buildMultiCityLocations() else _buildNormalLocations(),
                SizedBox(height: 12.h),
                if (tripType != 2) ...[
                  _buildDateFields(tripType),
                  SizedBox(height: 12.h),
                ],
                _buildTravelerAndClassField(),
                SizedBox(height: 16.h),
                _buildFareTypeSelector(),
                SizedBox(height: 18.h),
                SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: ElevatedButton.icon(
                    onPressed: () => _onSearchPressed(tripType),
                    icon: Icon(Icons.search_rounded, color: AppColors.surface, size: 20.sp),
                    label: Text(
                      'Search Flights',
                      style: GoogleFonts.montserrat(
                        color: AppColors.surface,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.seed,
                      foregroundColor: AppColors.surface,
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildNormalLocations() {
    return Stack(
      alignment: Alignment.centerRight,
      children: [
        Column(
          children: [
            ValueListenableBuilder<String>(
              valueListenable: fromCity,
              builder: (context, val, _) => ValueListenableBuilder<String>(
                valueListenable: fromCode,
                builder: (context, codeVal, _) => _buildLocationTile(
                  label: 'From',
                  code: codeVal.isNotEmpty ? codeVal : 'SEL',
                  city: val.isNotEmpty ? val : 'Select Origin',
                  isDeparture: true,
                  onTap: () {
                    AirportSearchBottomSheet.show(
                      context,
                      title: 'Select Origin',
                      excludeCode: toCode.value,
                      onSelect: (city, code) {
                        fromCity.value = city;
                        fromCode.value = code;
                      },
                    );
                  },
                ),
              ),
            ),
            SizedBox(height: 8.h),
            ValueListenableBuilder<String>(
              valueListenable: toCity,
              builder: (context, val, _) => ValueListenableBuilder<String>(
                valueListenable: toCode,
                builder: (context, codeVal, _) => _buildLocationTile(
                  label: 'To',
                  code: codeVal.isNotEmpty ? codeVal : 'SEL',
                  city: val.isNotEmpty ? val : 'Select Destination',
                  isDeparture: false,
                  onTap: () {
                    AirportSearchBottomSheet.show(
                      context,
                      title: 'Select Destination',
                      excludeCode: fromCode.value,
                      onSelect: (city, code) {
                        toCity.value = city;
                        toCode.value = code;
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
        Positioned(
          right: 12.w,
          child: SwapButton(
            onTap: () {
              HapticFeedback.selectionClick();
              stateManager.swapLocations(
                fromCity: fromCity,
                fromCode: fromCode,
                toCity: toCity,
                toCode: toCode,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLocationTile({
    required String label,
    required String code,
    required String city,
    required bool isDeparture,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.scaffoldBg,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(14.w, 11.h, 52.w, 11.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.border, width: 1.0),
          ),
          child: Row(
            children: [
              Container(
                width: 34.w,
                height: 34.w,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: AppColors.borderLight, width: 1.0),
                ),
                alignment: Alignment.center,
                child: HugeIcon(
                  icon: isDeparture
                      ? HugeIcons.strokeRoundedAirplaneTakeOff01
                      : HugeIcons.strokeRoundedAirplaneLanding01,
                  color: AppColors.textPrimary,
                  size: 18.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label.toUpperCase(),
                      style: GoogleFonts.montserrat(
                        color: AppColors.textSecondary,
                        fontSize: 9.5.sp,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.7,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          code,
                          style: GoogleFonts.montserrat(
                            color: AppColors.textPrimary,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            city,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.montserrat(
                              color: AppColors.textSecondary,
                              fontSize: 12.5.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMultiCityLocations() {
    return ValueListenableBuilder<List<MultiCityLeg>>(
      valueListenable: multiCityLegs,
      builder: (context, legs, _) {
        return Column(
          children: [
            ...legs.asMap().entries.map((entry) {
              final idx = entry.key;
              final leg = entry.value;
              return Container(
                margin: EdgeInsets.only(bottom: 12.h),
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: AppColors.scaffoldBg,
                  border: Border.all(color: AppColors.border, width: 1.0),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'FLIGHT ${idx + 1}',
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.w700,
                            fontSize: 10.5.sp,
                            color: AppColors.textSecondary,
                            letterSpacing: 0.8,
                          ),
                        ),
                        if (idx > 1)
                          GestureDetector(
                            onTap: () => stateManager.removeMultiCityLeg(idx),
                            child: Icon(Icons.close_rounded, size: 18.sp, color: AppColors.seed),
                          ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              AirportSearchBottomSheet.show(
                                context,
                                title: 'Select Origin',
                                excludeCode: leg.toCode,
                                onSelect: (city, code) {
                                  stateManager.updateMultiCityLeg(
                                    idx,
                                    MultiCityLeg(from: city, fromCode: code, to: leg.to, toCode: leg.toCode, date: leg.date),
                                  );
                                },
                              );
                            },
                            behavior: HitTestBehavior.opaque,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  leg.fromCode.isEmpty ? 'Select' : leg.fromCode,
                                  style: GoogleFonts.montserrat(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16.sp,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  leg.from.isEmpty ? 'Select Origin' : leg.from,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.montserrat(color: AppColors.textSecondary, fontSize: 11.5.sp),
                                ),
                              ],
                            ),
                          ),
                        ),
                        RotatedBox(
                          quarterTurns: 1,
                          child: SwapButton(onTap: () => stateManager.swapMultiCityLocations(idx)),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              AirportSearchBottomSheet.show(
                                context,
                                title: 'Select Destination',
                                excludeCode: leg.fromCode,
                                onSelect: (city, code) {
                                  stateManager.updateMultiCityLeg(
                                    idx,
                                    MultiCityLeg(from: leg.from, fromCode: leg.fromCode, to: city, toCode: code, date: leg.date),
                                  );
                                },
                              );
                            },
                            behavior: HitTestBehavior.opaque,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  leg.toCode.isEmpty ? 'Select' : leg.toCode,
                                  style: GoogleFonts.montserrat(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16.sp,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  leg.to.isEmpty ? 'Select Destination' : leg.to,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.montserrat(color: AppColors.textSecondary, fontSize: 11.5.sp),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    Divider(color: AppColors.border, height: 18.h),
                    GestureDetector(
                      onTap: () => stateManager.selectMultiCityDate(idx, context),
                      behavior: HitTestBehavior.opaque,
                      child: Row(
                        children: [
                          HugeIcon(icon: HugeIcons.strokeRoundedCalendar01, color: AppColors.seed, size: 18.sp),
                          SizedBox(width: 8.w),
                          Text(
                            DateFormat('EEE, d MMM yyyy').format(leg.date),
                            style: GoogleFonts.montserrat(
                              fontWeight: FontWeight.w600,
                              fontSize: 13.sp,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
            if (legs.length < 6)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => stateManager.addMultiCityLeg(),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.seed,
                    padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
                  ),
                  icon: Icon(Icons.add_circle_outline_rounded, size: 18.sp, color: AppColors.seed),
                  label: Text(
                    'Add Flight',
                    style: GoogleFonts.montserrat(color: AppColors.seed, fontWeight: FontWeight.w700, fontSize: 12.5.sp),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildDateFields([int tripType = 0]) {
    return Row(
      children: [
        Expanded(
          child: _buildMetaTile(
            label: 'Departure',
            icon: HugeIcons.strokeRoundedCalendar01,
            onTap: () => stateManager.selectDatePicker(context, departureDate),
            valueBuilder: ValueListenableBuilder<DateTime>(
              valueListenable: departureDate,
              builder: (context, date, _) => Text(
                DateFormat('EEE, d MMM yy').format(date),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.montserrat(
                  color: AppColors.textPrimary,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        if (tripType == 1) ...[
          SizedBox(width: 10.w),
          Expanded(
            child: _buildMetaTile(
              label: 'Return',
              icon: HugeIcons.strokeRoundedCalendar01,
              onTap: () => stateManager.selectDatePicker(context, stateManager.returnDate, minDate: departureDate.value),
              valueBuilder: ValueListenableBuilder<DateTime>(
                valueListenable: stateManager.returnDate,
                builder: (context, date, _) => Text(
                  DateFormat('EEE, d MMM yy').format(date),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.montserrat(
                    color: AppColors.textPrimary,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTravelerAndClassField() {
    return _buildMetaTile(
      label: 'Travellers & Class',
      icon: HugeIcons.strokeRoundedUserGroup,
      onTap: () {
        TravelerClassBottomSheet.show(
          context,
          adultsCount: adultsCount,
          childrenCount: childrenCount,
          infantsCount: infantsCount,
          travelClass: travelClass,
          childAges: childAges,
          isStudentFare: selectedFareType.value == 'Student Fare',
        );
      },
      valueBuilder: AnimatedBuilder(
        animation: Listenable.merge([adultsCount, childrenCount, infantsCount, travelClass]),
        builder: (context, _) {
          final total = adultsCount.value + childrenCount.value + infantsCount.value;
          return Text(
            '$total Pax  •  ${travelClass.value}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.montserrat(
              color: AppColors.textPrimary,
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
            ),
          );
        },
      ),
    );
  }

  Widget _buildMetaTile({
    required String label,
    required List<List<dynamic>> icon,
    required VoidCallback onTap,
    required Widget valueBuilder,
  }) {
    return Material(
      color: AppColors.scaffoldBg,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.border, width: 1.0),
          ),
          child: Row(
            children: [
              HugeIcon(icon: icon, color: AppColors.seed, size: 18.sp),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label.toUpperCase(),
                      style: GoogleFonts.montserrat(
                        color: AppColors.textSecondary,
                        fontSize: 9.5.sp,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    valueBuilder,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFareTypeSelector() {
    const fareTypes = ['Regular Fare', 'Student Fare', 'Umrah Fare'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'FARE TYPE',
          style: GoogleFonts.montserrat(
            color: AppColors.textSecondary,
            fontSize: 10.sp,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        SizedBox(height: 8.h),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ValueListenableBuilder<String>(
            valueListenable: selectedFareType,
            builder: (context, currentFare, _) {
              return Row(
                children: fareTypes.map((fare) {
                  final isSelected = currentFare == fare;
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      selectedFareType.value = fare;
                      if (fare == 'Student Fare') {
                        childrenCount.value = 0;
                        infantsCount.value = 0;
                        childAges.value = [];
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: EdgeInsets.only(right: 8.w),
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.seedLight : AppColors.surface,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: isSelected ? AppColors.seed : AppColors.border,
                          width: 1.0,
                        ),
                      ),
                      child: Text(
                        fare,
                        style: GoogleFonts.montserrat(
                          color: isSelected ? AppColors.seed : AppColors.textSecondary,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          fontSize: 10.5.sp,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ),
      ],
    );
  }
}
