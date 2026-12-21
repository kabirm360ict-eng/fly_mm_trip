import 'package:fly_mm_trip/core/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constant/app_colors.dart';
import '../../domain/entities/flight_search_sse_response_entities.dart';
import '../bloc/flight_search/flight_search_bloc.dart';
import '../bloc/airport/airport_bloc.dart';
import '../widgets/flight_card.dart';
import '../widgets/flight_card_shimmer.dart';
import '../widgets/dashed_line_painter.dart';
import '../widgets/flight_filter_bottom_sheet.dart';
import '../widgets/flight_countdown_timer.dart';
import '../widgets/airport_search_bottom_sheet.dart';
import '../../../../core/widgets/booking_countdown_service.dart';
import '../widgets/flight_empty_state.dart';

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
        excludeCode = isDeparture ? currentEvent.multiCityLegs.last['toCode']?.toString() : currentEvent.multiCityLegs.first['fromCode']?.toString();
      } else {
        excludeCode = isDeparture ? currentEvent.toCode : currentEvent.fromCode;
      }
    }

    AirportSearchBottomSheet.show(
      context,
      title: isDeparture ? "Select Origin" : "Select Destination",
      excludeCode: excludeCode,
      onSelect: (city, code) {
        if (code.isEmpty || currentEvent == null) return;

        // If user selected the exact same code, no need to refetch
        if (isDeparture && currentEvent.fromCode == code) return;
        if (!isDeparture && currentEvent.toCode == code) return;

        List<Map<String, dynamic>> updatedLegs = List.from(currentEvent.multiCityLegs);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: "Flight Search Results",
        backgroundColor: AppColors.seed,
        isDarkTheme: true,
        actions: [
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: FlightCountdownTimer(onRefresh: _onTimerRefresh, isDarkTheme: true, autoStart: false),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.seed, AppColors.seedLightest, Colors.white, Colors.white],
            stops: const [0.0, 0.35, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          bottom: true,
          child: BlocListener<FlightSearchBloc, FlightSearchState>(
            listener: (context, state) {
              if (state is FlightSearchSuccessState) {
                BookingCountdownService.instance.resetAndRestart(minutes: 20, onRefresh: _onTimerRefresh);
              }
            },
            child: Column(
              children: [
                BlocBuilder<FlightSearchBloc, FlightSearchState>(
                  builder: (context, state) {
                    return _buildAppBar(context, state);
                  },
                ),
                const SizedBox(height: 16),
                _buildFiltersRow(),
                const SizedBox(height: 16),
                Expanded(
                  child: BlocBuilder<FlightSearchBloc, FlightSearchState>(
                    builder: (context, state) {
                      if (state is FlightSearchLoadingState) {
                        return ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                          itemCount: 5,
                          itemBuilder: (context, index) {
                            return const FlightCardShimmer();
                          },
                        );
                      } else if (state is FlightSearchFailureState) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Text(
                              state.message,
                              style: const TextStyle(color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      } else if (state is FlightSearchSuccessState) {
                        return AnimatedBuilder(
                          animation: Listenable.merge([_selectedFilter, _appliedFilters]),
                          builder: (context, _) {
                            List<FlightSearchSseResponseEntities> responseList = List.from(state.flightSearchResponse);
                            final appliedFilters = _appliedFilters.value;

                            if (appliedFilters != null) {
                              responseList = responseList.where((f) {
                                // 1. Price
                                double price = double.tryParse(f.fare?.payable?.toString() ?? '0') ?? 0.0;
                                final RangeValues? priceRange = appliedFilters['priceRange'];
                                if (priceRange != null) {
                                  if (price < priceRange.start || price > priceRange.end) {
                                    return false;
                                  }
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
                                if (airlines.isNotEmpty) {
                                  final airline = f.carrierName?.toString() ?? '';
                                  if (!airlines.contains(airline)) return false;
                                }

                                // 5. Baggage
                                final Set<String> bags = appliedFilters['baggages'] ?? {};
                                if (bags.isNotEmpty) {
                                  final bag =
                                      f.availability?.firstOrNull?.segments?.firstOrNull?.passenger?.firstOrNull?.baggageInfo?.toString() ?? '';
                                  if (!bags.contains(bag)) return false;
                                }

                                // 6. Flight Numbers
                                final Set<String> fn = appliedFilters['flightNumbers'] ?? {};
                                if (fn.isNotEmpty) {
                                  final flightNum =
                                      f.flights?.firstOrNull?.options?.firstOrNull?.carrier?.carrierOperatingFlightNumber?.toString() ?? '';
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
                                    for (var flight in f.flights!) {
                                      final options = flight.options;
                                      if (options != null && options.length > 1) {
                                        for (int i = 0; i < options.length - 1; i++) {
                                          final layoverCode = options[i].arrival?.airportCode?.toString().trim();
                                          final layoverCity = options[i].arrival?.city?.toString().trim();
                                          final layoverAirport = options[i].arrival?.airport?.toString().trim();
                                          if (layovers.contains(layoverCode) || layovers.contains(layoverCity) || layovers.contains(layoverAirport)) {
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

                                // 10. Flight Schedules (Departure & Arrival)
                                final Map<dynamic, dynamic>? depSchedules = appliedFilters['departureSchedules'];
                                if (depSchedules != null && depSchedules.isNotEmpty) {
                                  for (var entry in depSchedules.entries) {
                                    final int legIdx = int.tryParse(entry.key.toString()) ?? 0;
                                    final Set<String> selectedSlots = entry.value is Set
                                        ? Set<String>.from(entry.value)
                                        : (entry.value is Iterable ? Set<String>.from(entry.value) : {});
                                    if (selectedSlots.isNotEmpty) {
                                      if (f.flights == null || f.flights!.length <= legIdx) return false;
                                      final depTimeStr = f.flights![legIdx].options?.firstOrNull?.departure?.time?.toString();
                                      final hour = _parseScheduleHour(depTimeStr);
                                      if (hour == null) return false;
                                      final slot = _getScheduleSlotForHour(hour);
                                      if (!selectedSlots.contains(slot)) return false;
                                    }
                                  }
                                }

                                final Map<dynamic, dynamic>? arrSchedules = appliedFilters['arrivalSchedules'];
                                if (arrSchedules != null && arrSchedules.isNotEmpty) {
                                  for (var entry in arrSchedules.entries) {
                                    final int legIdx = int.tryParse(entry.key.toString()) ?? 0;
                                    final Set<String> selectedSlots = entry.value is Set
                                        ? Set<String>.from(entry.value)
                                        : (entry.value is Iterable ? Set<String>.from(entry.value) : {});
                                    if (selectedSlots.isNotEmpty) {
                                      if (f.flights == null || f.flights!.length <= legIdx) return false;
                                      final arrTimeStr = f.flights![legIdx].options?.lastOrNull?.arrival?.time?.toString();
                                      final hour = _parseScheduleHour(arrTimeStr);
                                      if (hour == null) return false;
                                      final slot = _getScheduleSlotForHour(hour);
                                      if (!selectedSlots.contains(slot)) return false;
                                    }
                                  }
                                }

                                return true;
                              }).toList();
                            }

                            // Apply Sorting
                            final selectedFilter = _selectedFilter.value;
                            if (selectedFilter == 'Cheapest') {
                              responseList.sort((a, b) {
                                double getFare(FlightSearchSseResponseEntities e) {
                                  final p = e.fare?.payable;
                                  if (p is num) return p.toDouble();
                                  if (p is String) return double.tryParse(p) ?? double.infinity;
                                  return double.infinity;
                                }

                                return getFare(a).compareTo(getFare(b));
                              });
                            } else if (selectedFilter == 'Fastest') {
                              responseList.sort((a, b) {
                                double getDuration(FlightSearchSseResponseEntities e) {
                                  final mins = e.flights?.firstOrNull?.elapsedTime;
                                  if (mins is num) return mins.toDouble();
                                  if (mins is String) return double.tryParse(mins) ?? double.infinity;
                                  return double.infinity;
                                }

                                return getDuration(a).compareTo(getDuration(b));
                              });
                            } else if (selectedFilter == 'Earliest') {
                              responseList.sort((a, b) {
                                String getTime(FlightSearchSseResponseEntities e) {
                                  final time = e.flights?.firstOrNull?.options?.firstOrNull?.departure?.time;
                                  return time?.toString() ?? '23:59';
                                }

                                return getTime(a).compareTo(getTime(b));
                              });
                            }

                            if (responseList.isEmpty) {
                              final bool isFiltered =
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
                                onResetFilters: () {
                                  _appliedFilters.value = null;
                                },
                                onRetry: _onTimerRefresh,
                                onModifySearch: () {
                                  Navigator.pop(context);
                                },
                              );
                            }

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: AppColors.seed.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: AppColors.seed.withValues(alpha: 0.2)),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.15), shape: BoxShape.circle),
                                          child: const Icon(Icons.flight_takeoff, color: AppColors.seed, size: 18),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Available Flights',
                                                style: TextStyle(color: Colors.black54, fontSize: 12, fontWeight: FontWeight.w600),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${responseList.length} flights found',
                                                style: const TextStyle(color: AppColors.seed, fontSize: 16, fontWeight: FontWeight.bold),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(color: AppColors.seed, borderRadius: BorderRadius.circular(20)),
                                          child: const Text(
                                            'Live',
                                            style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: ListView.builder(
                                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                                    itemCount: responseList.length,
                                    itemBuilder: (context, index) {
                                      return FlightCard(entity: responseList[index]);
                                    },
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
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, FlightSearchState state) {
    final searchEvent = _bloc.lastSearchEvent;
    final bool isMultiCity = searchEvent?.tripType == 2;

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
      final paxStr = totalPax > 0 ? '$totalPax Pax' : '1 Pax';
      metaInfo = '$dateStr • $paxStr';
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
        for (var p in firstEntity.passengers!) {
          pax += (p.number as num?)?.toInt() ?? 0;
        }
      }
      if (pax == 0 && searchEvent != null) {
        pax = searchEvent.adults + searchEvent.children + searchEvent.infants;
      }
      final paxStr = pax > 0 ? '$pax Pax' : 'Pax';
      metaInfo = '$dateStr • $paxStr'.trim();
      if (metaInfo.startsWith('•')) metaInfo = metaInfo.substring(2);
    } else if (metaInfo.isEmpty) {
      metaInfo = 'Searching flights...';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // SizedBox(
          //   width: 54,
          //   child: Align(alignment: Alignment.centerLeft, child: const CustomBackButton(isDarkTheme: true)),
          // ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isMultiCity) ...[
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
                              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                            ),
                            const Icon(Icons.arrow_drop_down, color: Colors.white70, size: 16),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 80, minWidth: 20), child: _buildRouteLine()),
                      ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () => _onChangeLocation(isDeparture: false),
                        behavior: HitTestBehavior.opaque,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              arrCode,
                              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                            ),
                            const Icon(Icons.arrow_drop_down, color: Colors.white70, size: 16),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  metaInfo,
                  style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteLine() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        if (availableWidth < 28) {
          return const Icon(Icons.arrow_forward_rounded, color: Colors.white70, size: 14);
        }

        return Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 3.5,
              height: 3.5,
              decoration: const BoxDecoration(color: Colors.white70, shape: BoxShape.circle),
            ),
            const SizedBox(width: 3),
            Expanded(
              child: CustomPaint(painter: DashedLinePainter(color: Colors.white70, dashWidth: 2.5, dashSpace: 2.5)),
            ),
            const SizedBox(width: 3),
            Transform.rotate(angle: 1.5708, child: const Icon(Icons.flight, color: Colors.white, size: 14)),
            const SizedBox(width: 3),
            Expanded(
              child: CustomPaint(painter: DashedLinePainter(color: Colors.white70, dashWidth: 2.5, dashSpace: 2.5)),
            ),
            const SizedBox(width: 3),
            Container(
              width: 3.5,
              height: 3.5,
              decoration: const BoxDecoration(color: Colors.white70, shape: BoxShape.circle),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFiltersRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          GestureDetector(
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
            child: Row(
              children: const [
                Icon(Icons.filter_alt_outlined, color: Colors.white, size: 20),
                SizedBox(width: 4),
                Text('Filters', style: TextStyle(color: Colors.white, fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ValueListenableBuilder<String>(
                  valueListenable: _selectedFilter,
                  builder: (context, selectedFilter, _) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildFilterChip('Cheapest', selectedFilter),
                        const SizedBox(width: 5),
                        _buildFilterChip('Fastest', selectedFilter),
                        const SizedBox(width: 5),
                        _buildFilterChip('Earliest', selectedFilter),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String currentSelectedFilter) {
    final isSelected = currentSelectedFilter == label;
    return GestureDetector(
      onTap: () => _selectedFilter.value = label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white, width: 1),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.seed : Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  int? _parseScheduleHour(dynamic time) {
    if (time == null) return null;
    final str = time.toString().trim();
    final parts = str.split(':');
    if (parts.isNotEmpty) {
      return int.tryParse(parts[0]);
    }
    return null;
  }

  String _getScheduleSlotForHour(int hour) {
    if (hour >= 0 && hour < 6) return '00-06';
    if (hour >= 6 && hour < 12) return '06-12';
    if (hour >= 12 && hour < 18) return '12-18';
    return '18-00';
  }
}
