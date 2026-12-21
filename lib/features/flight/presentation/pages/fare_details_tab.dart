import 'package:flutter/material.dart';
import '../../../../core/utilities/amount_formatter.dart';
import '../../domain/entities/flight_revalidate_entities.dart';

class PassengerFareRowData {
  final String label;
  final double base;
  final double tax;
  final double ait;
  final double discount;
  final double net;

  PassengerFareRowData({
    required this.label,
    required this.base,
    required this.tax,
    required this.ait,
    required this.discount,
    required this.net,
  });
}

class FareDetailsTab extends StatelessWidget {
  final FlightRevalidateDataEntities flight;
  final int adultCount;
  final int childCount;
  final int infantCount;

  const FareDetailsTab({super.key, required this.flight, required this.adultCount, required this.childCount, required this.infantCount});

  List<PassengerFareRowData> _getPassengerRowDataList() {
    final List<PassengerFareRowData> result = [];

    double adtBase = 0.0, adtTax = 0.0, adtAit = 0.0, adtDiscount = 0.0, adtNet = 0.0;
    int foundAdtCount = 0;

    double infBase = 0.0, infTax = 0.0, infAit = 0.0, infDiscount = 0.0, infNet = 0.0;
    int foundInfCount = 0;

    final List<PassengerFareRowData> childRows = [];

    if (flight.passengers != null && flight.passengers!.isNotEmpty) {
      for (final p in flight.passengers!) {
        final t = p.type?.toString().trim().toUpperCase() ?? '';
        final count = num.tryParse(p.number?.toString() ?? '1')?.toInt() ?? 1;
        final pFare = p.fare;

        final base = num.tryParse(pFare?.baseFare?.toString() ?? '0')?.toDouble() ?? 0.0;
        final tax = num.tryParse(pFare?.tax?.toString() ?? '0')?.toDouble() ?? 0.0;
        final ait = num.tryParse(pFare?.ait?.toString() ?? '0')?.toDouble() ?? 0.0;
        final discount = num.tryParse(pFare?.discount?.toString() ?? '0')?.toDouble() ?? 0.0;
        final net = num.tryParse(pFare?.totalFare?.toString() ?? '0')?.toDouble() ?? 0.0;

        if (t == 'ADT') {
          adtBase += base * count;
          adtTax += tax * count;
          adtAit += ait * count;
          adtDiscount += discount * count;
          adtNet += net * count;
          foundAdtCount += count;
        } else if (t == 'INF') {
          infBase += base * count;
          infTax += tax * count;
          infAit += ait * count;
          infDiscount += discount * count;
          infNet += net * count;
          foundInfCount += count;
        } else {
          final repeat = count > 0 ? count : 1;
          for (int i = 0; i < repeat; i++) {
            final displayType = t.isNotEmpty ? t : 'Child';
            childRows.add(PassengerFareRowData(label: displayType, base: base, tax: tax, ait: ait, discount: discount, net: net));
          }
        }
      }
    }

    if (adultCount > 0) {
      final labelCount = foundAdtCount > 0 ? foundAdtCount : adultCount;
      result.add(
        PassengerFareRowData(label: 'Adult x $labelCount', base: adtBase, tax: adtTax, ait: adtAit, discount: adtDiscount, net: adtNet),
      );
    }

    result.addAll(childRows);

    if (childCount > 0 && childRows.isEmpty) {
      for (int i = 0; i < childCount; i++) {
        result.add(PassengerFareRowData(label: 'Child x 1', base: 0.0, tax: 0.0, ait: 0.0, discount: 0.0, net: 0.0));
      }
    }

    if (infantCount > 0) {
      final labelCount = foundInfCount > 0 ? foundInfCount : infantCount;
      result.add(
        PassengerFareRowData(label: 'Infant x $labelCount', base: infBase, tax: infTax, ait: infAit, discount: infDiscount, net: infNet),
      );
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final rowDataList = _getPassengerRowDataList();

    final grandBaseFare = num.tryParse(flight.fare?.baseFare?.toString() ?? '0')?.toDouble() ?? 0.0;
    final grandTax = num.tryParse(flight.fare?.totalTax?.toString() ?? '0')?.toDouble() ?? 0.0;
    final grandAit = num.tryParse(flight.fare?.ait?.toString() ?? '0')?.toDouble() ?? 0.0;
    final grandDiscount = num.tryParse(flight.fare?.discount?.toString() ?? '0')?.toDouble() ?? 0.0;
    final totalPayable = num.tryParse(flight.fare?.payable?.toString() ?? '0')?.toDouble() ?? 0.0;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
        side: BorderSide(color: colorScheme.outline.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Passenger Fare', colorScheme),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              dividerThickness: 0.0,
              headingRowColor: WidgetStateProperty.all(colorScheme.primary.withValues(alpha: 0.04)),
              columnSpacing: 20,
              horizontalMargin: 16,
              headingRowHeight: 40,
              columns: [
                DataColumn(
                  label: Text(
                    'Type',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: colorScheme.primary.withValues(alpha: 0.8)),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'Base Fare',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: colorScheme.primary.withValues(alpha: 0.8)),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'Tax',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: colorScheme.primary.withValues(alpha: 0.8)),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'AIT',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: colorScheme.primary.withValues(alpha: 0.8)),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'Gross',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: colorScheme.primary.withValues(alpha: 0.8)),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'Discount',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: colorScheme.primary.withValues(alpha: 0.8)),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'Net Fare',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: colorScheme.primary.withValues(alpha: 0.8)),
                  ),
                ),
              ],
              rows: rowDataList.map((row) {
                return _buildPassengerRow(row.label, row.base, row.tax, row.ait, row.base + row.tax + row.ait, row.discount, row.net);
              }).toList(),
            ),
          ),

          Divider(height: 1.0, thickness: 0.5, color: colorScheme.outline.withValues(alpha: 0.1)),
          _buildSectionHeader('Fare Summary', colorScheme),

          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildSummaryRow('Base Fare', '৳${amountFormatter(grandBaseFare.round())}', colorScheme: colorScheme),
                const SizedBox(height: 10),
                _buildSummaryRow('Tax', '৳${amountFormatter(grandTax)}', colorScheme: colorScheme),
                const SizedBox(height: 10),
                _buildSummaryRow('AIT', '৳${amountFormatter(grandAit)}', colorScheme: colorScheme),
                const SizedBox(height: 10),
                _buildSummaryRow(
                  'Discount',
                  '- ৳${amountFormatter(grandDiscount)}',
                  colorScheme: colorScheme,
                  textColor: Colors.green.shade600,
                ),
                const Padding(padding: EdgeInsets.symmetric(vertical: 12.0), child: Divider(height: 1)),
                _buildSummaryRow(
                  'Payable',
                  '৳${amountFormatter(totalPayable.round())}',
                  colorScheme: colorScheme,
                  textColor: colorScheme.primary,
                  isPayable: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, ColorScheme colorScheme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: colorScheme.primary.withValues(alpha: 0.08)),
      child: Text(
        title,
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: colorScheme.primary),
      ),
    );
  }

  DataRow _buildPassengerRow(String type, double base, double tax, double ait, double gross, double discount, double net) {
    return DataRow(
      cells: [
        DataCell(Text(type, style: const TextStyle(fontSize: 12))),
        DataCell(Text('৳${amountFormatter(base.round())}', style: const TextStyle(fontSize: 12))),
        DataCell(Text('৳${amountFormatter(tax.round())}', style: const TextStyle(fontSize: 12))),
        DataCell(Text('৳${amountFormatter(ait.round())}', style: const TextStyle(fontSize: 12))),
        DataCell(Text('৳${amountFormatter(gross.round())}', style: const TextStyle(fontSize: 12))),
        DataCell(Text('৳${amountFormatter(discount.round())}', style: const TextStyle(fontSize: 12))),
        DataCell(Text('৳${amountFormatter(net.round())}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String amount, {required ColorScheme colorScheme, Color? textColor, bool isPayable = false}) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            label,
            style: TextStyle(
              fontSize: isPayable ? 16 : 14,
              fontWeight: isPayable ? FontWeight.bold : FontWeight.w400,
              color: textColor ?? Colors.grey.shade600,
            ),
          ),
        ),
        Text(
          ':',
          style: TextStyle(
            fontSize: isPayable ? 16 : 14,
            fontWeight: isPayable ? FontWeight.bold : FontWeight.w400,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 4,
          child: Text(
            amount,
            style: TextStyle(fontSize: isPayable ? 18 : 14, fontWeight: FontWeight.bold, color: textColor ?? colorScheme.onSurface),
          ),
        ),
      ],
    );
  }
}
