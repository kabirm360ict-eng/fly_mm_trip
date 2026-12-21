import 'package:flutter/material.dart';
import 'package:fly_mm_trip/core/utilities/app_date_time_format.dart';
import 'package:fly_mm_trip/features/flight_booking_history/domain/entities/get_single_flight_booking_entities.dart';

import 'section_container.dart';

class SingleFlightBookingTravelersCard extends StatelessWidget {
  final List<TravelerEntities> travelers;

  const SingleFlightBookingTravelersCard({super.key, required this.travelers});

  bool _isValid(dynamic val) {
    if (val == null) return false;
    final str = val.toString().trim();
    if (str.isEmpty) return false;
    final lower = str.toLowerCase();
    return lower != 'null' && lower != 'undefined' && lower != 'n/a' && lower != '--' && lower != '-';
  }

  String _clean(dynamic val) {
    if (!_isValid(val)) return '';
    return val.toString().trim();
  }

  Widget _buildCell(double width, Widget child) {
    return Container(width: width, padding: const EdgeInsets.only(right: 16), child: child);
  }

  @override
  Widget build(BuildContext context) {
    if (travelers.isEmpty) return const SizedBox.shrink();

    return SectionContainer(
      title: 'Travelers',
      icon: Icons.people_outline,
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
              constraints: const BoxConstraints(minWidth: 920),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    color: Colors.grey.shade50,
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    child: Row(
                      children: [
                        _buildCell(
                          200,
                          const Text(
                            'Name',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
                          ),
                        ),
                        _buildCell(
                          80,
                          const Text(
                            'Type',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
                          ),
                        ),
                        _buildCell(
                          120,
                          const Text(
                            'DOB',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
                          ),
                        ),
                        _buildCell(
                          120,
                          const Text(
                            'Passport',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
                          ),
                        ),
                        _buildCell(
                          120,
                          const Text(
                            'Passport Expiry',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
                          ),
                        ),
                        _buildCell(
                          140,
                          const Text(
                            'Contact',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
                          ),
                        ),
                        _buildCell(
                          140,
                          const Text(
                            'Ticket',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...travelers.asMap().entries.map((entry) {
                    final traveler = entry.value;

                    final String dob = traveler.dateOfBirth != null
                        ? (AppDateTime.formatDateTime(dateTime: traveler.dateOfBirth, format: 'dd-MMM-yyyy') ?? '')
                        : '';
                    final String passExpiry = traveler.passportExpiryDate != null
                        ? (AppDateTime.formatDateTime(dateTime: traveler.passportExpiryDate, format: 'dd-MMM-yyyy') ?? '')
                        : '';
                    final nameParts = [
                      if (_isValid(traveler.title)) traveler.title.toString().trim(),
                      if (_isValid(traveler.firstName)) traveler.firstName.toString().trim(),
                      if (_isValid(traveler.lastName)) traveler.lastName.toString().trim(),
                    ];
                    final String name = nameParts.join(' ');

                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border(top: BorderSide(color: Colors.grey.shade200)),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _buildCell(
                            200,
                            Text(
                              name,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                            ),
                          ),
                          _buildCell(80, Text(_clean(traveler.type), style: const TextStyle(fontSize: 13, color: Colors.black87))),
                          _buildCell(120, Text(dob, style: const TextStyle(fontSize: 13, color: Colors.black87))),
                          _buildCell(
                            120,
                            Text(_clean(traveler.passportNumber), style: const TextStyle(fontSize: 13, color: Colors.black87)),
                          ),
                          _buildCell(120, Text(passExpiry, style: const TextStyle(fontSize: 13, color: Colors.black87))),
                          _buildCell(
                            140,
                            Text(_clean(traveler.contactNumber), style: const TextStyle(fontSize: 13, color: Colors.black87)),
                          ),
                          _buildCell(
                            140,
                            Text(_clean(traveler.ticketNumber), style: const TextStyle(fontSize: 13, color: Colors.black87)),
                          ),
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
