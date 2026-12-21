import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:fly_mm_trip/core/utilities/amount_formatter.dart';
import 'package:fly_mm_trip/features/flight_booking_history/domain/entities/get_single_flight_booking_entities.dart';

import '../../notifiers/flight_booking_fare_notifier.dart';
import 'section_container.dart';

class SingleFlightBookingFareCard extends StatelessWidget {
  final GetSingleFlightBookingDataEntities data;
  final FlightBookingFareNotifier fareNotifier;

  const SingleFlightBookingFareCard({super.key, required this.data, required this.fareNotifier});

  Widget _buildGridItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
      ],
    );
  }

  Widget _buildPriceRow(
    String title,
    dynamic amount,
    bool isEditingFare, {
    bool isDiscount = false,
    bool isEditable = false,
    TextEditingController? controller,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 14, color: Colors.black87, fontWeight: FontWeight.w500),
        ),
        if (isEditingFare && isEditable && controller != null)
          SizedBox(
            width: 120,
            height: 32,
            child: TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                border: OutlineInputBorder(),
              ),
            ),
          )
        else
          Text(
            '${isDiscount ? '-' : ''}৳${amountFormatter(amount ?? 0)}',
            textAlign: TextAlign.right,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isDiscount ? Colors.green.shade600 : Colors.black87),
          ),
      ],
    );
  }

  bool _isValid(dynamic val) {
    if (val == null) return false;
    final str = val.toString().trim();
    if (str.isEmpty) return false;
    final lower = str.toLowerCase();
    return lower != 'null' && lower != 'undefined' && lower != 'n/a' && lower != '–' && lower != '-';
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy');

    String? passengersStr;
    if (data.traveler != null && data.traveler!.isNotEmpty) {
      int adultCount = 0;
      int childCount = 0;
      int infantCount = 0;
      for (var t in data.traveler!) {
        final tType = t.type?.toString().toUpperCase();
        if (tType == 'ADT') {
          adultCount++;
        } else if (tType == 'CNN' || tType == 'C11') {
          childCount++;
        } else if (tType == 'INF') {
          infantCount++;
        } else {
          childCount++;
        }
      }
      List<String> types = [];
      if (childCount > 0) types.add('C11($childCount)');
      if (adultCount > 0) types.add('ADT($adultCount)');
      if (infantCount > 0) types.add('INF($infantCount)');
      if (types.isNotEmpty) passengersStr = types.join(', ');
    } else if (data.totalPassenger != null) {
      passengersStr = data.totalPassenger.toString();
    }

    final List<MapEntry<String, String>> gridItems = [];
    if (_isValid(data.pnrCode)) {
      gridItems.add(MapEntry('PNR', data.pnrCode.toString().toUpperCase()));
    }
    if (_isValid(data.airlinePnr)) {
      gridItems.add(MapEntry('Airline PNR', data.airlinePnr.toString().toUpperCase()));
    }
    if (_isValid(data.status)) {
      gridItems.add(MapEntry('Status', data.status.toString()));
    }
    if (data.ticketIssuedOn != null && _isValid(data.ticketIssuedOn)) {
      try {
        final parsed = DateTime.parse(data.ticketIssuedOn.toString());
        gridItems.add(MapEntry('Date of issue', dateFormat.format(parsed)));
      } catch (_) {}
    }
    if (_isValid(data.route)) {
      gridItems.add(MapEntry('Route', data.route.toString()));
    }
    final baggageList = data.segment
        ?.map((e) => e.baggage?.toString().trim())
        .where((b) => _isValid(b))
        .toList();
    if (baggageList != null && baggageList.isNotEmpty) {
      gridItems.add(MapEntry('Baggage / check-in', baggageList.join(', ')));
    }

    return SectionContainer(
      title: 'Booking and fare',
      icon: Icons.receipt_long_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < gridItems.length; i += 2) ...[
            if (i > 0) const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildGridItem(gridItems[i].key, gridItems[i].value)),
                Expanded(
                  child: (i + 1 < gridItems.length)
                      ? _buildGridItem(gridItems[i + 1].key, gridItems[i + 1].value)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ],
          if (passengersStr != null && passengersStr.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Divider(height: 1, thickness: 1, color: Color(0xFFEEEEEE)),
            ),
            Text(
              'Passengers: $passengersStr',
              style: const TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
          ] else if (gridItems.isNotEmpty) ...[
            const SizedBox(height: 16),
          ],

          // Use AnimatedBuilder to listen to multiple ValueNotifiers simultaneously
          AnimatedBuilder(
            animation: Listenable.merge([fareNotifier.isEditingFare, fareNotifier.isCustomFareSaved, fareNotifier.isGrossFareSelected]),
            builder: (context, _) {
              final isEditing = fareNotifier.isEditingFare.value;
              final isCustomSaved = fareNotifier.isCustomFareSaved.value;
              final isGrossFare = fareNotifier.isGrossFareSelected.value;

              double totalAmount = isCustomSaved
                  ? ((fareNotifier.customBaseFare ?? 0) +
                        (fareNotifier.customTaxes ?? 0) +
                        (fareNotifier.customAit ?? 0) -
                        (fareNotifier.customDiscount ?? 0))
                  : fareNotifier.parseDouble(data.payableAmount);

              double grossFare = totalAmount + (isCustomSaved ? (fareNotifier.customDiscount ?? 0) : fareNotifier.parseDouble(data.discount));

              return Column(
                children: [
                  _buildPriceRow(
                    'Base fare',
                    isCustomSaved ? fareNotifier.customBaseFare : fareNotifier.parseDouble(data.baseFare),
                    isEditing,
                    isEditable: true,
                    controller: fareNotifier.baseFareController,
                  ),
                  const SizedBox(height: 8),
                  _buildPriceRow(
                    'Taxes',
                    isCustomSaved ? fareNotifier.customTaxes : fareNotifier.parseDouble(data.totalTax),
                    isEditing,
                    isEditable: true,
                    controller: fareNotifier.taxesController,
                  ),
                  const SizedBox(height: 8),
                  _buildPriceRow(
                    'AIT',
                    isCustomSaved ? fareNotifier.customAit : fareNotifier.parseDouble(data.ait),
                    isEditing,
                    isEditable: true,
                    controller: fareNotifier.aitController,
                  ),
                  const SizedBox(height: 8),
                  if (!isGrossFare) ...[
                    _buildPriceRow(
                      'Discount',
                      isCustomSaved ? fareNotifier.customDiscount : fareNotifier.parseDouble(data.discount),
                      isEditing,
                      isDiscount: true,
                      isEditable: true,
                      controller: fareNotifier.discountController,
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider(height: 1, thickness: 1, color: Color(0xFFEEEEEE)),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        Text(
                          '৳${amountFormatter(totalAmount)}',
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.seed),
                        ),
                      ],
                    ),
                  ] else ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider(height: 1, thickness: 1, color: Color(0xFFEEEEEE)),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Gross Fare',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        Text(
                          '৳${amountFormatter(grossFare)}',
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.seed),
                        ),
                      ],
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
