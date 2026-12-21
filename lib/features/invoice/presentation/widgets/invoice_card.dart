import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fly_mm_trip/core/utilities/amount_formatter.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../flight_booking_history/presentation/widgets/copy_button.dart';
import '../../domain/entities/invoice_list_response_entities.dart';

class InvoiceCard extends StatelessWidget {
  final InvoiceListResponseDataEntities invoice;

  const InvoiceCard({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    bool isValid(dynamic v) {
      if (v == null) return false;
      final s = v.toString().trim().toLowerCase();
      return s.isNotEmpty && s != 'null' && s != 'undefined' && s != '--' && s != 'n/a' && s != '#n/a';
    }

    final bool isPaid = invoice.due == null || invoice.due.toString().toLowerCase() == '--' || (double.tryParse(invoice.due.toString()) ?? 0) <= 0;
    final String fullName = '${invoice.firstName ?? ''} ${invoice.lastName ?? ''}'.trim();
    final String displayName = isValid(fullName)
        ? fullName
        : (isValid(invoice.username) ? invoice.username.toString().trim() : 'Customer');

    final String rawInv = invoice.invoiceNumber?.toString().trim() ?? '';
    final bool hasValidInv = isValid(rawInv);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 15, spreadRadius: 2, offset: const Offset(0, 8))],
        border: Border.all(color: Colors.grey.shade100, width: 1.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [AppColors.seed, Color(0xFFE53935)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'INVOICE',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2, color: Colors.white.withValues(alpha: 0.8)),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            if (hasValidInv) ...[
                              Text(
                                rawInv,
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
                              ),
                              const SizedBox(width: 8),
                              CopyButton(textToCopy: rawInv, iconColor: Colors.white70, copiedColor: Colors.greenAccent),
                            ] else
                              const Text(
                                'Invoice Details',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Amount Details Section
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              color: Colors.grey.shade50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildAmountColumn('Total Amount', 'BDT ${amountFormatter(invoice.totalAmount)}', Colors.black87),
                  _buildAmountColumn(
                    'Amount Due',
                    'BDT ${amountFormatter(invoice.due)}',
                    isPaid ? Colors.green.shade600 : Colors.orange.shade700,
                    crossAxisAlignment: CrossAxisAlignment.end,
                  ),
                ],
              ),
            ),

            // Dashed Divider
            Row(
              children: List.generate(
                300 ~/ 5,
                (index) => Expanded(child: Container(color: index % 2 == 0 ? Colors.transparent : Colors.grey.shade300, height: 1.5)),
              ),
            ),

            // Customer and Booking Details
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isValid(displayName))
                    _buildPremiumInfoRow(Icons.person, 'Customer', displayName),
                  if (isValid(invoice.email)) ...[
                    const SizedBox(height: 16),
                    _buildPremiumInfoRow(Icons.email, 'Email', invoice.email.toString().trim()),
                  ],
                  if (isValid(invoice.phoneNumber)) ...[
                    const SizedBox(height: 16),
                    _buildPremiumInfoRow(Icons.phone, 'Phone', invoice.phoneNumber.toString().trim()),
                  ],
                  if (isValid(invoice.pnrCode)) ...[
                    const SizedBox(height: 16),
                    _buildPremiumInfoRow(Icons.airplane_ticket, 'PNR', invoice.pnrCode.toString().trim()),
                  ],
                ],
              ),
            ),

            // Bottom Footer
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (invoice.createdAt != null)
                    Row(
                      children: [
                        Icon(Icons.calendar_month, size: 14, color: Colors.grey.shade600),
                        const SizedBox(width: 6),
                        Text(
                          DateFormat('dd MMM yyyy, hh:mm a').format(invoice.createdAt!.toLocal()),
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600),
                        ),
                      ],
                    )
                  else
                    const SizedBox.shrink(),
                  if (invoice.refType != null && invoice.refType.toString().trim().isNotEmpty)
                    Row(
                      children: [
                        Text('Type:', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                        const SizedBox(width: 4),
                        Text(
                          invoice.refType.toString().trim(),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.black87),
                        ),
                      ],
                    )
                  else
                    const SizedBox.shrink(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountColumn(String label, String amount, Color amountColor, {CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.start}) {
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade500),
        ),
        const SizedBox(height: 4),
        Text(
          amount,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: amountColor),
        ),
      ],
    );
  }

  Widget _buildPremiumInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.08), shape: BoxShape.circle),
          child: Icon(icon, size: 16, color: AppColors.seed),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade500, letterSpacing: 0.3),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
