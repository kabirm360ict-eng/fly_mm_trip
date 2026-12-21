import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fly_mm_trip/core/utilities/app_date_time_format.dart';
import 'package:fly_mm_trip/features/flight_booking_history/domain/entities/get_single_flight_booking_entities.dart';

import 'section_container.dart';

class SingleFlightBookingSegmentsCard extends StatelessWidget {
  final List<SegmentEntities> segments;

  const SingleFlightBookingSegmentsCard({super.key, required this.segments});

  Widget _buildCell(double width, Widget child) {
    return Container(width: width, padding: const EdgeInsets.only(right: 16), child: child);
  }

  String _clean(dynamic val) {
    if (val == null) return '';
    final s = val.toString().trim();
    final lower = s.toLowerCase();
    if (lower == 'null' || lower == 'undefined' || lower == 'n/a' || lower == '--' || lower == '-') return '';
    return s;
  }

  String _formatDuration(dynamic minutes) {
    if (minutes == null) return '';
    final int mins = int.tryParse(minutes.toString()) ?? 0;
    if (mins == 0) return '';
    final int hours = mins ~/ 60;
    final int remainingMins = mins % 60;
    if (hours > 0) {
      return '${hours}h ${remainingMins}m';
    }
    return '${remainingMins}m';
  }

  String _formatFlightTime(dynamic timeStr) {
    if (timeStr == null) return '';
    final s = timeStr.toString().trim();
    if (s.isEmpty || s.toLowerCase() == 'null' || s.toLowerCase() == 'undefined') return '';
    try {
      final String timePart = s.split('+').first.split('-').first;
      final DateTime parsedTime = DateFormat('HH:mm:ss').parse(timePart);
      return DateFormat('h:mm a').format(parsedTime);
    } catch (e) {
      return s;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (segments.isEmpty) return const SizedBox.shrink();

    return SectionContainer(
      title: 'Flight segments',
      icon: Icons.flight_takeoff,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(12),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 1020),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    color: Colors.grey.shade50,
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    child: Row(
                      children: [
                        _buildCell(
                          70,
                          const Text(
                            'Airline',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
                          ),
                        ),
                        _buildCell(
                          70,
                          const Text(
                            'Flight',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
                          ),
                        ),
                        _buildCell(
                          80,
                          const Text(
                            'Class',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
                          ),
                        ),
                        _buildCell(
                          80,
                          const Text(
                            'Baggage',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
                          ),
                        ),
                        _buildCell(
                          220,
                          const Text(
                            'Origin',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
                          ),
                        ),
                        _buildCell(
                          220,
                          const Text(
                            'Destination',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
                          ),
                        ),
                        _buildCell(
                          100,
                          const Text(
                            'Departure',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
                          ),
                        ),
                        _buildCell(
                          100,
                          const Text(
                            'Arrival',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
                          ),
                        ),
                        _buildCell(
                          80,
                          const Text(
                            'Duration',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...segments.asMap().entries.map((entry) {
                    final segment = entry.value;

                    final String depTime = _formatFlightTime(segment.departureTime);
                    final String depDate = AppDateTime.formatDateTime(dateTime: segment.departureDate, format: 'dd MMM yyyy') ?? '';
                    final String arrTime = _formatFlightTime(segment.arrivalTime);
                    final String arrDate = AppDateTime.formatDateTime(dateTime: segment.arrivalDate, format: 'dd MMM yyyy') ?? '';

                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border(top: BorderSide(color: Colors.grey.shade200)),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildCell(
                            70,
                            Align(
                              alignment: Alignment.centerLeft,
                              child: _clean(segment.airlineCode ?? segment.airline).isNotEmpty
                                  ? Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(6)),
                                      child: Text(
                                        _clean(segment.airlineCode ?? segment.airline),
                                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.red.shade700),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ),
                          _buildCell(
                            70,
                            Text(
                              _clean(segment.flightNumber),
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                            ),
                          ),
                          _buildCell(80, Text(_clean(segment.segmentClass), style: const TextStyle(fontSize: 13, color: Colors.black87))),
                          _buildCell(80, Text(_clean(segment.baggage), style: const TextStyle(fontSize: 13, color: Colors.black87))),
                          _buildCell(
                            220,
                            Text(_clean(segment.origin), style: const TextStyle(fontSize: 13, color: Colors.black87, height: 1.4)),
                          ),
                          _buildCell(
                            220,
                            Text(_clean(segment.destination), style: const TextStyle(fontSize: 13, color: Colors.black87, height: 1.4)),
                          ),
                          _buildCell(
                            100,
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  depDate,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                                ),
                                const SizedBox(height: 2),
                                Text(depTime, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                              ],
                            ),
                          ),
                          _buildCell(
                            100,
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  arrDate,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                                ),
                                const SizedBox(height: 2),
                                Text(arrTime, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                              ],
                            ),
                          ),
                          _buildCell(80, Text(_formatDuration(segment.duration), style: const TextStyle(fontSize: 13, color: Colors.black87))),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
