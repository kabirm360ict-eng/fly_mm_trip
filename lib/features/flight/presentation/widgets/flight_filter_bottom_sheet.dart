import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_urls.dart';
import '../../domain/entities/airlines_response_entities.dart';
import '../../domain/entities/airport_response_entities.dart';
import '../../domain/entities/flight_search_sse_response_entities.dart';

class FlightLegInfo {
  final int index;
  final String fromCode;
  final String toCode;

  const FlightLegInfo({required this.index, required this.fromCode, required this.toCode});
}

class FlightFilterBottomSheet extends StatefulWidget {
  final List<FlightSearchSseResponseEntities> flights;
  final List<AirlinesResponseDataEntities>? airlinesList;
  final List<AirportResponseDataEntities>? airportsList;
  final Map<String, dynamic>? initialFilters;

  const FlightFilterBottomSheet({super.key, required this.flights, this.airlinesList, this.airportsList, this.initialFilters});

  @override
  State<FlightFilterBottomSheet> createState() => _FlightFilterBottomSheetState();
}

class _FlightFilterBottomSheetState extends State<FlightFilterBottomSheet> {
  // Extracted Data
  double _minPrice = 0;
  double _maxPrice = 10000;

  final Set<String> _stops = {};
  final Set<String> _refundability = {};
  final Set<String> _airlines = {};
  final Map<String, AirlinesResponseDataEntities> _airlinesDataMap = {};
  final Set<String> _baggages = {};
  final Set<String> _flightNumbers = {};
  final Set<String> _arrivalAirports = {};
  final Set<String> _layoverCities = {};
  final Map<String, AirportResponseDataEntities> _layoverDataMap = {};
  final Map<String, AirportResponseDataEntities> _allAirportsMap = {};
  final Set<String> _aircrafts = {};
  final List<FlightLegInfo> _legs = [];

  late final ValueNotifier<RangeValues> _priceRangeNotifier;
  final ValueNotifier<Set<String>> _selectedStopsNotifier = ValueNotifier<Set<String>>({});
  final ValueNotifier<Set<String>> _selectedRefundabilityNotifier = ValueNotifier<Set<String>>({});
  final ValueNotifier<Set<String>> _selectedAirlinesNotifier = ValueNotifier<Set<String>>({});
  final ValueNotifier<Set<String>> _selectedBaggagesNotifier = ValueNotifier<Set<String>>({});
  final ValueNotifier<Set<String>> _selectedFlightNumbersNotifier = ValueNotifier<Set<String>>({});
  final ValueNotifier<Set<String>> _selectedArrivalAirportsNotifier = ValueNotifier<Set<String>>({});
  final ValueNotifier<Set<String>> _selectedLayoverCitiesNotifier = ValueNotifier<Set<String>>({});
  final ValueNotifier<Set<String>> _selectedAircraftsNotifier = ValueNotifier<Set<String>>({});
  final ValueNotifier<String> _scheduleTabNotifier = ValueNotifier<String>('Departure');
  final ValueNotifier<Map<int, Set<String>>> _selectedDepartureSchedulesNotifier = ValueNotifier<Map<int, Set<String>>>({});
  final ValueNotifier<Map<int, Set<String>>> _selectedArrivalSchedulesNotifier = ValueNotifier<Map<int, Set<String>>>({});

  @override
  void initState() {
    super.initState();
    _priceRangeNotifier = ValueNotifier<RangeValues>(const RangeValues(0, 10000));
    _extractFilterData();
    _applyInitialFilters();
  }

  @override
  void dispose() {
    _priceRangeNotifier.dispose();
    _selectedStopsNotifier.dispose();
    _selectedRefundabilityNotifier.dispose();
    _selectedAirlinesNotifier.dispose();
    _selectedBaggagesNotifier.dispose();
    _selectedFlightNumbersNotifier.dispose();
    _selectedArrivalAirportsNotifier.dispose();
    _selectedLayoverCitiesNotifier.dispose();
    _selectedAircraftsNotifier.dispose();
    _scheduleTabNotifier.dispose();
    _selectedDepartureSchedulesNotifier.dispose();
    _selectedArrivalSchedulesNotifier.dispose();
    super.dispose();
  }

  void _applyInitialFilters() {
    if (widget.initialFilters != null) {
      final init = widget.initialFilters!;
      if (init['stops'] != null) {
        _selectedStopsNotifier.value = Set<String>.from(init['stops']);
      }
      if (init['refundability'] != null) {
        _selectedRefundabilityNotifier.value = Set<String>.from(init['refundability']);
      }
      if (init['airlines'] != null) {
        _selectedAirlinesNotifier.value = Set<String>.from(init['airlines']);
      }
      if (init['baggages'] != null) {
        _selectedBaggagesNotifier.value = Set<String>.from(init['baggages']);
      }
      if (init['flightNumbers'] != null) {
        _selectedFlightNumbersNotifier.value = Set<String>.from(init['flightNumbers']);
      }
      if (init['arrivalAirports'] != null) {
        _selectedArrivalAirportsNotifier.value = Set<String>.from(init['arrivalAirports']);
      }
      if (init['layoverCities'] != null) {
        _selectedLayoverCitiesNotifier.value = Set<String>.from(init['layoverCities']);
      }
      if (init['aircrafts'] != null) {
        _selectedAircraftsNotifier.value = Set<String>.from(init['aircrafts']);
      }
      if (init['departureSchedules'] != null) {
        final Map depInit = init['departureSchedules'];
        final Map<int, Set<String>> parsed = {};
        depInit.forEach((k, v) {
          final idx = int.tryParse(k.toString()) ?? 0;
          parsed[idx] = v is Set ? Set<String>.from(v) : (v is Iterable ? Set<String>.from(v) : {});
        });
        _selectedDepartureSchedulesNotifier.value = parsed;
      }
      if (init['arrivalSchedules'] != null) {
        final Map arrInit = init['arrivalSchedules'];
        final Map<int, Set<String>> parsed = {};
        arrInit.forEach((k, v) {
          final idx = int.tryParse(k.toString()) ?? 0;
          parsed[idx] = v is Set ? Set<String>.from(v) : (v is Iterable ? Set<String>.from(v) : {});
        });
        _selectedArrivalSchedulesNotifier.value = parsed;
      }
      if (init['priceRange'] != null) {
        // Ensure priceRange is within the newly extracted bounds just in case
        final RangeValues savedRange = init['priceRange'];
        _priceRangeNotifier.value = RangeValues(
          savedRange.start < _minPrice ? _minPrice : savedRange.start,
          savedRange.end > _maxPrice ? _maxPrice : savedRange.end,
        );
      }
    }
  }

  void _extractFilterData() {
    double minP = double.infinity;
    double maxP = 0.0;

    if (widget.airportsList != null) {
      for (var a in widget.airportsList!) {
        final code = a.iataCode?.toString().trim();
        if (code != null && code.isNotEmpty) {
          _allAirportsMap[code] = a;
        }
        final name = a.name?.toString().trim();
        if (name != null && name.isNotEmpty) {
          _allAirportsMap[name] = a;
        }
        final city = a.cityName?.toString().trim();
        if (city != null && city.isNotEmpty) {
          _allAirportsMap[city] = a;
        }
      }
    }

    if (widget.airlinesList != null) {
      for (var a in widget.airlinesList!) {
        final name = a.name?.toString().trim();
        if (name != null && name.isNotEmpty) {
          _airlinesDataMap[name] = a;
        }
        final code = a.code?.toString().trim();
        if (code != null && code.isNotEmpty) {
          _airlinesDataMap[code] = a;
        }
      }
    }

    for (var f in widget.flights) {
      // 1. Price
      double price = double.tryParse(f.fare?.payable?.toString() ?? '0') ?? 0.0;
      if (price > 0 && price < minP) minP = price;
      if (price > maxP) maxP = price;

      // 2. Stops
      final stopCount = f.flights?.firstOrNull?.stoppage?.toString();
      if (stopCount != null) {
        if (stopCount == '0') {
          _stops.add('Non Stop');
        } else {
          _stops.add('$stopCount Stop(s)');
        }
      }

      // 3. Refundability
      final bool isRef = f.refundable == true || f.refundable?.toString().toLowerCase() == 'true';
      if (isRef) {
        _refundability.add('Refundable');
      } else {
        _refundability.add('Non-Refundable');
      }

      // 4. Airlines
      final airline = f.carrierName?.toString().trim();
      if (airline != null && airline.isNotEmpty) {
        _airlines.add(airline);
        final carrierCode = f.carrierCode?.toString().trim();
        final optionLogo =
            f.flights?.firstOrNull?.options?.firstOrNull?.carrier?.carrierMarketingLogo?.toString() ??
            f.flights?.firstOrNull?.options?.firstOrNull?.carrier?.carrierOperatingLogo?.toString();
        final logo = f.carrierLogo?.toString() ?? optionLogo;

        final existing = _airlinesDataMap[airline] ?? (carrierCode != null ? _airlinesDataMap[carrierCode] : null);
        if (existing != null) {
          _airlinesDataMap[airline] = existing;
        } else {
          _airlinesDataMap[airline] = AirlinesResponseDataEntities(code: carrierCode, name: airline, logo: logo);
        }
      }

      // 5. Baggage
      final baggage = f.availability?.firstOrNull?.segments?.firstOrNull?.passenger?.firstOrNull?.baggageInfo?.toString();
      if (baggage != null && baggage.isNotEmpty) {
        _baggages.add(baggage);
      }

      // 6. Flight Numbers
      final flightNum = f.flights?.firstOrNull?.options?.firstOrNull?.carrier?.carrierOperatingFlightNumber?.toString();
      final carrierCode = f.flights?.firstOrNull?.options?.firstOrNull?.carrier?.carrierOperatingCode?.toString();
      if (flightNum != null && carrierCode != null) {
        _flightNumbers.add('$carrierCode $flightNum');
      }

      // 7. Arrival Airports
      final arrivalAirport = f.flights?.firstOrNull?.options?.firstOrNull?.arrival?.airportCode?.toString();
      if (arrivalAirport != null) {
        _arrivalAirports.add(arrivalAirport);
      }

      // 8. Layover Cities
      if (f.flights != null) {
        for (var flight in f.flights!) {
          final options = flight.options;
          if (options != null && options.length > 1) {
            for (int i = 0; i < options.length - 1; i++) {
              final arr = options[i].arrival;
              if (arr != null) {
                final airportCode = arr.airportCode?.toString().trim() ?? '';
                final airportName = arr.airport?.toString().trim() ?? '';
                final cityName = arr.city?.toString().trim() ?? '';

                final key = airportCode.isNotEmpty ? airportCode : (cityName.isNotEmpty ? cityName : airportName);

                if (key.isNotEmpty) {
                  _layoverCities.add(key);

                  final matched =
                      (airportCode.isNotEmpty ? _allAirportsMap[airportCode] : null) ??
                      (cityName.isNotEmpty ? _allAirportsMap[cityName] : null) ??
                      (airportName.isNotEmpty ? _allAirportsMap[airportName] : null);

                  final finalAirportName = (airportName.isNotEmpty && airportName != airportCode)
                      ? airportName
                      : (matched?.name?.toString().trim() ?? (airportName.isNotEmpty ? airportName : key));

                  final finalCityName = (cityName.isNotEmpty && cityName != airportCode)
                      ? cityName
                      : (matched?.cityName?.toString().trim() ?? cityName);

                  final finalIataCode = airportCode.isNotEmpty ? airportCode : (matched?.iataCode?.toString().trim() ?? key);

                  _layoverDataMap[key] = AirportResponseDataEntities(
                    name: finalAirportName,
                    cityName: finalCityName,
                    iataCode: finalIataCode,
                  );
                }
              }
            }
          }
        }
      }

      // 9. Aircraft
      final aircraft = f.flights?.firstOrNull?.options?.firstOrNull?.carrier?.carrierAircraftName?.toString();
      if (aircraft != null && aircraft.isNotEmpty) {
        _aircrafts.add(aircraft);
      }
    }

    _legs.clear();
    if (widget.flights.isNotEmpty) {
      FlightSearchSseResponseEntities? maxLegsFlight;
      int maxLegsCount = 0;
      for (var fl in widget.flights) {
        final len = fl.flights?.length ?? 0;
        if (len > maxLegsCount) {
          maxLegsCount = len;
          maxLegsFlight = fl;
        }
      }

      if (maxLegsFlight != null && maxLegsFlight.flights != null) {
        for (int i = 0; i < maxLegsFlight.flights!.length; i++) {
          final leg = maxLegsFlight.flights![i];
          final firstOpt = leg.options?.firstOrNull;
          final lastOpt = leg.options?.lastOrNull;
          final fromCode = firstOpt?.departure?.airportCode?.toString().trim() ?? 'DEP';
          final toCode = lastOpt?.arrival?.airportCode?.toString().trim() ?? 'ARR';
          _legs.add(FlightLegInfo(index: i, fromCode: fromCode, toCode: toCode));
        }
      }
    }

    if (minP == double.infinity) minP = 0.0;
    if (minP == maxP) maxP = minP + 1000;

    _minPrice = minP;
    _maxPrice = maxP;
    _priceRangeNotifier.value = RangeValues(minP, maxP);
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (_, controller) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.scaffoldBg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
          ),
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: ListView(
                  controller: controller,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  children: [
                    _buildPriceRangeTile(),
                    _buildCheckboxTile('Stops', _stops.toList(), _selectedStopsNotifier),
                    _buildCheckboxTile('Refundability', _refundability.toList(), _selectedRefundabilityNotifier),
                    _buildAirlinesTile(),
                    _buildCheckboxTile('Baggage', _baggages.toList(), _selectedBaggagesNotifier),
                    _buildCheckboxTile('Flight Numbers', _flightNumbers.toList(), _selectedFlightNumbersNotifier),
                    _buildCheckboxTile('Arrival Airports', _arrivalAirports.toList(), _selectedArrivalAirportsNotifier),
                    _buildLayoverCitiesTile(),
                    _buildCheckboxTile('Aircraft', _aircrafts.toList(), _selectedAircraftsNotifier),
                    _buildFlightSchedulesTile(),
                  ],
                ),
              ),
              _buildApplyButton(context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 14.h),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        border: const Border(bottom: BorderSide(color: AppColors.borderLight, width: 1.0)),
      ),
      child: Column(
        children: [
          Container(
            width: 40.w,
            height: 4.h,
            margin: EdgeInsets.only(bottom: 14.h),
            decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2.r)),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filters',
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
              ),
              Material(
                color: AppColors.scaffoldBg,
                shape: const CircleBorder(side: BorderSide(color: AppColors.border, width: 1.0)),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.pop(context),
                  child: SizedBox(
                    width: 34.w,
                    height: 34.w,
                    child: Icon(Icons.close_rounded, color: AppColors.textPrimary, size: 18.sp),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRangeTile() {
    return _buildCustomExpansionTile(
      title: 'Price Range',
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: ValueListenableBuilder<RangeValues>(
            valueListenable: _priceRangeNotifier,
            builder: (context, priceRange, _) {
              return Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('৳ ${priceRange.start.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('৳ ${priceRange.end.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  RangeSlider(
                    values: priceRange,
                    min: _minPrice,
                    max: _maxPrice,
                    activeColor: AppColors.seed,
                    inactiveColor: Colors.grey.shade300,
                    onChanged: (values) {
                      _priceRangeNotifier.value = values;
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCheckboxTile(String title, List<String> options, ValueNotifier<Set<String>> selectedNotifier) {
    if (options.isEmpty) return const SizedBox.shrink();

    return _buildCustomExpansionTile(
      title: title,
      children: [
        ValueListenableBuilder<Set<String>>(
          valueListenable: selectedNotifier,
          builder: (context, selectedSet, _) {
            return Column(
              children: options.map((option) {
                return CheckboxListTile(
                  title: Text(option, style: const TextStyle(fontSize: 14)),
                  value: selectedSet.contains(option),
                  activeColor: AppColors.seed,
                  controlAffinity: ListTileControlAffinity.leading,
                  dense: true,
                  onChanged: (bool? checked) {
                    final newSet = Set<String>.from(selectedNotifier.value);
                    if (checked == true) {
                      newSet.add(option);
                    } else {
                      newSet.remove(option);
                    }
                    selectedNotifier.value = newSet;
                  },
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildAirlinesTile() {
    if (_airlines.isEmpty) return const SizedBox.shrink();

    return _buildCustomExpansionTile(
      title: 'Airlines',
      children: [
        ValueListenableBuilder<Set<String>>(
          valueListenable: _selectedAirlinesNotifier,
          builder: (context, selectedSet, _) {
            final options = _airlines.toList();
            return Column(
              children: options.map((option) {
                final AirlinesResponseDataEntities? airlineEntity = _airlinesDataMap[option];
                return CheckboxListTile(
                  title: Row(
                    children: [
                      _buildAirlineLogo(airlineEntity),
                      const SizedBox(width: 10),
                      Expanded(child: Text(option, style: const TextStyle(fontSize: 14))),
                    ],
                  ),
                  value: selectedSet.contains(option),
                  activeColor: AppColors.seed,
                  controlAffinity: ListTileControlAffinity.leading,
                  dense: true,
                  onChanged: (bool? checked) {
                    final newSet = Set<String>.from(_selectedAirlinesNotifier.value);
                    if (checked == true) {
                      newSet.add(option);
                    } else {
                      newSet.remove(option);
                    }
                    _selectedAirlinesNotifier.value = newSet;
                  },
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildAirlineLogo(AirlinesResponseDataEntities? airlineEntity) {
    final logo = airlineEntity?.logo?.toString().trim();
    final hasLogo = logo != null && logo.isNotEmpty;
    final logoUrl = hasLogo
        ? (logo.startsWith('http://') || logo.startsWith('https://')
              ? logo
              : '${AppUrls.imageBaseUrl}${AppUrls.imageBaseUrl.endsWith('/') ? '' : '/'}$logo')
        : '';

    return Container(
      width: 28,
      height: 28,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: hasLogo
            ? CachedNetworkImage(
                imageUrl: logoUrl,
                fit: BoxFit.contain,
                placeholder: (context, url) => Container(color: Colors.grey.shade100),
                errorWidget: (context, url, error) => const Icon(Icons.flight, size: 16, color: Colors.grey),
              )
            : const Icon(Icons.flight, size: 16, color: Colors.grey),
      ),
    );
  }

  Widget _buildLayoverCitiesTile() {
    if (_layoverCities.isEmpty) return const SizedBox.shrink();

    return _buildCustomExpansionTile(
      title: 'Layover City',
      children: [
        ValueListenableBuilder<Set<String>>(
          valueListenable: _selectedLayoverCitiesNotifier,
          builder: (context, selectedSet, _) {
            final options = _layoverCities.toList();
            return Column(
              children: options.map((option) {
                final AirportResponseDataEntities? airportEntity = _layoverDataMap[option];
                final String airportName = airportEntity?.name?.toString().trim() ?? option;
                final String cityName = airportEntity?.cityName?.toString().trim() ?? '';
                final String iataCode = airportEntity?.iataCode?.toString().trim() ?? option;

                final String subtitleText = cityName.isNotEmpty
                    ? (iataCode.isNotEmpty ? '$cityName ($iataCode)' : cityName)
                    : (iataCode.isNotEmpty && iataCode != airportName ? '($iataCode)' : '');

                return CheckboxListTile(
                  title: Text(
                    airportName,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  subtitle: subtitleText.isNotEmpty
                      ? Text(subtitleText, style: TextStyle(fontSize: 12, color: Colors.grey.shade600))
                      : null,
                  value: selectedSet.contains(option),
                  activeColor: AppColors.seed,
                  controlAffinity: ListTileControlAffinity.leading,
                  dense: true,
                  onChanged: (bool? checked) {
                    final newSet = Set<String>.from(_selectedLayoverCitiesNotifier.value);
                    if (checked == true) {
                      newSet.add(option);
                    } else {
                      newSet.remove(option);
                    }
                    _selectedLayoverCitiesNotifier.value = newSet;
                  },
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFlightSchedulesTile() {
    if (_legs.isEmpty) return const SizedBox.shrink();

    return _buildCustomExpansionTile(
      title: 'Flight Schedules',
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: ValueListenableBuilder<String>(
            valueListenable: _scheduleTabNotifier,
            builder: (context, activeTab, _) {
              final bool isDeparture = activeTab == 'Departure';

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Segmented Switcher (Departure | Arrival)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.border.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _scheduleTabNotifier.value = 'Departure',
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: isDeparture ? AppColors.seed.withValues(alpha: 0.1) : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Departure',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: isDeparture ? AppColors.seed : Colors.black87,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _scheduleTabNotifier.value = 'Arrival',
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: !isDeparture ? AppColors.seed.withValues(alpha: 0.1) : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Arrival',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: !isDeparture ? AppColors.seed : Colors.black87,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Schedules List for Each Leg
                  ValueListenableBuilder<Map<int, Set<String>>>(
                    valueListenable: isDeparture ? _selectedDepartureSchedulesNotifier : _selectedArrivalSchedulesNotifier,
                    builder: (context, schedulesMap, _) {
                      return Column(
                        children: _legs.map((leg) {
                          final String label = isDeparture ? 'Departure from ${leg.fromCode}' : 'Arrival to ${leg.toCode}';
                          final Set<String> selectedSlots = schedulesMap[leg.index] ?? {};

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14.0),
                            child: Column(
                              children: [
                                Text(
                                  label,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.grey.shade300),
                                  ),
                                  child: Row(
                                    children: [
                                      _buildScheduleSlotItem(
                                        slot: '00-06',
                                        icon: Icons.wb_sunny_outlined,
                                        isSelected: selectedSlots.contains('00-06'),
                                        onTap: () => _toggleSlot(leg.index, '00-06', isDeparture),
                                      ),
                                      const SizedBox(width: 4),
                                      _buildScheduleSlotItem(
                                        slot: '06-12',
                                        icon: Icons.wb_sunny_outlined,
                                        isSelected: selectedSlots.contains('06-12'),
                                        onTap: () => _toggleSlot(leg.index, '06-12', isDeparture),
                                      ),
                                      const SizedBox(width: 4),
                                      _buildScheduleSlotItem(
                                        slot: '12-18',
                                        icon: Icons.nightlight_outlined,
                                        isSelected: selectedSlots.contains('12-18'),
                                        onTap: () => _toggleSlot(leg.index, '12-18', isDeparture),
                                      ),
                                      const SizedBox(width: 4),
                                      _buildScheduleSlotItem(
                                        slot: '18-00',
                                        icon: Icons.nightlight_outlined,
                                        isSelected: selectedSlots.contains('18-00'),
                                        onTap: () => _toggleSlot(leg.index, '18-00', isDeparture),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleSlotItem({required String slot, required IconData icon, required bool isSelected, required VoidCallback onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.seedLight : AppColors.borderLight,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: isSelected ? AppColors.seed : Colors.transparent, width: 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20.sp, color: isSelected ? AppColors.seed : AppColors.textPrimary),
              SizedBox(height: 4.h),
              Text(
                slot,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  color: isSelected ? AppColors.seed : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _toggleSlot(int legIndex, String slot, bool isDeparture) {
    final notifier = isDeparture ? _selectedDepartureSchedulesNotifier : _selectedArrivalSchedulesNotifier;

    final currentMap = Map<int, Set<String>>.from(notifier.value);
    final currentSet = Set<String>.from(currentMap[legIndex] ?? {});

    if (currentSet.contains(slot)) {
      currentSet.remove(slot);
    } else {
      currentSet.add(slot);
    }

    if (currentSet.isEmpty) {
      currentMap.remove(legIndex);
    } else {
      currentMap[legIndex] = currentSet;
    }

    notifier.value = currentMap;
  }

  Widget _buildCustomExpansionTile({required String title, required List<Widget> children}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Row(
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87),
              ),
              const SizedBox(width: 8),
              Icon(Icons.info_outline, size: 16, color: Colors.grey.shade400),
            ],
          ),
          iconColor: Colors.black87,
          collapsedIconColor: Colors.black87,
          children: children,
        ),
      ),
    ),
  );
}

  Widget _buildApplyButton(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.borderLight, width: 1.0)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46.h,
                  child: OutlinedButton(
                    onPressed: () {
                      _selectedStopsNotifier.value = {};
                      _selectedRefundabilityNotifier.value = {};
                      _selectedAirlinesNotifier.value = {};
                      _selectedBaggagesNotifier.value = {};
                      _selectedFlightNumbersNotifier.value = {};
                      _selectedArrivalAirportsNotifier.value = {};
                      _selectedLayoverCitiesNotifier.value = {};
                      _selectedAircraftsNotifier.value = {};
                      _selectedDepartureSchedulesNotifier.value = {};
                      _selectedArrivalSchedulesNotifier.value = {};
                      _priceRangeNotifier.value = RangeValues(_minPrice, _maxPrice);
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border, width: 1.2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
                    ),
                    child: Text(
                      'Reset',
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 14.sp, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 46.h,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context, {
                        'stops': _selectedStopsNotifier.value,
                        'refundability': _selectedRefundabilityNotifier.value,
                        'airlines': _selectedAirlinesNotifier.value,
                        'baggages': _selectedBaggagesNotifier.value,
                        'flightNumbers': _selectedFlightNumbersNotifier.value,
                        'arrivalAirports': _selectedArrivalAirportsNotifier.value,
                        'layoverCities': _selectedLayoverCitiesNotifier.value,
                        'aircrafts': _selectedAircraftsNotifier.value,
                        'departureSchedules': _selectedDepartureSchedulesNotifier.value,
                        'arrivalSchedules': _selectedArrivalSchedulesNotifier.value,
                        'priceRange': _priceRangeNotifier.value,
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.seed,
                      foregroundColor: AppColors.surface,
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
                    ),
                    child: Text(
                      'Apply Filters',
                      style: TextStyle(color: AppColors.surface, fontSize: 14.sp, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
