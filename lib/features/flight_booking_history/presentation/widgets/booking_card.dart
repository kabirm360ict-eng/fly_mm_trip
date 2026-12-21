import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fly_mm_trip/app/routes/app_routes.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:fly_mm_trip/core/utilities/amount_formatter.dart';
import '../../domain/entities/get_flight_booking_list_entities.dart';
import 'copy_button.dart';
import 'status_chip.dart';
import 'detail_item.dart';

class BookingCard extends StatelessWidget {
  final GetFlightBookingListDataEntities booking;

  const BookingCard({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final hasRoute = booking.route != null &&
        booking.route.toString().trim().isNotEmpty &&
        booking.route.toString().trim().toLowerCase() != 'null' &&
        booking.route.toString().trim().toLowerCase() != 'undefined';
    final hasDetails = hasRoute || booking.createdAt != null || booking.journeyType != null;

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, AppRoutes.singleFlightBookingScreen, arguments: booking.bookingId);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              if (hasDetails) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1, thickness: 1, color: Color(0xFFEEEEEE)),
                ),
                _buildDetails(),
              ],
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1, thickness: 1, color: Color(0xFFEEEEEE)),
              ),
              _buildFooter(),
              Builder(
                builder: (context) {
                  final ref = booking.bookingRef?.toString().trim();
                  final pnr = booking.pnrCode?.toString().trim();
                  final bool hasValidPnr = pnr != null && pnr.isNotEmpty && pnr.toLowerCase() != 'null' && pnr.toLowerCase() != 'undefined';
                  final bool hasValidRef = ref != null && ref.isNotEmpty && ref.toLowerCase() != 'null' && ref.toLowerCase() != 'undefined';

                  if (hasValidPnr && hasValidRef) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: _buildBookingRefRow(),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final pnrStr = booking.pnrCode?.toString().trim();
    final bool hasValidPnr = pnrStr != null &&
        pnrStr.isNotEmpty &&
        pnrStr.toLowerCase() != 'null' &&
        pnrStr.toLowerCase() != 'undefined';

    final refStr = booking.bookingRef?.toString().trim();
    final bool hasValidRef = refStr != null &&
        refStr.isNotEmpty &&
        refStr.toLowerCase() != 'null' &&
        refStr.toLowerCase() != 'undefined';

    final idStr = booking.bookingId?.toString().trim();
    final bool hasValidId = idStr != null &&
        idStr.isNotEmpty &&
        idStr.toLowerCase() != 'null' &&
        idStr.toLowerCase() != 'undefined';

    String displayCode = '';
    String displayLabel = '';
    String copyText = '';

    if (hasValidPnr) {
      displayCode = pnrStr.toUpperCase();
      displayLabel = 'PNR CODE';
      copyText = pnrStr;
    } else if (hasValidRef) {
      displayCode = refStr.toUpperCase();
      displayLabel = 'BOOKING REF';
      copyText = refStr;
    } else if (hasValidId) {
      displayCode = '#$idStr';
      displayLabel = 'BOOKING ID';
      copyText = idStr;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: AppColors.seedLight, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.flight, color: AppColors.seed, size: 20),
            ),
            if (displayCode.isNotEmpty) ...[
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        displayCode,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black87),
                      ),
                      const SizedBox(width: 8),
                      CopyButton(textToCopy: copyText),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    displayLabel,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ],
          ],
        ),
        StatusChip(status: booking.status),
      ],
    );
  }

  Widget _buildBookingRefRow() {
    final ref = booking.bookingRef?.toString().trim();
    if (ref == null ||
        ref.isEmpty ||
        ref.toLowerCase() == 'null' ||
        ref.toLowerCase() == 'undefined') {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.confirmation_num_outlined, size: 16, color: Colors.grey.shade600),
              const SizedBox(width: 8),
              Text(
                'Ref: ${ref.toUpperCase()}',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
              ),
            ],
          ),
          CopyButton(textToCopy: ref, label: 'Copy'),
        ],
      ),
    );
  }

  Widget _buildDetails() {
    final dateFormat = DateFormat('dd MMM, yyyy');
    final String dateString = booking.createdAt != null ? dateFormat.format(booking.createdAt!) : '';

    String journeyStr = '';
    if (booking.journeyType == JourneyType.ONE_WAY) journeyStr = 'One Way';
    if (booking.journeyType == JourneyType.ROUND_TRIP) journeyStr = 'Round Trip';
    if (booking.journeyType == JourneyType.MULTI_CITY) journeyStr = 'Multi City';

    final route = booking.route?.toString().trim() ?? '';
    final hasRoute = route.isNotEmpty && route.toLowerCase() != 'null' && route.toLowerCase() != 'undefined';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (hasRoute) DetailItem(icon: Icons.route, title: 'Route', value: route),
        if (dateString.isNotEmpty) DetailItem(icon: Icons.calendar_today, title: 'Date', value: dateString),
        if (journeyStr.isNotEmpty) DetailItem(icon: Icons.swap_calls, title: 'Type', value: journeyStr),
      ],
    );
  }

  Widget _buildFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(Icons.person, size: 16, color: Colors.grey.shade500),
            const SizedBox(width: 6),
            Text(
              '${booking.totalPassenger ?? 0} Passenger(s)',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.grey.shade600),
            ),
          ],
        ),
        Text(
          '৳${amountFormatter(booking.payableAmount ?? 0)}',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.seed),
        ),
      ],
    );
  }
}
