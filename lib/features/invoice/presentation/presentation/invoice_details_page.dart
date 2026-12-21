import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/entities/invoice_details_response_entities.dart';
import '../bloc/invoice_bloc.dart';
import '../bloc/invoice_event.dart';
import '../bloc/invoice_state.dart';

class InvoiceDetailsPage extends StatefulWidget {
  final String invoiceId;

  const InvoiceDetailsPage({super.key, required this.invoiceId});

  @override
  State<InvoiceDetailsPage> createState() => _InvoiceDetailsPageState();
}

class _InvoiceDetailsPageState extends State<InvoiceDetailsPage> {
  @override
  void initState() {
    super.initState();
    context.read<InvoiceBloc>().add(GetInvoiceDetailsEvent(widget.invoiceId));
  }

  String _formatCurrency(dynamic amount) {
    if (amount == null) return '0.00';
    final double val = double.tryParse(amount.toString().replaceAll(',', '')) ?? 0.0;
    final formatter = NumberFormat('#,##0.00', 'en_US');
    return formatter.format(val);
  }

  bool _isValid(dynamic v) {
    if (v == null) return false;
    final s = v.toString().trim().toLowerCase();
    return s.isNotEmpty && s != 'null' && s != 'undefined' && s != '--' && s != 'n/a' && s != '-';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: const CustomAppBar(title: 'Invoice Details'),
      body: SafeArea(
        child: BlocBuilder<InvoiceBloc, InvoiceState>(
          builder: (context, state) {
            if (state is InvoiceDetailsLoadingState) {
              return const Center(child: CircularProgressIndicator(color: AppColors.seed));
            } else if (state is InvoiceDetailsErrorState) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(24.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.error_outline, color: Colors.red, size: 48.sp),
                      SizedBox(height: 12.h),
                      Text(
                        state.message,
                        style: TextStyle(color: Colors.red, fontSize: 14.sp),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 16.h),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.seed),
                        onPressed: () => context.read<InvoiceBloc>().add(GetInvoiceDetailsEvent(widget.invoiceId)),
                        icon: const Icon(Icons.refresh, color: Colors.white),
                        label: const Text('Retry', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ),
              );
            } else if (state is InvoiceDetailsLoadedState) {
              final data = state.invoiceDetailsResponseEntities.data;
              if (data == null) {
                return const Center(child: Text('No invoice details found.'));
              }
              return _buildInvoiceContent(data);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildInvoiceContent(InvoiceDetailsDataEntities data) {
    final double totalAmount = double.tryParse('${data.totalAmount}') ?? 0.0;
    final double dueAmount = double.tryParse('${data.due}') ?? 0.0;
    final double amountPaid = (totalAmount - dueAmount).clamp(0.0, double.infinity);
    final bool isPaid = dueAmount <= 0;

    final String fullName = '${data.firstName ?? ''} ${data.lastName ?? ''}'.trim();
    final String email = _isValid(data.email) ? data.email.toString().trim() : '';
    final String phone = _isValid(data.phoneNumber) ? data.phoneNumber.toString().trim() : '';

    final String invoiceNumber = _isValid(data.invoiceNumber)
        ? data.invoiceNumber.toString().trim()
        : 'ATIC-${(data.id ?? widget.invoiceId).toString().padLeft(7, '0')}';

    final String invoiceDateStr = data.createdAt != null
        ? DateFormat('dd MMM, yyyy').format(data.createdAt!.toLocal())
        : DateFormat('dd MMM, yyyy').format(DateTime.now());

    final String generatedDateStr = data.createdAt != null
        ? DateFormat('dd MMM yyyy, HH:mm').format(data.createdAt!.toLocal())
        : DateFormat('dd MMM yyyy, HH:mm').format(DateTime.now());

    final String refType = (data.refType?.toString().trim() ?? 'Booking').toUpperCase();
    final String refNumber = data.refId?.toString() ?? data.id?.toString() ?? '';
    final String bookingRefStr = '${refType[0]}${refType.substring(1).toLowerCase()} #$refNumber';

    String paymentMethod = 'CASH';
    if (data.moneyReceipt != null && data.moneyReceipt!.isNotEmpty) {
      final method = data.moneyReceipt!.first.paymentType ?? data.moneyReceipt!.first.paymentGateway;
      if (_isValid(method)) {
        paymentMethod = method.toString().toUpperCase();
      }
    }

    String notesText = '';
    if (_isValid(data.details)) {
      notesText = data.details.toString().trim();
    } else {
      notesText = 'Invoice has been created for ${refType.toLowerCase()} id $refNumber.';
    }

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Download Action Button
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 11.h),
                elevation: 0,
              ),
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.invoiceDetailsPdfPreview, arguments: data);
              },
              icon: Icon(Icons.download_rounded, size: 18.sp),
              label: Text(
                'Invoice Download',
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SizedBox(height: 14.h),

          // Main Invoice Document Sheet
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Header Row ──
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left: Logo & Company Info
                    Expanded(
                      flex: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Image.asset(AppImages.logo, height: 36.h, fit: BoxFit.contain),
                          SizedBox(height: 10.h),
                          Text(
                            'Fly MM Trip & Tours',
                            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'House-3, Block-B, Road-1, Level-4, Shop-13, Modina Shopping Complex, Bosila Road, Mohammadpur, Dhaka-1207, Bangladesh.',
                            style: TextStyle(fontSize: 10.sp, color: Colors.grey.shade600, height: 1.35),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Phone: 09617881182, 02223311882, 01901929600',
                            style: TextStyle(fontSize: 10.sp, color: Colors.grey.shade600),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'Email: support@aabrootravels.com',
                            style: TextStyle(fontSize: 10.sp, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 12.w),

                    // Right: INVOICE title, metadata, badge
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'INVOICE',
                            style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.w900, color: Colors.black87, letterSpacing: 0.8),
                          ),
                          SizedBox(height: 6.h),
                          RichText(
                            textAlign: TextAlign.end,
                            text: TextSpan(
                              style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
                              children: [
                                const TextSpan(text: 'Invoice No: '),
                                TextSpan(
                                  text: invoiceNumber,
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 4.h),
                          RichText(
                            textAlign: TextAlign.end,
                            text: TextSpan(
                              style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
                              children: [
                                const TextSpan(text: 'Date: '),
                                TextSpan(
                                  text: invoiceDateStr,
                                  style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 4.h),
                          RichText(
                            textAlign: TextAlign.end,
                            text: TextSpan(
                              style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
                              children: [
                                const TextSpan(text: 'Booking Ref: '),
                                TextSpan(
                                  text: bookingRefStr,
                                  style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 8.h),

                          // Pill Status Badge (UNPAID / PAID)
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 3.5.h),
                            decoration: BoxDecoration(
                              color: isPaid ? const Color(0xFFE8F5E9) : Colors.white,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(color: isPaid ? const Color(0xFF81C784) : Colors.grey.shade300, width: 1.2),
                            ),
                            child: Text(
                              isPaid ? 'PAID' : 'UNPAID',
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.bold,
                                color: isPaid ? const Color(0xFF2E7D32) : Colors.black87,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                Divider(color: Colors.grey.shade200, height: 1, thickness: 1),
                SizedBox(height: 16.h),

                // ── BILLED TO & PAYMENT SUMMARY Box (Responsive Layout) ──
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: const Color(0xFFF1F5F9)),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final bool isCompact = constraints.maxWidth < 440.w;

                      if (isCompact) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // BILLED TO
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'BILLED TO',
                                  style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: Colors.grey.shade500, letterSpacing: 0.6),
                                ),
                                SizedBox(height: 6.h),
                                Text(
                                  fullName.isNotEmpty ? fullName : 'Valued Customer',
                                  style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                                ),
                                if (email.isNotEmpty) ...[
                                  SizedBox(height: 2.h),
                                  Text(
                                    email,
                                    style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
                                  ),
                                ],
                                if (phone.isNotEmpty) ...[
                                  SizedBox(height: 2.h),
                                  Text(
                                    phone,
                                    style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
                                  ),
                                ],
                              ],
                            ),

                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 10.h),
                              child: Divider(color: const Color(0xFFE2E8F0), height: 1, thickness: 0.8),
                            ),

                            // PAYMENT SUMMARY
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'PAYMENT SUMMARY',
                                  style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: Colors.grey.shade500, letterSpacing: 0.6),
                                ),
                                SizedBox(height: 6.h),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Total Amount: ',
                                      style: TextStyle(fontSize: 11.5.sp, color: Colors.grey.shade600),
                                    ),
                                    Text(
                                      'BDT ${_formatCurrency(totalAmount)}',
                                      style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 4.h),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Amount Paid: ',
                                      style: TextStyle(fontSize: 11.5.sp, color: Colors.grey.shade600),
                                    ),
                                    Text(
                                      'BDT ${_formatCurrency(amountPaid)}',
                                      style: TextStyle(fontSize: 11.5.sp, color: Colors.grey.shade600),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 4.h),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Balance Due: ',
                                      style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                                    ),
                                    Text(
                                      'BDT ${_formatCurrency(dueAmount)}',
                                      style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        );
                      }

                      // Wide layout for Tablets / Desktop
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // BILLED TO
                          Expanded(
                            flex: 5,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'BILLED TO',
                                  style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: Colors.grey.shade500, letterSpacing: 0.6),
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  fullName.isNotEmpty ? fullName : 'Valued Customer',
                                  style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                                ),
                                if (email.isNotEmpty) ...[
                                  SizedBox(height: 3.h),
                                  Text(
                                    email,
                                    style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
                                  ),
                                ],
                                if (phone.isNotEmpty) ...[
                                  SizedBox(height: 2.h),
                                  Text(
                                    phone,
                                    style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          SizedBox(width: 16.w),

                          // PAYMENT SUMMARY
                          Expanded(
                            flex: 5,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'PAYMENT SUMMARY',
                                  style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: Colors.grey.shade500, letterSpacing: 0.6),
                                ),
                                SizedBox(height: 8.h),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      'Total Amount: ',
                                      style: TextStyle(fontSize: 11.5.sp, color: Colors.grey.shade600),
                                    ),
                                    Text(
                                      'BDT ${_formatCurrency(totalAmount)}',
                                      style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 4.h),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      'Amount Paid: ',
                                      style: TextStyle(fontSize: 11.5.sp, color: Colors.grey.shade600),
                                    ),
                                    Text(
                                      'BDT ${_formatCurrency(amountPaid)}',
                                      style: TextStyle(fontSize: 11.5.sp, color: Colors.grey.shade600),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 4.h),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      'Balance Due: ',
                                      style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                                    ),
                                    Text(
                                      'BDT ${_formatCurrency(dueAmount)}',
                                      style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                SizedBox(height: 18.h),

                // ── Item Details Table ──
                _buildItemsTable(data),
                SizedBox(height: 18.h),

                // ── Subtotal / Summary Right Aligned (Responsive) ──
                Align(
                  alignment: Alignment.centerRight,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final double summaryWidth = (constraints.maxWidth * 0.75).clamp(240.0, 320.0).w;
                      return SizedBox(
                        width: summaryWidth,
                        child: Column(
                          children: [
                            _buildSummaryRow('Subtotal:', 'BDT ${_formatCurrency(totalAmount)}'),
                            SizedBox(height: 6.h),
                            _buildSummaryRow('Total Amount:', 'BDT ${_formatCurrency(totalAmount)}'),
                            SizedBox(height: 6.h),
                            _buildSummaryRow('Amount Paid:', 'BDT ${_formatCurrency(amountPaid)}', isMuted: true),
                            SizedBox(height: 10.h),

                            // Highlighted Amount Due Box
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(6.r),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Amount Due:',
                                    style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                                  ),
                                  SizedBox(width: 8.w),
                                  Flexible(
                                    child: Text(
                                      'BDT ${_formatCurrency(dueAmount)}',
                                      textAlign: TextAlign.right,
                                      style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 22.h),
                Divider(color: Colors.grey.shade200, height: 1, thickness: 1),
                SizedBox(height: 14.h),

                // ── Footer Notes & Company Info (Responsive) ──
                LayoutBuilder(
                  builder: (context, constraints) {
                    final bool isCompact = constraints.maxWidth < 440.w;

                    if (isCompact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Notes
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Notes:',
                                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                notesText,
                                style: TextStyle(fontSize: 10.5.sp, color: Colors.grey.shade600, height: 1.35),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                'Payment method: $paymentMethod.',
                                style: TextStyle(fontSize: 10.5.sp, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),

                          // Company Info
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Fly MM Trip & Tours Ltd.',
                                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                'Email: support@aabrootravels.com | Phone: 09617881182',
                                style: TextStyle(fontSize: 10.sp, color: Colors.grey.shade600),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                'Generated: $generatedDateStr',
                                style: TextStyle(fontSize: 9.5.sp, color: Colors.grey.shade500),
                              ),
                            ],
                          ),
                        ],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left: Notes
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Notes:',
                                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                notesText,
                                style: TextStyle(fontSize: 10.5.sp, color: Colors.grey.shade600, height: 1.35),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                'Payment method: $paymentMethod.',
                                style: TextStyle(fontSize: 10.5.sp, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 14.w),

                        // Right: Authority Contact & Timestamp
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Fly MM Trip & Tours Ltd.',
                                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                'Email: support@aabrootravels.com | Phone: 09617881182',
                                style: TextStyle(fontSize: 10.sp, color: Colors.grey.shade600),
                                textAlign: TextAlign.end,
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                'Generated: $generatedDateStr',
                                style: TextStyle(fontSize: 9.5.sp, color: Colors.grey.shade500),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }

  Widget _buildItemsTable(InvoiceDetailsDataEntities data) {
    String itemTitle = 'Service Booking';
    String itemSubtitle = '';
    String refDetail1 = '';
    String refDetail2 = '';
    String baseFare = '0.00';
    String tax = '0.00';
    String total = _formatCurrency(data.totalAmount);

    final refType = data.refType?.toString().toLowerCase();

    if (refType == 'flight' && data.flightData != null) {
      final flight = data.flightData!;
      itemTitle = 'Air Ticket Booking';
      itemSubtitle = (flight.journeyType?.toString() ?? 'ONE WAY').toUpperCase();
      refDetail1 = 'PNR: ${flight.pnrCode != null ? flight.pnrCode.toString() : 'null'}';
      refDetail2 = flight.route?.toString() ?? '';
      baseFare = _formatCurrency(flight.baseFare);
      tax = _formatCurrency(flight.totalTax);
    } else if (refType == 'visa' && data.visaData != null) {
      final visa = data.visaData!;
      itemTitle = 'Visa Service';
      itemSubtitle = visa.countryName?.toString().toUpperCase() ?? '';
      refDetail1 = 'Passengers: ${visa.totalPassenger ?? 1}';
      refDetail2 = 'Processing Fee: ${_formatCurrency(visa.processingFee)}';
      baseFare = _formatCurrency(visa.visaFee);
      tax = _formatCurrency(visa.processingFee);
    } else if ((refType == 'tour' || refType == 'umrah') && (data.tourData != null || data.umrahData != null)) {
      final tour = data.tourData ?? data.umrahData!;
      itemTitle = refType == 'umrah' ? 'Umrah Package Booking' : 'Tour Package Booking';
      itemSubtitle = tour.tourName?.toString().toUpperCase() ?? '';
      refDetail1 = tour.countryName?.toString() ?? '';
      refDetail2 = 'Adult: ${tour.travelerAdult ?? 0}, Child: ${tour.travelerChild ?? 0}';
      baseFare = _formatCurrency(tour.adultPrice);
      tax = '0.00';
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final double tableWidth = constraints.maxWidth > 560.w ? constraints.maxWidth : 560.w;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: SizedBox(
            width: tableWidth,
            child: Column(
              children: [
                // Table Header
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                  decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(4.r)),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          'ITEM DESCRIPTION',
                          style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.bold, color: Colors.grey.shade600),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          'REFERENCE / DETAILS',
                          style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.bold, color: Colors.grey.shade600),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          'BASE FARE',
                          textAlign: TextAlign.right,
                          style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.bold, color: Colors.grey.shade600),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          'TAX',
                          textAlign: TextAlign.right,
                          style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.bold, color: Colors.grey.shade600),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          'TOTAL (BDT)',
                          textAlign: TextAlign.right,
                          style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.bold, color: Colors.grey.shade600),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(color: Colors.grey.shade200, height: 1, thickness: 1),

                // Table Body Row
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              itemTitle,
                              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                            ),
                            if (itemSubtitle.isNotEmpty) ...[
                              SizedBox(height: 2.h),
                              Text(
                                itemSubtitle,
                                style: TextStyle(fontSize: 9.5.sp, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (refDetail1.isNotEmpty)
                              Text(
                                refDetail1,
                                style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade700),
                              ),
                            if (refDetail2.isNotEmpty) ...[
                              SizedBox(height: 2.h),
                              Text(
                                refDetail2,
                                style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade700),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          baseFare,
                          textAlign: TextAlign.right,
                          style: TextStyle(fontSize: 11.5.sp, color: Colors.black87),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          tax,
                          textAlign: TextAlign.right,
                          style: TextStyle(fontSize: 11.5.sp, color: Colors.black87),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          total,
                          textAlign: TextAlign.right,
                          style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(color: Colors.grey.shade200, height: 1, thickness: 1),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isMuted = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12.sp, color: isMuted ? Colors.grey.shade500 : Colors.grey.shade600),
        ),
        SizedBox(width: 8.w),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: isMuted ? FontWeight.normal : FontWeight.bold,
              color: isMuted ? Colors.grey.shade600 : Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}
