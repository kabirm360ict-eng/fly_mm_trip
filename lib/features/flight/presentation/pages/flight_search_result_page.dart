import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../../../../core/widgets/booking_countdown_service.dart';
import '../../domain/entities/flight_search_sse_response_entities.dart';
import '../bloc/airport/airport_bloc.dart';
import '../bloc/flight_search/flight_search_bloc.dart';
import '../widgets/airport_search_bottom_sheet.dart';
import '../widgets/dashed_line_painter.dart';
import '../widgets/flight_card.dart';
import '../widgets/flight_card_shimmer.dart';
import '../widgets/flight_countdown_timer.dart';
import '../widgets/flight_empty_state.dart';
import '../widgets/flight_filter_bottom_sheet.dart';

class FlightSearchResultPage extends StatefulWidget {
  const FlightSearchResultPage({super.key});

  @override
  State<FlightSearchResultPage> createState() => _FlightSearchResultPageState();
}

class _FlightSearchResultPageState extends State<FlightSearchResultPage> {
  final ValueNotifier<String> _selectedFilter = ValueNotifier('Cheapest');
  final ValueNotifier<Map<String, dynamic>?> _appliedFilters = ValueNotifier(null);
  FlightSearchBloc get _bloc => context.read<FlightSearchBloc>();

  @override
  void dispose() {
    _selectedFilter.dispose();
    _appliedFilters.dispose();
    super.dispose();
  }

  void _onTimerRefresh() {
    if (_bloc.lastSearchEvent != null) {
      _bloc.add(_bloc.lastSearchEvent!);
    }
  }

  void _onChangeLocation({required bool isDeparture}) {
    final currentEvent = _bloc.lastSearchEvent;

    String? excludeCode;
    if (currentEvent != null) {
      if (currentEvent.tripType == 2 && currentEvent.multiCityLegs.isNotEmpty) {
        excludeCode = isDeparture
            ? currentEvent.multiCityLegs.last['toCode']?.toString()
            : currentEvent.multiCityLegs.first['fromCode']?.toString();
      } else {
        excludeCode = isDeparture ? currentEvent.toCode : currentEvent.fromCode;
      }
    }

    AirportSearchBottomSheet.show(
      context,
      title: isDeparture ? 'Select Origin' : 'Select Destination',
      excludeCode: excludeCode,
      onSelect: (city, code) {
        if (code.isEmpty || currentEvent == null) return;
        if (isDeparture && currentEvent.fromCode == code) return;
        if (!isDeparture && currentEvent.toCode == code) return;

        final updatedLegs = List<Map<String, dynamic>>.from(currentEvent.multiCityLegs);
        if (currentEvent.tripType == 2 && updatedLegs.isNotEmpty) {
          if (isDeparture) {
            updatedLegs[0] = Map<String, dynamic>.from(updatedLegs[0])..['fromCode'] = code;
          } else {
            updatedLegs[updatedLegs.length - 1] = Map<String, dynamic>.from(updatedLegs.last)..['toCode'] = code;
          }
        }

        _appliedFilters.value = null;
        BookingCountdownService.instance.stop();

        _bloc.add(
          GetFlightSearchEvent(
            tripType: currentEvent.tripType,
            fromCode: isDeparture ? code : currentEvent.fromCode,
            toCode: !isDeparture ? code : currentEvent.toCode,
            departureDate: currentEvent.departureDate,
            returnDate: currentEvent.returnDate,
            multiCityLegs: updatedLegs,
            adults: currentEvent.adults,
            children: currentEvent.children,
            infants: currentEvent.infants,
            seatClass: currentEvent.seatClass,
            childAges: currentEvent.childAges,
            fareType: currentEvent.fareType,
          ),
        );
      },
    );
  }

  int _countActiveFilters(Map<String, dynamic>? filters) {
    if (filters == null) return 0;
    int count = 0;
    if (filters['priceRange'] != null) count++;
    for (final key in [
      'stops',
      'refundability',
      'airlines',
      'baggages',
      'flightNumbers',
      'arrivalAirports',
      'layoverCities',
      'aircrafts',
    ]) {
      final val = filters[key];
      if (val is Iterable && val.isNotEmpty) count++;
    }
    for (final key in ['departureSchedules', 'arrivalSchedules']) {
      final val = filters[key];
      if (val is Map && val.values.any((v) => v is Iterable && v.isNotEmpty)) {
        count++;
      }
    }
    return count;
  }

  List<FlightSearchSseResponseEntities> _applyFiltersAndSort(
    List<FlightSearchSseResponseEntities> source,
    Map<String, dynamic>? appliedFilters,
    String sortBy,
  ) {
    List<FlightSearchSseResponseEntities> responseList = List.from(source);

    if (appliedFilters != null) {
      responseList = responseList.where((f) {
        // 1. Price
        final price = double.tryParse(f.fare?.payable?.toString() ?? '0') ?? 0.0;
        final RangeValues? priceRange = appliedFilters['priceRange'];
        if (priceRange != null && (price < priceRange.start || price > priceRange.end)) {
          return false;
        }

        // 2. Stops
        final Set<String> stops = appliedFilters['stops'] ?? {};
        if (stops.isNotEmpty) {
          final stopCount = f.flights?.firstOrNull?.stoppage?.toString();
          final stopStr = stopCount == '0' ? 'Non Stop' : '$stopCount Stop(s)';
          if (!stops.contains(stopStr)) return false;
        }

        // 3. Refundability
        final Set<String> ref = appliedFilters['refundability'] ?? {};
        if (ref.isNotEmpty) {
          final isRef = f.refundable == true || f.refundable?.toString().toLowerCase() == 'true';
          final refStr = isRef ? 'Refundable' : 'Non-Refundable';
          if (!ref.contains(refStr)) return false;
        }

        // 4. Airlines
        final Set<String> airlines = appliedFilters['airlines'] ?? {};
        if (airlines.isNotEmpty && !airlines.contains(f.carrierName?.toString() ?? '')) {
          return false;
        }

        // 5. Baggage
        final Set<String> bags = appliedFilters['baggages'] ?? {};
        if (bags.isNotEmpty) {
          final bag = f.availability?.firstOrNull?.segments?.firstOrNull?.passenger?.firstOrNull?.baggageInfo?.toString() ?? '';
          if (!bags.contains(bag)) return false;
        }

        // 6. Flight Numbers
        final Set<String> fn = appliedFilters['flightNumbers'] ?? {};
        if (fn.isNotEmpty) {
          final flightNum = f.flights?.firstOrNull?.options?.firstOrNull?.carrier?.carrierOperatingFlightNumber?.toString() ?? '';
          final carrierCode = f.flights?.firstOrNull?.options?.firstOrNull?.carrier?.carrierOperatingCode?.toString() ?? '';
          if (!fn.contains('$carrierCode $flightNum')) return false;
        }

        // 7. Arrival Airports
        final Set<String> arr = appliedFilters['arrivalAirports'] ?? {};
        if (arr.isNotEmpty) {
          final arrAirport = f.flights?.firstOrNull?.options?.firstOrNull?.arrival?.airportCode?.toString() ?? '';
          if (!arr.contains(arrAirport)) return false;
        }

        // 8. Layover Cities
        final Set<String> layovers = appliedFilters['layoverCities'] ?? {};
        if (layovers.isNotEmpty) {
          bool hasMatchingLayover = false;
          if (f.flights != null) {
            for (final flight in f.flights!) {
              final options = flight.options;
              if (options != null && options.length > 1) {
                for (int i = 0; i < options.length - 1; i++) {
                  final layoverCode = options[i].arrival?.airportCode?.toString().trim();
                  final layoverCity = options[i].arrival?.city?.toString().trim();
                  final layoverAirport = options[i].arrival?.airport?.toString().trim();
                  if (layovers.contains(layoverCode) ||
                      layovers.contains(layoverCity) ||
                      layovers.contains(layoverAirport)) {
                    hasMatchingLayover = true;
                    break;
                  }
                }
              }
              if (hasMatchingLayover) break;
            }
          }
          if (!hasMatchingLayover) return false;
        }

        // 9. Aircraft
        final Set<String> ac = appliedFilters['aircrafts'] ?? {};
        if (ac.isNotEmpty) {
          final aircraft = f.flights?.firstOrNull?.options?.firstOrNull?.carrier?.carrierAircraftName?.toString() ?? '';
          if (!ac.contains(aircraft)) return false;
        }

        // 10. Flight Schedules
        final Map<dynamic, dynamic>? depSchedules = appliedFilters['departureSchedules'];
        if (depSchedules != null && depSchedules.isNotEmpty) {
          for (final entry in depSchedules.entries) {
            final legIdx = int.tryParse(entry.key.toString()) ?? 0;
            final Set<String> selectedSlots = entry.value is Set
                ? Set<String>.from(entry.value)
                : (entry.value is Iterable ? Set<String>.from(entry.value) : {});
            if (selectedSlots.isNotEmpty) {
              if (f.flights == null || f.flights!.length <= legIdx) return false;
              final hour = _parseScheduleHour(f.flights![legIdx].options?.firstOrNull?.departure?.time?.toString());
              if (hour == null || !selectedSlots.contains(_getScheduleSlotForHour(hour))) return false;
            }
          }
        }

        final Map<dynamic, dynamic>? arrSchedules = appliedFilters['arrivalSchedules'];
        if (arrSchedules != null && arrSchedules.isNotEmpty) {
          for (final entry in arrSchedules.entries) {
            final legIdx = int.tryParse(entry.key.toString()) ?? 0;
            final Set<String> selectedSlots = entry.value is Set
                ? Set<String>.from(entry.value)
                : (entry.value is Iterable ? Set<String>.from(entry.value) : {});
            if (selectedSlots.isNotEmpty) {
              if (f.flights == null || f.flights!.length <= legIdx) return false;
              final hour = _parseScheduleHour(f.flights![legIdx].options?.lastOrNull?.arrival?.time?.toString());
              if (hour == null || !selectedSlots.contains(_getScheduleSlotForHour(hour))) return false;
            }
          }
        }

        return true;
      }).toList();
    }

    // Sorting
    if (sortBy == 'Cheapest') {
      responseList.sort((a, b) {
        double getFare(FlightSearchSseResponseEntities e) {
          final p = e.fare?.payable;
          if (p is num) return p.toDouble();
          if (p is String) return double.tryParse(p) ?? double.infinity;
          return double.infinity;
        }
        return getFare(a).compareTo(getFare(b));
      });
    } else if (sortBy == 'Fastest') {
      responseList.sort((a, b) {
        double getDuration(FlightSearchSseResponseEntities e) {
          final mins = e.flights?.firstOrNull?.elapsedTime;
          if (mins is num) return mins.toDouble();
          if (mins is String) return double.tryParse(mins) ?? double.infinity;
          return double.infinity;
        }
        return getDuration(a).compareTo(getDuration(b));
      });
    } else if (sortBy == 'Earliest') {
      responseList.sort((a, b) {
        final tA = a.flights?.firstOrNull?.options?.firstOrNull?.departure?.time?.toString() ?? '23:59';
        final tB = b.flights?.firstOrNull?.options?.firstOrNull?.departure?.time?.toString() ?? '23:59';
        return tA.compareTo(tB);
      });
    }

    return responseList;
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
        body: BlocListener<FlightSearchBloc, FlightSearchState>(
          listener: (context, state) {
            if (state is FlightSearchSuccessState) {
              BookingCountdownService.instance.resetAndRestart(minutes: 20, onRefresh: _onTimerRefresh);
            }
          },
          child: Column(
            children: [
              // 1. Unified Deep Navy Route Header
              BlocBuilder<FlightSearchBloc, FlightSearchState>(
                builder: (context, state) => _buildHeader(context, state),
              ),

              // 2. Clean Filter & Sort Strip
              _buildFiltersRow(),

              // 3. Results Body
              Expanded(
                child: BlocBuilder<FlightSearchBloc, FlightSearchState>(
                  builder: (context, state) {
                    if (state is FlightSearchLoadingState) {
                      return ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 24.h),
                        itemCount: 5,
                        itemBuilder: (context, index) => const FlightCardShimmer(),
                      );
                    } else if (state is FlightSearchFailureState) {
                      return Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 28.w),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 56.w,
                                height: 56.w,
                                decoration: const BoxDecoration(color: AppColors.seedLight, shape: BoxShape.circle),
                                child: Icon(Icons.wifi_off_rounded, color: AppColors.seed, size: 26.sp),
                              ),
                              SizedBox(height: 14.h),
                              Text(
                                'Unable to load flights',
                                style: GoogleFonts.montserrat(
                                  color: AppColors.textPrimary,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 6.h),
                              Text(
                                state.message,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.montserrat(
                                  color: AppColors.textSecondary,
                                  fontSize: 12.5.sp,
                                  height: 1.45,
                                ),
                              ),
                              SizedBox(height: 18.h),
                              ElevatedButton.icon(
                                onPressed: _onTimerRefresh,
                                icon: Icon(Icons.refresh_rounded, size: 18.sp),
                                label: Text(
                                  'Try Again',
                                  style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, fontSize: 13.5.sp),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.seed,
                                  foregroundColor: AppColors.surface,
                                  elevation: 0,
                                  padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 11.h),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    } else if (state is FlightSearchSuccessState) {
                      return AnimatedBuilder(
                        animation: Listenable.merge([_selectedFilter, _appliedFilters]),
                        builder: (context, _) {
                          final appliedFilters = _appliedFilters.value;
                          final responseList = _applyFiltersAndSort(
                            state.flightSearchResponse,
                            appliedFilters,
                            _selectedFilter.value,
                          );

                          if (responseList.isEmpty) {
                            final isFiltered =
                                appliedFilters != null && appliedFilters.values.any((v) => v != null && (v is! Iterable || v.isNotEmpty));

                            final searchEvent = _bloc.lastSearchEvent;
                            String routeText = '';
                            if (searchEvent != null) {
                              if (searchEvent.tripType == 2 && searchEvent.multiCityLegs.isNotEmpty) {
                                final firstFrom = searchEvent.multiCityLegs.first['fromCode']?.toString() ?? 'Origin';
                                final lastTo = searchEvent.multiCityLegs.last['toCode']?.toString() ?? 'Destination';
                                routeText = '$firstFrom ➔ $lastTo';
                              } else {
                                final from = searchEvent.fromCode.isNotEmpty ? searchEvent.fromCode : 'Origin';
                                final to = searchEvent.toCode.isNotEmpty ? searchEvent.toCode : 'Destination';
                                routeText = '$from ➔ $to';
                              }
                            }

                            return FlightEmptyState(
                              isFiltered: isFiltered,
                              routeText: routeText,
                              onResetFilters: () => _appliedFilters.value = null,
                              onRetry: _onTimerRefresh,
                              onModifySearch: () => Navigator.pop(context),
                            );
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Concise count & live indicator strip
                              Padding(
                                padding: EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 8.h),
                                child: Row(
                                  children: [
                                    Text(
                                      '${responseList.length} flight${responseList.length == 1 ? '' : 's'} found',
                                      style: GoogleFonts.montserrat(
                                        color: AppColors.textPrimary,
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const Spacer(),
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
                                      decoration: BoxDecoration(
                                        color: AppColors.success.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(20.r),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 6.w,
                                            height: 6.w,
                                            decoration: const BoxDecoration(
                                              color: AppColors.success,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          SizedBox(width: 5.w),
                                          Text(
                                            'Live fares',
                                            style: GoogleFonts.montserrat(
                                              color: AppColors.success,
                                              fontSize: 10.sp,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: ListView.builder(
                                  physics: const BouncingScrollPhysics(),
                                  padding: EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 24.h),
                                  itemCount: responseList.length,
                                  itemBuilder: (context, index) => FlightCard(entity: responseList[index]),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, FlightSearchState state) {
    final searchEvent = _bloc.lastSearchEvent;
    final isMultiCity = searchEvent?.tripType == 2;

    String depCode = searchEvent?.fromCode.isNotEmpty == true ? searchEvent!.fromCode : 'DEP';
    String arrCode = searchEvent?.toCode.isNotEmpty == true ? searchEvent!.toCode : 'ARR';

    if (searchEvent != null && isMultiCity && searchEvent.multiCityLegs.isNotEmpty) {
      final firstFrom = searchEvent.multiCityLegs.first['fromCode']?.toString();
      final lastTo = searchEvent.multiCityLegs.last['toCode']?.toString();
      if (firstFrom != null && firstFrom.isNotEmpty) depCode = firstFrom;
      if (lastTo != null && lastTo.isNotEmpty) arrCode = lastTo;
    }

    String metaInfo = '';
    if (searchEvent != null) {
      final dateStr = DateFormat('d MMM, yyyy').format(searchEvent.departureDate);
      final totalPax = searchEvent.adults + searchEvent.children + searchEvent.infants;
      metaInfo = '$dateStr  •  ${totalPax > 0 ? totalPax : 1} Pax';
    }

    if (state is FlightSearchSuccessState && state.flightSearchResponse.isNotEmpty) {
      final firstEntity = state.flightSearchResponse.first;
      final options = firstEntity.flights?.firstOrNull?.options;
      depCode = options?.firstOrNull?.departure?.airportCode ?? depCode;
      arrCode = options?.lastOrNull?.arrival?.airportCode ?? arrCode;

      final date = options?.firstOrNull?.departure?.date;
      final dateStr = date != null
          ? DateFormat('d MMM, yyyy').format(date)
          : (searchEvent != null ? DateFormat('d MMM, yyyy').format(searchEvent.departureDate) : '');

      int pax = 0;
      if (firstEntity.passengers != null) {
        for (final p in firstEntity.passengers!) {
          pax += (p.number as num?)?.toInt() ?? 0;
        }
      }
      if (pax == 0 && searchEvent != null) {
        pax = searchEvent.adults + searchEvent.children + searchEvent.infants;
      }
      metaInfo = '$dateStr  •  ${pax > 0 ? pax : 1} Pax'.trim();
    } else if (metaInfo.isEmpty) {
      metaInfo = 'Searching flights...';
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.heroDarkStart, AppColors.heroDarkEnd],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24.r)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.10,
              child: Image.asset(AppImages.bg, fit: BoxFit.cover),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.95, -0.9),
                  radius: 1.15,
                  colors: [
                    AppColors.seed.withValues(alpha: 0.25),
                    AppColors.seed.withValues(alpha: 0.05),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.45, 1.0],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Top row: Back button + Title + Countdown timer
                  Row(
                    children: [
                      Material(
                        color: AppColors.surface.withValues(alpha: 0.14),
                        shape: CircleBorder(
                          side: BorderSide(color: AppColors.surface.withValues(alpha: 0.24), width: 1.0),
                        ),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Navigator.pop(context),
                          child: SizedBox(
                            width: 36.w,
                            height: 36.w,
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: AppColors.surface,
                              size: 15.sp,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Flights',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.montserrat(
                            color: AppColors.surface,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      FlightCountdownTimer(onRefresh: _onTimerRefresh, isDarkTheme: true, autoStart: false),
                    ],
                  ),
                  SizedBox(height: 12.h),

                  // Interactive Route Header
                  if (!isMultiCity)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () => _onChangeLocation(isDeparture: true),
                          behavior: HitTestBehavior.opaque,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                depCode,
                                style: GoogleFonts.montserrat(
                                  color: AppColors.surface,
                                  fontSize: 19.sp,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.surface.withValues(alpha: 0.75), size: 18.sp),
                            ],
                          ),
                        ),
                        SizedBox(width: 8.w),
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: 86.w, minWidth: 36.w),
                          child: _buildRouteLine(),
                        ),
                        SizedBox(width: 8.w),
                        GestureDetector(
                          onTap: () => _onChangeLocation(isDeparture: false),
                          behavior: HitTestBehavior.opaque,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                arrCode,
                                style: GoogleFonts.montserrat(
                                  color: AppColors.surface,
                                  fontSize: 19.sp,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.surface.withValues(alpha: 0.75), size: 18.sp),
                            ],
                          ),
                        ),
                      ],
                    ),
                  SizedBox(height: 4.h),
                  Text(
                    metaInfo,
                    style: GoogleFonts.montserrat(
                      color: AppColors.surface.withValues(alpha: 0.76),
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteLine() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 4.w,
          height: 4.w,
          decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.75), shape: BoxShape.circle),
        ),
        SizedBox(width: 3.w),
        Expanded(
          child: CustomPaint(
            painter: DashedLinePainter(
              color: AppColors.surface.withValues(alpha: 0.55),
              dashWidth: 2.5,
              dashSpace: 2.5,
            ),
          ),
        ),
        SizedBox(width: 3.w),
        Transform.rotate(
          angle: 1.5708,
          child: Icon(Icons.flight_rounded, color: AppColors.surface, size: 14.sp),
        ),
        SizedBox(width: 3.w),
        Expanded(
          child: CustomPaint(
            painter: DashedLinePainter(
              color: AppColors.surface.withValues(alpha: 0.55),
              dashWidth: 2.5,
              dashSpace: 2.5,
            ),
          ),
        ),
        SizedBox(width: 3.w),
        Container(
          width: 4.w,
          height: 4.w,
          decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.75), shape: BoxShape.circle),
        ),
      ],
    );
  }

  Widget _buildFiltersRow() {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 10.h),
      child: Row(
        children: [
          // Filter Button with active count badge
          ValueListenableBuilder<Map<String, dynamic>?>(
            valueListenable: _appliedFilters,
            builder: (context, filters, _) {
              final activeCount = _countActiveFilters(filters);
              final hasActive = activeCount > 0;
              return Material(
                color: hasActive ? AppColors.seedLight : AppColors.surface,
                borderRadius: BorderRadius.circular(22.r),
                child: InkWell(
                  borderRadius: BorderRadius.circular(22.r),
                  onTap: () async {
                    final flightSearchState = context.read<FlightSearchBloc>().state;
                    if (flightSearchState is FlightSearchSuccessState) {
                      final airportState = context.read<AirportBloc>().state;
                      final airportsList = airportState is AirportSuccessState ? airportState.airportResponseEntities.data : null;

                      final result = await showModalBottomSheet<Map<String, dynamic>>(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => FlightFilterBottomSheet(
                          flights: flightSearchState.flightSearchResponse,
                          airportsList: airportsList,
                          initialFilters: _appliedFilters.value,
                        ),
                      );

                      if (result != null) {
                        _appliedFilters.value = result;
                      }
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22.r),
                      border: Border.all(color: hasActive ? AppColors.seed : AppColors.border, width: 1.0),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          color: hasActive ? AppColors.seed : AppColors.textPrimary,
                          size: 16.sp,
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          hasActive ? 'Filters ($activeCount)' : 'Filters',
                          style: GoogleFonts.montserrat(
                            color: hasActive ? AppColors.seed : AppColors.textPrimary,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          SizedBox(width: 10.w),

          // Sort chips
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: ValueListenableBuilder<String>(
                valueListenable: _selectedFilter,
                builder: (context, selectedFilter, _) {
                  return Row(
                    children: [
                      _buildSortChip('Cheapest', selectedFilter),
                      SizedBox(width: 6.w),
                      _buildSortChip('Fastest', selectedFilter),
                      SizedBox(width: 6.w),
                      _buildSortChip('Earliest', selectedFilter),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortChip(String label, String currentSelectedFilter) {
    final isSelected = currentSelectedFilter == label;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        _selectedFilter.value = label;
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 7.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.seed : AppColors.surface,
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(
            color: isSelected ? AppColors.seed : AppColors.border,
            width: 1.0,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.montserrat(
            color: isSelected ? AppColors.surface : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 12.sp,
          ),
        ),
      ),
    );
  }

  int? _parseScheduleHour(dynamic time) {
    if (time == null) return null;
    final parts = time.toString().trim().split(':');
    return parts.isNotEmpty ? int.tryParse(parts[0]) : null;
  }

  String _getScheduleSlotForHour(int hour) {
    if (hour >= 0 && hour < 6) return '00-06';
    if (hour >= 6 && hour < 12) return '06-12';
    if (hour >= 12 && hour < 18) return '12-18';
    return '18-00';
  }
}
