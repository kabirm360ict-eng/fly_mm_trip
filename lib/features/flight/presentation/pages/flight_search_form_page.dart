import 'package:fly_mm_trip/core/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/widgets/booking_countdown_service.dart';
import '../manager/flight_search_state_manager.dart';
import '../widgets/traveler_class_bottom_sheet.dart';
import '../widgets/airport_search_bottom_sheet.dart';
import '../widgets/swap_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/flight_search/flight_search_bloc.dart';
import '../widgets/most_popular_destinations_section.dart';
import '../../../../core/utilities/ticket_painter.dart';

class FlightSearchFormPage extends StatefulWidget {
  const FlightSearchFormPage({super.key});

  @override
  State<FlightSearchFormPage> createState() => _FlightSearchFormPageState();
}

class _FlightSearchFormPageState extends State<FlightSearchFormPage> {
  final ValueNotifier<int> _selectedTripType = ValueNotifier(0); // 0: One Way, 1: Round Trip, 2: Multi City

  final ValueNotifier<String> fromCity = ValueNotifier("Dhaka");
  final ValueNotifier<String> fromCode = ValueNotifier("DAC");
  final ValueNotifier<String> toCity = ValueNotifier("Kuala Lumpur");
  final ValueNotifier<String> toCode = ValueNotifier("KUL");

  final ValueNotifier<DateTime> departureDate = ValueNotifier(DateTime.now().add(const Duration(days: 1)));
  final ValueNotifier<int> adultsCount = ValueNotifier(1);
  final ValueNotifier<int> childrenCount = ValueNotifier(0);
  final ValueNotifier<int> infantsCount = ValueNotifier(0);
  final ValueNotifier<String> travelClass = ValueNotifier("Economy");
  final ValueNotifier<List<int?>> childAges = ValueNotifier([]);
  final ValueNotifier<String> selectedFareType = ValueNotifier("Regular Fare");

  late final ValueNotifier<List<MultiCityLeg>> multiCityLegs;
  late final FlightSearchStateManager stateManager;

  @override
  void initState() {
    super.initState();
    multiCityLegs = ValueNotifier([
      MultiCityLeg(from: fromCity.value, fromCode: fromCode.value, to: toCity.value, toCode: toCode.value, date: departureDate.value),
      MultiCityLeg(
        from: toCity.value,
        fromCode: toCode.value,
        to: "Select Destination",
        toCode: "",
        date: departureDate.value.add(const Duration(days: 2)),
      ),
    ]);

    stateManager = FlightSearchStateManager(initialDate: departureDate.value, multiCityLegs: multiCityLegs);

    departureDate.addListener(() {
      final depDate = DateTime(departureDate.value.year, departureDate.value.month, departureDate.value.day);
      final retDate = DateTime(stateManager.returnDate.value.year, stateManager.returnDate.value.month, stateManager.returnDate.value.day);

      if (depDate.isAfter(retDate)) {
        stateManager.returnDate.value = depDate.add(const Duration(days: 2));
      }
    });
  }

  @override
  void dispose() {
    _selectedTripType.dispose();
    stateManager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'Search Flights', backgroundColor: AppColors.seed, isDarkTheme: true),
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
                _buildTripTypeSelector(),
                SizedBox(height: 20.h),
                _buildSearchForm(),
                SizedBox(height: 24.h),
                PopularFlightRoutes(
                  departureDateNotifier: departureDate,
                  onRouteSelected: (fCode, tCode, tCity) {
                    fromCode.value = fCode;
                    fromCity.value = "Dhaka";
                    toCode.value = tCode;
                    toCity.value = tCity;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTripTypeSelector() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Container(
        height: 50.h,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30.r)),
        child: ValueListenableBuilder<int>(
          valueListenable: _selectedTripType,
          builder: (context, tripType, _) {
            return Row(
              children: [
                _buildTripTypeItem("One Way", 0, tripType),
                _buildTripTypeItem("Round Trip", 1, tripType),
                _buildTripTypeItem("Multi City", 2, tripType),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTripTypeItem(String title, int index, int currentTripType) {
    bool isSelected = currentTripType == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          _selectedTripType.value = index;
        },
        child: Container(
          margin: EdgeInsets.all(4.w),
          decoration: BoxDecoration(color: isSelected ? AppColors.seed : Colors.transparent, borderRadius: BorderRadius.circular(30.r)),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black54,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              fontSize: 14.sp,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchForm() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: ValueListenableBuilder<int>(
        valueListenable: _selectedTripType,
        builder: (context, tripType, _) {
          return CustomPaint(
            painter: TicketPainter(isMultiCity: tripType == 2),
            child: Container(
              padding: EdgeInsets.all(16.w),
              child: Column(
                children: [
                  if (tripType == 2) _buildMultiCityLocations() else _buildNormalLocations(),
                  SizedBox(height: 16.h),
                  if (tripType != 2) ...[_buildDateFields(tripType), SizedBox(height: 12.h)],
                  _buildTravelerAndClassField(),
                  SizedBox(height: 16.h),
                  ElevatedButton(
                    onPressed: () async {
                      if (tripType == 2) {
                        for (int i = 0; i < multiCityLegs.value.length; i++) {
                          final leg = multiCityLegs.value[i];
                          if (leg.fromCode.isEmpty || leg.from.isEmpty || leg.from == "Select Origin" || leg.fromCode == "Select") {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Please select origin for Flight ${i + 1}'),
                                backgroundColor: AppColors.seed,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                              ),
                            );
                            return;
                          }
                          if (leg.toCode.isEmpty || leg.to.isEmpty || leg.to == "Select Destination" || leg.toCode == "Select") {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Please select destination for Flight ${i + 1}'),
                                backgroundColor: AppColors.seed,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                              ),
                            );
                            return;
                          }
                        }
                      } else {
                        if (fromCode.value.isEmpty || fromCity.value == "Select Origin") {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Please select an origin'),
                              backgroundColor: AppColors.seed,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                            ),
                          );
                          return;
                        }
                        if (toCode.value.isEmpty || toCity.value == "Select Destination") {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Please select a destination'),
                              backgroundColor: AppColors.seed,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                            ),
                          );
                          return;
                        }
                      }

                      final bloc = context.read<FlightSearchBloc>();

                      List<Map<String, dynamic>> multiLegs = [];
                      if (tripType == 2) {
                        multiLegs = multiCityLegs.value
                            .map((leg) => {'fromCode': leg.fromCode, 'toCode': leg.toCode, 'departureDate': leg.date.toIso8601String()})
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
                          childAges: childAges.value.whereType<int>().toList(), // filter nulls just in case
                          fareType: selectedFareType.value,
                        ),
                      );

                      BookingCountdownService.instance.stop();

                      await Navigator.pushNamed(context, AppRoutes.flightSearchResultPage);

                      // When returning to this page, ensure timer is stopped
                      BookingCountdownService.instance.stop();
                    },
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
                  SizedBox(height: 16.h),
                  _buildFareTypeSelector(),
                ],
              ),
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
            ValueListenableBuilder(
              valueListenable: fromCity,
              builder: (context, val, _) => ValueListenableBuilder(
                valueListenable: fromCode,
                builder: (context, codeVal, _) => _buildLocationField(
                  label: "From",
                  code: codeVal.isNotEmpty ? codeVal : "SEL",
                  city: val.isNotEmpty ? val : "Select Origin",
                  isDeparture: true,
                  onTap: () {
                    AirportSearchBottomSheet.show(
                      context,
                      title: "Select Origin",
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
            Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: Divider(color: Colors.grey.shade200, height: 1),
            ),
            ValueListenableBuilder(
              valueListenable: toCity,
              builder: (context, val, _) => ValueListenableBuilder(
                valueListenable: toCode,
                builder: (context, codeVal, _) => _buildLocationField(
                  label: "To",
                  code: codeVal.isNotEmpty ? codeVal : "SEL",
                  city: val.isNotEmpty ? val : "Select Destination",
                  isDeparture: false,
                  onTap: () {
                    AirportSearchBottomSheet.show(
                      context,
                      title: "Select Destination",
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
          right: 10.w,
          child: SwapButton(
            onTap: () => stateManager.swapLocations(fromCity: fromCity, fromCode: fromCode, toCity: toCity, toCode: toCode),
          ),
        ),
      ],
    );
  }

  Widget _buildMultiCityLocations() {
    return ValueListenableBuilder<List<MultiCityLeg>>(
      valueListenable: multiCityLegs,
      builder: (context, legs, _) {
        return Column(
          children: [
            ...legs.asMap().entries.map((entry) {
              int idx = entry.key;
              MultiCityLeg leg = entry.value;
              return Container(
                margin: EdgeInsets.only(bottom: 16.h),
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade200),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Flight ${idx + 1}",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
                        ),
                        if (idx > 1)
                          GestureDetector(
                            onTap: () => stateManager.removeMultiCityLeg(idx),
                            child: Icon(Icons.close, size: 20.sp, color: Colors.red),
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
                                title: "Select Origin",
                                excludeCode: leg.toCode,
                                onSelect: (city, code) {
                                  final newLeg = MultiCityLeg(from: city, fromCode: code, to: leg.to, toCode: leg.toCode, date: leg.date);
                                  stateManager.updateMultiCityLeg(idx, newLeg);
                                },
                              );
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  leg.fromCode.isEmpty ? "Select" : leg.fromCode,
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp),
                                ),
                                Text(
                                  leg.from.isEmpty ? "Select Origin" : leg.from,
                                  style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                                ),
                              ],
                            ),
                          ),
                        ),
                        RotatedBox(quarterTurns: 1, child: SwapButton(onTap: () => stateManager.swapMultiCityLocations(idx))),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              AirportSearchBottomSheet.show(
                                context,
                                title: "Select Destination",
                                excludeCode: leg.fromCode,
                                onSelect: (city, code) {
                                  final newLeg = MultiCityLeg(from: leg.from, fromCode: leg.fromCode, to: city, toCode: code, date: leg.date);
                                  stateManager.updateMultiCityLeg(idx, newLeg);
                                },
                              );
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  leg.toCode.isEmpty ? "Select" : leg.toCode,
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp),
                                ),
                                Text(
                                  leg.to.isEmpty ? "Select Destination" : leg.to,
                                  style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    Divider(color: Colors.grey.shade200, height: 20.h),
                    GestureDetector(
                      onTap: () => stateManager.selectMultiCityDate(idx, context),
                      child: Row(
                        children: [
                          HugeIcon(icon: HugeIcons.strokeRoundedCalendar01, color: AppColors.seed, size: 20.sp),
                          SizedBox(width: 10.w),
                          Text(
                            DateFormat('EEE, d MMM yyyy').format(leg.date),
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.sp),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
            if (legs.length < 6)
              TextButton.icon(
                onPressed: () => stateManager.addMultiCityLeg(),
                icon: Icon(Icons.add_circle_outline, color: AppColors.seed),
                label: Text(
                  "Add Flight",
                  style: TextStyle(color: AppColors.seed, fontWeight: FontWeight.bold),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildLocationField({
    required String label,
    required String code,
    required String city,
    required bool isDeparture,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey, fontSize: 12.sp),
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              HugeIcon(
                icon: isDeparture ? HugeIcons.strokeRoundedAirplaneTakeOff01 : HugeIcons.strokeRoundedAirplaneLanding01,
                color: Colors.black87,
                size: 20.sp,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Row(
                  children: [
                    Text(
                      code,
                      style: TextStyle(color: Colors.black, fontSize: 16.sp, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        city,
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13.sp),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDateFields([int tripType = 0]) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => stateManager.selectDatePicker(context, departureDate),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade200),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Departure",
                    style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      HugeIcon(icon: HugeIcons.strokeRoundedCalendar01, color: AppColors.seed, size: 18.sp),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: ValueListenableBuilder<DateTime>(
                          valueListenable: departureDate,
                          builder: (context, date, _) {
                            return Text(
                              DateFormat('EEE, d MMM yy').format(date),
                              style: TextStyle(color: Colors.black87, fontSize: 13.sp, fontWeight: FontWeight.w600),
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
        if (tripType == 1) ...[
          SizedBox(width: 12.w),
          Expanded(
            child: GestureDetector(
              onTap: () => stateManager.selectDatePicker(context, stateManager.returnDate, minDate: departureDate.value),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade200),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Return",
                      style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        HugeIcon(icon: HugeIcons.strokeRoundedCalendar01, color: AppColors.seed, size: 18.sp),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: ValueListenableBuilder<DateTime>(
                            valueListenable: stateManager.returnDate,
                            builder: (context, date, _) {
                              return Text(
                                DateFormat('EEE, d MMM yy').format(date),
                                style: TextStyle(color: Colors.black87, fontSize: 13.sp, fontWeight: FontWeight.w600),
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
      ],
    );
  }

  Widget _buildTravelerAndClassField() {
    return GestureDetector(
      onTap: () {
        TravelerClassBottomSheet.show(
          context,
          adultsCount: adultsCount,
          childrenCount: childrenCount,
          infantsCount: infantsCount,
          travelClass: travelClass,
          childAges: childAges,
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Travellers & Class",
              style: TextStyle(color: Colors.grey, fontSize: 12.sp),
            ),
            SizedBox(height: 4.h),
            Row(
              children: [
                HugeIcon(icon: HugeIcons.strokeRoundedUserGroup, color: AppColors.seed, size: 18.sp),
                SizedBox(width: 8.w),
                Expanded(
                  child: AnimatedBuilder(
                    animation: Listenable.merge([adultsCount, childrenCount, infantsCount, travelClass]),
                    builder: (context, _) {
                      int total = adultsCount.value + childrenCount.value + infantsCount.value;
                      return Text(
                        "$total Pax, ${travelClass.value}",
                        style: TextStyle(color: Colors.black87, fontSize: 13.sp, fontWeight: FontWeight.w600),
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
    );
  }

  Widget _buildFareTypeSelector() {
    final fareTypes = ["Regular Fare", "Student Fare", "Umrah Fare"];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Fare Type",
          style: TextStyle(color: Colors.black87, fontSize: 14.sp, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 10.h),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ValueListenableBuilder<String>(
            valueListenable: selectedFareType,
            builder: (context, currentFare, _) {
              return Row(
                children: fareTypes.map((fare) {
                  bool isSelected = currentFare == fare;
                  return GestureDetector(
                    onTap: () => selectedFareType.value = fare,
                    child: Container(
                      margin: EdgeInsets.only(right: 8.w),
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.seed.withValues(alpha: 0.1) : Colors.transparent,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(color: isSelected ? AppColors.seed : Colors.grey.shade300),
                      ),
                      child: Text(
                        fare,
                        style: TextStyle(
                          color: isSelected ? AppColors.seed : Colors.grey.shade600,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          fontSize: 12.sp,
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
