// ignore_for_file: unnecessary_underscores
import 'package:flutter/material.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/widgets/time_format.dart';
import '../../domain/entities/flight_revalidate_entities.dart';

class FlightDetailsTab extends StatelessWidget {
  final FlightRevalidateDataEntities flight;

  const FlightDetailsTab({super.key, required this.flight});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final legs = flight.flights ?? [];

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
        side: BorderSide(color: cs.outline.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, cs),
          Divider(height: 1.0, thickness: 0.5, color: cs.outline.withValues(alpha: 0.1)),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: legs.isNotEmpty ? _buildLegsList(context, cs, legs) : const Text('No flight details available.'),
          ),
          Divider(height: 1.0, thickness: 0.5, color: cs.outline.withValues(alpha: 0.1)),
          _buildFooter(context, cs),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ColorScheme cs) {
    final totalStops = flight.flights?.firstOrNull?.stoppage ?? 0;
    final elapsedTimeStr = flight.flights?.firstOrNull?.elapsedTime?.toString() ?? '0';
    final elapsedMins = int.tryParse(elapsedTimeStr) ?? 0;
    final h = elapsedMins ~/ 60;
    final m = elapsedMins % 60;
    final totalDuration = elapsedMins > 0 ? '${h}h ${m}m' : '';

    final rawAirlineName = flight.carrierName?.toString().trim();
    final bool hasAirline = rawAirlineName != null &&
        rawAirlineName.isNotEmpty &&
        rawAirlineName.toLowerCase() != 'null' &&
        rawAirlineName.toLowerCase() != 'undefined' &&
        rawAirlineName != '--';
    final airlineName = hasAirline ? rawAirlineName : 'Flight Details';
    final logoPath = flight.carrierLogo?.toString() ?? '';

    // Calculate overall from -> to
    final options = flight.flights?.firstOrNull?.options ?? [];
    final fromCode = options.firstOrNull?.departure?.airportCode?.toString() ?? 'DEP';
    final toCode = options.lastOrNull?.arrival?.airportCode?.toString() ?? 'ARR';

    return Padding(
      padding: const EdgeInsets.all(14.0),
      child: Row(
        children: [
          Container(
            width: 38.0,
            height: 38.0,
            padding: const EdgeInsets.all(4.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.0),
              color: cs.surface,
              border: Border.all(color: cs.outline.withValues(alpha: 0.12)),
            ),
            child: logoPath.isNotEmpty
                ? Image.network(
                    '${AppUrls.imageBaseUrl}${AppUrls.imageBaseUrl.endsWith('/') ? '' : '/'}$logoPath',
                    errorBuilder: (_, __, ___) => const Icon(Icons.flight, size: 24, color: Colors.blue),
                  )
                : const Icon(Icons.flight, size: 24, color: Colors.blue),
          ),
          const SizedBox(width: 10.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  airlineName,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.0),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2.0),
                Row(
                  children: [
                    Icon(Icons.flight_rounded, size: 11.0, color: cs.onSurface.withValues(alpha: 0.5)),
                    const SizedBox(width: 4.0),
                    Text('$fromCode → $toCode', style: TextStyle(fontSize: 11.0, color: cs.onSurface.withValues(alpha: 0.6))),
                    const SizedBox(width: 6.0),
                    if (totalDuration.isNotEmpty)
                      Text('· $totalDuration total', style: TextStyle(fontSize: 11.0, color: cs.onSurface.withValues(alpha: 0.5))),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6.0),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            decoration: BoxDecoration(
              color: totalStops == 0 ? cs.primary.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20.0),
              border: Border.all(color: totalStops == 0 ? cs.primary.withValues(alpha: 0.3) : Colors.orange.withValues(alpha: 0.3)),
            ),
            child: Text(
              totalStops == 0 ? '0 stop' : '$totalStops stop(s)',
              style: TextStyle(fontSize: 10.0, fontWeight: FontWeight.w600, color: totalStops == 0 ? cs.primary : Colors.orange.shade700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegsList(BuildContext context, ColorScheme cs, List<FlightEntities> legs) {
    return Column(
      children: legs.asMap().entries.map((entry) {
        final legIndex = entry.key;
        final leg = entry.value;

        return Column(
          children: [
            if (legIndex > 0) ...[
              const SizedBox(height: 16.0),
              Divider(height: 1.0, color: cs.outline.withValues(alpha: 0.15)),
              const SizedBox(height: 16.0),
            ],
            _buildLegSection(context, cs, leg, legIndex, legs.length),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildLegSection(BuildContext context, ColorScheme cs, FlightEntities leg, int legIndex, int totalLegs) {
    final options = leg.options ?? [];

    final firstDep = options.isNotEmpty ? options.first.departure : null;
    final lastArr = options.isNotEmpty ? options.last.arrival : null;

    final fromCode = firstDep?.airportCode?.toString() ?? firstDep?.cityCode?.toString();
    final toCode = lastArr?.airportCode?.toString() ?? lastArr?.cityCode?.toString();
    final routeText = (fromCode != null && toCode != null)
        ? '$fromCode → $toCode'
        : (fromCode ?? toCode ?? '');

    final totalElapsedMinutes = num.tryParse(leg.elapsedTime?.toString() ?? '0')?.toInt() ?? 0;
    final legDurationHours = totalElapsedMinutes ~/ 60;
    final legDurationMins = totalElapsedMinutes % 60;
    final legDurationStr = totalElapsedMinutes > 0 ? '${legDurationHours}h ${legDurationMins.toString().padLeft(2, '0')}m' : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Leg Badge Header
        Row(
          children: [
            if (routeText.isNotEmpty) ...[
              Icon(Icons.flight_takeoff_rounded, size: 13.0, color: cs.primary),
              const SizedBox(width: 5.0),
              Text(
                routeText,
                style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.w700, color: cs.primary),
              ),
            ],
            const Spacer(),
            if (legDurationStr.isNotEmpty)
              Text('Total: $legDurationStr', style: TextStyle(fontSize: 11.0, color: cs.onSurface.withValues(alpha: 0.5))),
          ],
        ),
        const SizedBox(height: 12.0),

        // Options Breakdown
        if (options.isEmpty)
          const SizedBox()
        else
          ...options.asMap().entries.map((entry) {
            final optIndex = entry.key;
            final option = entry.value;
            final nextOption = (optIndex < options.length - 1) ? options[optIndex + 1] : null;

            final cAirline = option.carrier?.carrierMarketingAirline?.toString().trim();
            final fAirline = flight.carrierName?.toString().trim();
            final String carrierAirline;
            if (cAirline != null && cAirline.isNotEmpty && cAirline.toLowerCase() != 'null' && cAirline.toLowerCase() != 'undefined') {
              carrierAirline = cAirline;
            } else if (fAirline != null && fAirline.isNotEmpty && fAirline.toLowerCase() != 'null' && fAirline.toLowerCase() != 'undefined') {
              carrierAirline = fAirline;
            } else {
              carrierAirline = 'Flight';
            }
            // final aircraftName = option.carrier?.carrierAircraftName?.toString() ?? '';
            // final flightNumber = option.carrier?.carrierMarketingFlightNumber?.toString() ?? '';
            final logo = option.carrier?.carrierMarketingLogo?.toString() ?? flight.carrierLogo?.toString() ?? '';

            final depTime = option.departure?.time?.toString() ?? '';
            final depCode = option.departure?.airportCode?.toString() ?? option.departure?.cityCode?.toString() ?? '';
            final depAirport = option.departure?.airport?.toString() ?? option.departure?.city?.toString() ?? '';
            final depDate = option.departure?.date?.toString() ?? '';
            final depTerminal = option.departure?.terminal?.toString() ?? '';

            final arrTime = option.arrival?.time?.toString() ?? '';
            final arrCode = option.arrival?.airportCode?.toString() ?? option.arrival?.cityCode?.toString() ?? '';
            final arrAirport = option.arrival?.airport?.toString() ?? option.arrival?.city?.toString() ?? '';
            final arrDate = option.arrival?.date?.toString() ?? '';
            final arrTerminal = option.arrival?.terminal?.toString() ?? '';

            final optElapsedMins = num.tryParse(option.elapsedTime?.toString() ?? '0')?.toInt() ?? 0;
            final optHours = optElapsedMins ~/ 60;
            final optMins = optElapsedMins % 60;
            final optDurationStr = optElapsedMins > 0 ? '${optHours}h ${optMins.toString().padLeft(2, '0')}m' : '';

            return Column(
              children: [
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Left Time Column
                      SizedBox(
                        width: 50.0,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(TimeFormat.formatTime(depTime), style: const TextStyle(fontSize: 14.0, fontWeight: FontWeight.w700)),
                            if (depDate.isNotEmpty)
                              Text(
                                TimeFormat.formatDate(depDate),
                                style: TextStyle(fontSize: 10.0, color: cs.onSurface.withValues(alpha: 0.5)),
                              ),
                            const Spacer(),
                            Text(TimeFormat.formatTime(arrTime), style: const TextStyle(fontSize: 14.0, fontWeight: FontWeight.w700)),
                            if (arrDate.isNotEmpty)
                              Text(
                                TimeFormat.formatDate(arrDate),
                                style: TextStyle(fontSize: 10.0, color: cs.onSurface.withValues(alpha: 0.5)),
                              ),
                          ],
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Column(
                          children: [
                            Container(
                              width: 8.0,
                              height: 8.0,
                              decoration: BoxDecoration(shape: BoxShape.circle, color: cs.primary),
                            ),
                            Expanded(child: Container(width: 1.5, color: cs.primary.withValues(alpha: 0.5))),
                            Container(
                              width: 8.0,
                              height: 8.0,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: cs.primary),
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Right Airport & Carrier Details Column
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(depCode, style: const TextStyle(fontSize: 14.0, fontWeight: FontWeight.w700)),
                            Text(depAirport, style: TextStyle(fontSize: 10.0, color: cs.onSurface.withValues(alpha: 0.55))),
                            if (depTerminal.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2.0),
                                child: Text(
                                  'Terminal: $depTerminal',
                                  style: TextStyle(fontSize: 10.0, color: cs.onSurface.withValues(alpha: 0.45)),
                                ),
                              ),
                            const SizedBox(height: 10.0),

                            // Airline & Aircraft Card
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
                              decoration: BoxDecoration(
                                color: cs.onSurface.withValues(alpha: 0.04),
                                borderRadius: BorderRadius.circular(6.0),
                                border: Border.all(color: cs.outline.withValues(alpha: 0.08)),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 24.0,
                                    height: 24.0,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(4.0),
                                      color: cs.surface,
                                      border: Border.all(color: cs.outline.withValues(alpha: 0.1)),
                                    ),
                                    child: logo.isNotEmpty
                                        ? Image.network(
                                            '${AppUrls.imageBaseUrl}${AppUrls.imageBaseUrl.endsWith('/') ? '' : '/'}$logo',
                                            errorBuilder: (_, __, ___) => Icon(Icons.flight, size: 16.0, color: cs.primary),
                                          )
                                        : Icon(Icons.flight, size: 16.0, color: cs.primary),
                                  ),
                                  const SizedBox(width: 8.0),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          carrierAirline,
                                          style: const TextStyle(fontSize: 11.0, fontWeight: FontWeight.w600),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        if (option.carrier?.carrierAircraftCode?.toString().isNotEmpty ?? false)
                                          Text(
                                            '${option.carrier?.carrierMarketingCode.toString() ?? ''} ${option.carrier?.carrierOperatingFlightNumber.toString() ?? ''} | ${option.carrier?.carrierAircraftCode.toString() ?? ''}',
                                            style: TextStyle(fontSize: 9.0, color: cs.onSurface.withValues(alpha: 0.5)),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 5.0),

                            Row(
                              children: [
                                if (optDurationStr.isNotEmpty) ...[
                                  Icon(Icons.access_time_rounded, size: 11.0, color: cs.onSurface.withValues(alpha: 0.5)),
                                  const SizedBox(width: 4.0),
                                  Text(optDurationStr, style: TextStyle(fontSize: 10.0, color: cs.onSurface.withValues(alpha: 0.6))),
                                  // const SizedBox(width: 10.0),
                                ],
                                // if (flightNumber.isNotEmpty)
                                //   Text(
                                //     'Flight $flightNumber',
                                //     style: TextStyle(
                                //       fontSize: 10.0,
                                //       fontWeight: FontWeight.w500,
                                //       color: cs.onSurface.withValues(alpha: 0.6),
                                //     ),
                                //   ),
                              ],
                            ),
                            const SizedBox(height: 10.0),

                            Text(arrCode, style: const TextStyle(fontSize: 14.0, fontWeight: FontWeight.w700)),
                            Text(arrAirport, style: TextStyle(fontSize: 10.0, color: cs.onSurface.withValues(alpha: 0.55))),
                            if (arrTerminal.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2.0),
                                child: Text(
                                  'Terminal: $arrTerminal',
                                  style: TextStyle(fontSize: 10.0, color: cs.onSurface.withValues(alpha: 0.45)),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Layover Container
                if (nextOption != null) ...[
                  const SizedBox(height: 12.0),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8.0),
                      border: Border.all(color: cs.primary.withValues(alpha: 0.15)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.access_time_rounded, size: 15.0, color: cs.primary),
                        const SizedBox(width: 8.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Layover: ${_getLayoverDuration(leg, optIndex, option, nextOption)}',
                                style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.w700, color: cs.primary),
                              ),
                              const SizedBox(height: 2.0),
                              Text(
                                _getLayoverLocation(option),
                                style: TextStyle(fontSize: 11.0, color: cs.onSurface.withValues(alpha: 0.7)),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16.0),
                ],
              ],
            );
          }),
      ],
    );
  }

  String _getLayoverDuration(FlightEntities leg, int optIndex, OptionEntities currentOption, OptionEntities nextOption) {
    if (leg.layoverTime != null && optIndex < leg.layoverTime!.length) {
      final val = leg.layoverTime![optIndex];
      if (val != null) {
        final str = val.toString();
        final numVal = num.tryParse(str);
        if (numVal != null) {
          final mins = numVal.toInt();
          final h = mins ~/ 60;
          final m = mins % 60;
          return '${h}h ${m.toString().padLeft(2, '0')}m';
        }
        return str;
      }
    }
    try {
      final arrDate = currentOption.arrival?.date;
      final depDate = nextOption.departure?.date;
      final arrTimeStr = currentOption.arrival?.time?.toString() ?? '';
      final depTimeStr = nextOption.departure?.time?.toString() ?? '';

      if (arrDate != null && depDate != null) {
        final arrParts = arrTimeStr.split(':');
        final depParts = depTimeStr.split(':');

        final arrDT = DateTime(
          arrDate.year,
          arrDate.month,
          arrDate.day,
          arrParts.isNotEmpty ? int.tryParse(arrParts[0]) ?? 0 : 0,
          arrParts.length > 1 ? int.tryParse(arrParts[1]) ?? 0 : 0,
        );

        final depDT = DateTime(
          depDate.year,
          depDate.month,
          depDate.day,
          depParts.isNotEmpty ? int.tryParse(depParts[0]) ?? 0 : 0,
          depParts.length > 1 ? int.tryParse(depParts[1]) ?? 0 : 0,
        );

        final diffMins = depDT.difference(arrDT).inMinutes;
        if (diffMins > 0) {
          final h = diffMins ~/ 60;
          final m = diffMins % 60;
          return '${h}h ${m.toString().padLeft(2, '0')}m';
        }
      }
    } catch (_) {}
    return '';
  }

  String _getLayoverLocation(OptionEntities currentOption) {
    final airport = currentOption.arrival?.airport?.toString() ?? '';
    final city = currentOption.arrival?.city?.toString() ?? '';
    final code = currentOption.arrival?.airportCode?.toString() ?? currentOption.arrival?.cityCode?.toString() ?? '';

    if (code.isNotEmpty && airport.isNotEmpty) {
      return '$code $airport';
    } else if (airport.isNotEmpty) {
      return airport;
    } else if (city.isNotEmpty) {
      return city;
    }
    return code;
  }

  Widget _buildFooter(BuildContext context, ColorScheme cs) {
    final isRefundable = flight.refundable == true || flight.refundable?.toString().toLowerCase() == 'true';
    final paxInfo = flight.availability?.firstOrNull?.segments?.firstOrNull?.passenger?.firstOrNull;
    final seatStr = paxInfo?.availableSeat?.toString().trim();
    final bool hasSeats = seatStr != null &&
        seatStr.isNotEmpty &&
        seatStr.toLowerCase() != 'null' &&
        seatStr.toLowerCase() != 'undefined' &&
        seatStr != '-';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
            decoration: BoxDecoration(
              color: (isRefundable ? cs.primary : cs.error).withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(4.0),
            ),
            child: Row(
              children: [
                Icon(
                  isRefundable ? Icons.check_circle_outline : Icons.cancel_outlined,
                  size: 13.0,
                  color: isRefundable ? cs.primary : cs.error,
                ),
                const SizedBox(width: 4.0),
                Text(
                  isRefundable ? 'Refundable' : 'Non-refundable',
                  style: TextStyle(fontSize: 11.0, fontWeight: FontWeight.w500, color: isRefundable ? cs.primary : cs.error),
                ),
              ],
            ),
          ),
          const Spacer(),
          if (hasSeats)
            Text(
              '$seatStr seats available',
              style: TextStyle(fontSize: 10.0, fontWeight: FontWeight.w600, color: cs.primary.withValues(alpha: 0.8)),
            ),
        ],
      ),
    );
  }
}
