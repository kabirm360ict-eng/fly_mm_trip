import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/constant/app_values.dart';
import '../../../../core/utilities/amount_formatter.dart';
import '../../../../core/widgets/time_format.dart';
import '../../domain/entities/flight_search_sse_response_entities.dart';
import '../../../auth/presentation/pages/sign_in_page.dart';
import 'dashed_line_painter.dart';
import 'ticket_clipper.dart';
import '../../../../app/routes/app_routes.dart';
import '../pages/booking_flow_page.dart';
import '../../../../core/widgets/navigation_service.dart';

class FlightCard extends StatelessWidget {
  final FlightSearchSseResponseEntities entity;

  const FlightCard({required this.entity, super.key});

  String _formatDuration(dynamic mins) {
    if (mins == null) return '';
    int minutes = 0;
    if (mins is num) {
      minutes = mins.toInt();
    } else if (mins is String) {
      minutes = int.tryParse(mins) ?? 0;
    }
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h > 0) {
      return '${h}h ${m}m';
    }
    return '${m}m';
  }

  String _getJourneyTypeName(int flightsCount) {
    final type = entity.journeyType?.toString();

    if (type == '3') {
      return 'Multi City';
    }

    if (type == '2' || flightsCount > 1) {
      return 'Round Trip';
    }

    return 'One Way';
  }

  @override
  Widget build(BuildContext context) {
    final rawCarrierName = entity.carrierName?.toString().trim();
    final bool hasValidCarrier = rawCarrierName != null &&
        rawCarrierName.isNotEmpty &&
        rawCarrierName.toLowerCase() != 'null' &&
        rawCarrierName.toLowerCase() != 'undefined' &&
        rawCarrierName != '--';
    final carrierName = hasValidCarrier ? rawCarrierName : 'Flight';
    final fareStr = entity.fare?.payable?.toString() ?? '0';
    final fare = (double.tryParse(fareStr) ?? 0.0).round();
    final flights = entity.flights ?? [];
    final paxInfo = entity.availability?.firstOrNull?.segments?.firstOrNull?.passenger?.firstOrNull;
    final rawCabinType = paxInfo?.cabdynamicype?.toString().trim();
    final cabinType = (rawCabinType != null && rawCabinType.isNotEmpty && rawCabinType.toLowerCase() != 'null' && rawCabinType.toLowerCase() != 'undefined') ? rawCabinType : 'Economy';
    final rawCabinCode = paxInfo?.cabinCode?.toString().trim();
    final cabinCode = (rawCabinCode != null && rawCabinCode.isNotEmpty && rawCabinCode.toLowerCase() != 'null' && rawCabinCode.toLowerCase() != 'undefined') ? rawCabinCode : '';
    final rawSeat = paxInfo?.availableSeat?.toString().trim();
    final bool hasValidSeat = rawSeat != null && rawSeat.isNotEmpty && rawSeat.toLowerCase() != 'null' && rawSeat.toLowerCase() != 'undefined' && rawSeat != '-';
    final bool isRefundable = entity.refundable == true || entity.refundable?.toString().toLowerCase() == 'true';

    return GestureDetector(
      onTap: () {
        int adt = 0, chd = 0, inf = 0;
        List<String> childTypes = [];
        List<int?> childAges = [];
        if (entity.passengers != null) {
          for (var p in entity.passengers!) {
            final type = p.type?.toString().toUpperCase() ?? '';
            final count = num.tryParse(p.number?.toString() ?? '1')?.toInt() ?? 1;
            if (type.contains('ADT') || (type.startsWith('A') && !type.contains('INF'))) {
              adt += count;
            } else if (type.contains('INF')) {
              inf += count;
            } else {
              chd += count;
              for (int i = 0; i < count; i++) {
                childTypes.add(type);
                if (type.startsWith('C') && type.length == 3) {
                  childAges.add(int.tryParse(type.substring(1)));
                } else {
                  childAges.add(null);
                }
              }
            }
          }
        }
        if (adt == 0) adt = 1;

        if (!AuthService.isLoggedIn) {
          Navigator.pushNamed(
            context,
            AppRoutes.signIn,
            arguments: SignInPageArgs(
              targetRoute: AppRoutes.bookingFlowPage,
              targetArguments: BookingFlowPageArgs(
                flight: entity,
                adultCount: adt,
                childCount: chd,
                infantCount: inf,
                childTypes: childTypes,
                childAges: childAges,
              ),
            ),
          );
          return;
        }

        Navigator.pushNamed(
          context,
          AppRoutes.bookingFlowPage,
          arguments: BookingFlowPageArgs(
            flight: entity,
            adultCount: adt,
            childCount: chd,
            infantCount: inf,
            childTypes: childTypes,
            childAges: childAges,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: ClipPath(
          clipper: TicketClipper(bottomSectionHeight: 60.0, notchRadius: 12.0, cornerRadius: 16.0),
          child: Container(
            color: Colors.white,
            child: Column(
              children: [
                // Top Section (Airline and Flights)
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      // Airline Info
                      Row(
                        children: [
                          if (entity.carrierLogo != null)
                            Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: Image.network(
                                '${AppUrls.imageBaseUrl}${AppUrls.imageBaseUrl.endsWith('/') ? '' : '/'}${entity.carrierLogo}',
                                width: 32,
                                height: 32,
                                errorBuilder: (context, error, stackTrace) => const Icon(Icons.flight, size: 24, color: Colors.blue),
                              ),
                            ),
                          Expanded(
                            child: Text(
                              carrierName,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Iterating over flights (Outbound, Return, etc.)
                      ...flights.asMap().entries.map((entry) {
                        final index = entry.key;
                        final flight = entry.value;
                        final firstOption = (flight.options?.isNotEmpty == true) ? flight.options!.first : null;
                        final lastOption = (flight.options?.isNotEmpty == true) ? flight.options!.last : null;
                        final departure = firstOption?.departure;
                        final arrival = lastOption?.arrival;

                        final depCode = departure?.airportCode?.toString() ?? 'XXX';
                        final depCity = departure?.city?.toString() ?? 'Departure';
                        final depTime = departure?.time?.toString() ?? '00:00';

                        final arrCode = arrival?.airportCode?.toString() ?? 'XXX';
                        final arrCity = arrival?.city?.toString() ?? 'Arrival';
                        final arrTime = arrival?.time?.toString() ?? '00:00';

                        final depDateStr = departure?.date != null ? DateFormat('dd MMM yyyy').format(departure!.date!) : '';
                        final arrDateStr = arrival?.date != null ? DateFormat('dd MMM yyyy').format(arrival!.date!) : '';

                        final rawFlightNum = firstOption?.carrier?.carrierOperatingFlightNumber?.toString().trim();
                        final bool hasFlightNum = rawFlightNum != null &&
                            rawFlightNum.isNotEmpty &&
                            rawFlightNum.toLowerCase() != 'null' &&
                            rawFlightNum.toLowerCase() != 'undefined' &&
                            rawFlightNum != '-';
                        final rawCode = firstOption?.carrier?.carrierOperatingCode?.toString().trim();
                        final bool hasCode = rawCode != null &&
                            rawCode.isNotEmpty &&
                            rawCode.toLowerCase() != 'null' &&
                            rawCode.toLowerCase() != 'undefined';
                        final flightLabel = [if (hasCode) rawCode, if (hasFlightNum) rawFlightNum].join(' ');

                        return Column(
                          children: [
                            if (index > 0)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12.0),
                                child: Divider(color: Colors.grey.shade200, height: 1),
                              ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(flex: 3, child: _buildAirportCol(depCode, depCity, depTime, depDateStr, CrossAxisAlignment.start)),
                                Expanded(
                                  flex: 4,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          _formatDuration(flight.elapsedTime),
                                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w600),
                                          textAlign: TextAlign.center,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Icon(Icons.flight_takeoff, color: Colors.blue.shade300, size: 16),
                                            Expanded(
                                              child: CustomPaint(painter: DashedLinePainter(color: Colors.blue.shade200)),
                                            ),
                                            Icon(Icons.location_on_outlined, color: Colors.blue.shade300, size: 16),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          (flight.stoppage == 0 || flight.stoppage == "0") ? 'Non-Stop' : '${flight.stoppage} Stop(s)',
                                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w600),
                                          textAlign: TextAlign.center,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        if (flightLabel.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            flightLabel,
                                            style: TextStyle(fontSize: 10, color: Colors.grey.shade500, fontWeight: FontWeight.bold),
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                                Expanded(flex: 3, child: _buildAirportCol(arrCode, arrCity, arrTime, arrDateStr, CrossAxisAlignment.end)),
                              ],
                            ),
                          ],
                        );
                      }),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
                // Dashed line divider
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: CustomPaint(
                    size: const Size(double.infinity, 1),
                    painter: DashedLinePainter(color: Colors.grey.shade300),
                  ),
                ),
                // Bottom Section
                SizedBox(
                  height: 60,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _getJourneyTypeName(flights.length),
                                style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w900, fontSize: 14),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Builder(
                                builder: (context) {
                                  final List<String> subtitleParts = [
                                    if (cabinCode.isNotEmpty) '$cabinCode - $cabinType' else cabinType,
                                    if (hasValidSeat) '$rawSeat Seats',
                                  ];
                                  if (subtitleParts.isEmpty) return const SizedBox.shrink();
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Text(
                                      subtitleParts.join(' • '),
                                      style: TextStyle(color: Colors.grey.shade600, fontSize: 11, fontWeight: FontWeight.w600),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: isRefundable ? Colors.green.shade50 : Colors.red.shade50,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                isRefundable ? 'Refundable' : 'Non-Refundable',
                                style: TextStyle(
                                  color: isRefundable ? Colors.green.shade700 : Colors.red.shade700,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${AppValues.takaSign} ${amountFormatter(fare)}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAirportCol(String code, String city, String time, String dateStr, CrossAxisAlignment alignment) {
    final cityName = city.split('-').first.trim();
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Row(
          mainAxisAlignment: alignment == CrossAxisAlignment.end ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              code,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 2.0),
                child: Text(
                  cityName,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          TimeFormat.formatTime(time),
          style: TextStyle(fontSize: 14, color: Colors.grey.shade500, fontWeight: FontWeight.w600),
        ),
        Text(
          dateStr,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade400, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
