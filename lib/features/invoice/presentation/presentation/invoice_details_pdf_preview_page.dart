import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/entities/invoice_details_response_entities.dart';
import '../bloc/invoice_bloc.dart';
import '../bloc/invoice_event.dart';
import '../bloc/invoice_state.dart';

class InvoiceDetailsPdfPreviewPage extends StatefulWidget {
  final InvoiceDetailsDataEntities? invoiceData;
  final String? invoiceId;

  const InvoiceDetailsPdfPreviewPage({super.key, this.invoiceData, this.invoiceId});

  @override
  State<InvoiceDetailsPdfPreviewPage> createState() => _InvoiceDetailsPdfPreviewPageState();

  static String _formatCurrency(dynamic amount) {
    if (amount == null) return '0.00';
    final double val = double.tryParse(amount.toString().replaceAll(',', '')) ?? 0.0;
    final formatter = NumberFormat('#,##0.00', 'en_US');
    return formatter.format(val);
  }

  static bool _isValid(dynamic v) {
    if (v == null) return false;
    final s = v.toString().trim().toLowerCase();
    return s.isNotEmpty && s != 'null' && s != 'undefined' && s != '--' && s != 'n/a' && s != '-';
  }

  static Future<Uint8List> generateInvoicePdf(PdfPageFormat format, InvoiceDetailsDataEntities data) async {
    final doc = pw.Document();

    pw.ImageProvider? logoImage;
    try {
      logoImage = await imageFromAssetBundle(AppImages.logo);
    } catch (_) {
      // Fallback if logo fails
    }

    final double totalAmount = double.tryParse('${data.totalAmount}') ?? 0.0;
    final double dueAmount = double.tryParse('${data.due}') ?? 0.0;
    final double amountPaid = (totalAmount - dueAmount).clamp(0.0, double.infinity);
    final bool isPaid = dueAmount <= 0;

    final String fullName = '${data.firstName ?? ''} ${data.lastName ?? ''}'.trim();
    final String email = _isValid(data.email) ? data.email.toString().trim() : '';
    final String phone = _isValid(data.phoneNumber) ? data.phoneNumber.toString().trim() : '';

    final String invoiceNumber = _isValid(data.invoiceNumber)
        ? data.invoiceNumber.toString().trim()
        : 'ATIC-${(data.id ?? '').toString().padLeft(7, '0')}';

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

    // Determine Item Details for Table
    String itemTitle = 'Service Booking';
    String itemSubtitle = '';
    String refDetail1 = '';
    String refDetail2 = '';
    String baseFare = '0.00';
    String tax = '0.00';
    String total = _formatCurrency(data.totalAmount);

    final refTypeLower = data.refType?.toString().toLowerCase();

    if (refTypeLower == 'flight' && data.flightData != null) {
      final flight = data.flightData!;
      itemTitle = 'Air Ticket Booking';
      itemSubtitle = (flight.journeyType?.toString() ?? 'ONE WAY').toUpperCase();
      refDetail1 = 'PNR: ${flight.pnrCode != null ? flight.pnrCode.toString() : 'null'}';
      refDetail2 = flight.route?.toString() ?? '';
      baseFare = _formatCurrency(flight.baseFare);
      tax = _formatCurrency(flight.totalTax);
    } else if (refTypeLower == 'visa' && data.visaData != null) {
      final visa = data.visaData!;
      itemTitle = 'Visa Service';
      itemSubtitle = visa.countryName?.toString().toUpperCase() ?? '';
      refDetail1 = 'Passengers: ${visa.totalPassenger ?? 1}';
      refDetail2 = 'Processing Fee: ${_formatCurrency(visa.processingFee)}';
      baseFare = _formatCurrency(visa.visaFee);
      tax = _formatCurrency(visa.processingFee);
    } else if ((refTypeLower == 'tour' || refTypeLower == 'umrah') && (data.tourData != null || data.umrahData != null)) {
      final tour = data.tourData ?? data.umrahData!;
      itemTitle = refTypeLower == 'umrah' ? 'Umrah Package Booking' : 'Tour Package Booking';
      itemSubtitle = tour.tourName?.toString().toUpperCase() ?? '';
      refDetail1 = tour.countryName?.toString() ?? '';
      refDetail2 = 'Adult: ${tour.travelerAdult ?? 0}, Child: ${tour.travelerChild ?? 0}';
      baseFare = _formatCurrency(tour.adultPrice);
      tax = '0.00';
    }

    const lightGreyBg = PdfColor.fromInt(0xffF8FAFC);
    const borderColor = PdfColor.fromInt(0xffE2E8F0);
    const darkTextColor = PdfColor.fromInt(0xff000000);
    const mutedTextColor = PdfColor.fromInt(0xff2E3135);

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 36, vertical: 34),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // ── Header Row ──
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Left: Logo & Company Address
                  pw.Expanded(
                    flex: 6,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        if (logoImage != null)
                          pw.Container(
                            height: 38,
                            alignment: pw.Alignment.centerLeft,
                            child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                          )
                        else
                          pw.Text(
                            'Fly MM Trip',
                            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xffCC2C22)),
                          ),
                        pw.SizedBox(height: 10),
                        pw.Text(
                          'Fly MM Trip & Tours',
                          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text(
                          'House-3, Block-B, Road-1, Level-4, Shop-13, Modina Shopping Complex, Bosila Road, Mohammadpur, Dhaka-1207, Bangladesh.',
                          style: const pw.TextStyle(fontSize: 7.5, color: mutedTextColor, lineSpacing: 1.4),
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text('Phone: 09617881182, 02223311882, 01901929600', style: const pw.TextStyle(fontSize: 7.5, color: mutedTextColor)),
                        pw.SizedBox(height: 2),
                        pw.Text('Email: support@aabrootravels.com', style: const pw.TextStyle(fontSize: 7.5, color: mutedTextColor)),
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 16),

                  // Right: INVOICE title & metadata
                  pw.Expanded(
                    flex: 4,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          'INVOICE',
                          style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: darkTextColor, letterSpacing: 0.8),
                        ),
                        pw.SizedBox(height: 6),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.end,
                          children: [
                            pw.Text('Invoice No: ', style: const pw.TextStyle(fontSize: 8, color: mutedTextColor)),
                            pw.Text(
                              invoiceNumber,
                              style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                            ),
                          ],
                        ),
                        pw.SizedBox(height: 3),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.end,
                          children: [
                            pw.Text('Date: ', style: const pw.TextStyle(fontSize: 8, color: mutedTextColor)),
                            pw.Text(
                              invoiceDateStr,
                              style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                            ),
                          ],
                        ),
                        pw.SizedBox(height: 3),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.end,
                          children: [
                            pw.Text('Booking Ref: ', style: const pw.TextStyle(fontSize: 8, color: mutedTextColor)),
                            pw.Text(
                              bookingRefStr,
                              style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                            ),
                          ],
                        ),
                        pw.SizedBox(height: 8),

                        // Pill Badge (UNPAID / PAID)
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 3.5),
                          decoration: pw.BoxDecoration(
                            color: isPaid ? const PdfColor.fromInt(0xffE8F5E9) : PdfColors.white,
                            borderRadius: pw.BorderRadius.circular(12),
                            border: pw.Border.all(color: isPaid ? const PdfColor.fromInt(0xff81C784) : borderColor, width: 1),
                          ),
                          child: pw.Text(
                            isPaid ? 'PAID' : 'UNPAID',
                            style: pw.TextStyle(
                              fontSize: 8.5,
                              fontWeight: pw.FontWeight.bold,
                              color: isPaid ? const PdfColor.fromInt(0xff2E7D32) : darkTextColor,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 14),
              pw.Divider(color: borderColor, height: 1, thickness: 0.8),
              pw.SizedBox(height: 14),

              // ── BILLED TO & PAYMENT SUMMARY Box ──
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: pw.BoxDecoration(
                  color: lightGreyBg,
                  borderRadius: pw.BorderRadius.circular(6),
                  border: pw.Border.all(color: const PdfColor.fromInt(0xffF1F5F9), width: 0.8),
                ),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    // BILLED TO
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'BILLED TO',
                            style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: mutedTextColor, letterSpacing: 0.5),
                          ),
                          pw.SizedBox(height: 5),
                          pw.Text(
                            fullName.isNotEmpty ? fullName : 'Valued Customer',
                            style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                          ),
                          if (email.isNotEmpty) ...[
                            pw.SizedBox(height: 2),
                            pw.Text(email, style: const pw.TextStyle(fontSize: 7.5, color: mutedTextColor)),
                          ],
                          if (phone.isNotEmpty) ...[
                            pw.SizedBox(height: 1.5),
                            pw.Text(phone, style: const pw.TextStyle(fontSize: 7.5, color: mutedTextColor)),
                          ],
                        ],
                      ),
                    ),
                    pw.SizedBox(width: 12),

                    // PAYMENT SUMMARY
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text(
                            'PAYMENT SUMMARY',
                            style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: mutedTextColor, letterSpacing: 0.5),
                          ),
                          pw.SizedBox(height: 5),
                          pw.Row(
                            mainAxisAlignment: pw.MainAxisAlignment.end,
                            children: [
                              pw.Text('Total Amount: ', style: const pw.TextStyle(fontSize: 8, color: mutedTextColor)),
                              pw.Text(
                                'BDT ${_formatCurrency(totalAmount)}',
                                style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                              ),
                            ],
                          ),
                          pw.SizedBox(height: 2.5),
                          pw.Row(
                            mainAxisAlignment: pw.MainAxisAlignment.end,
                            children: [
                              pw.Text('Amount Paid: ', style: const pw.TextStyle(fontSize: 8, color: mutedTextColor)),
                              pw.Text('BDT ${_formatCurrency(amountPaid)}', style: const pw.TextStyle(fontSize: 8, color: mutedTextColor)),
                            ],
                          ),
                          pw.SizedBox(height: 2.5),
                          pw.Row(
                            mainAxisAlignment: pw.MainAxisAlignment.end,
                            children: [
                              pw.Text(
                                'Balance Due: ',
                                style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                              ),
                              pw.Text(
                                'BDT ${_formatCurrency(dueAmount)}',
                                style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 16),

              // ── Items Table ──
              pw.Container(
                decoration: const pw.BoxDecoration(
                  color: lightGreyBg,
                  borderRadius: pw.BorderRadius.vertical(top: pw.Radius.circular(4)),
                ),
                padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                      flex: 3,
                      child: pw.Text(
                        'ITEM DESCRIPTION',
                        style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: mutedTextColor),
                      ),
                    ),
                    pw.Expanded(
                      flex: 3,
                      child: pw.Text(
                        'REFERENCE / DETAILS',
                        style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: mutedTextColor),
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        'BASE FARE',
                        textAlign: pw.TextAlign.right,
                        style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: mutedTextColor),
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        'TAX',
                        textAlign: pw.TextAlign.right,
                        style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: mutedTextColor),
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        'TOTAL (BDT)',
                        textAlign: pw.TextAlign.right,
                        style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: mutedTextColor),
                      ),
                    ),
                  ],
                ),
              ),
              pw.Divider(color: borderColor, height: 1, thickness: 0.8),

              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      flex: 3,
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            itemTitle,
                            style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                          ),
                          if (itemSubtitle.isNotEmpty) ...[
                            pw.SizedBox(height: 1.5),
                            pw.Text(itemSubtitle, style: const pw.TextStyle(fontSize: 7, color: mutedTextColor)),
                          ],
                        ],
                      ),
                    ),
                    pw.Expanded(
                      flex: 3,
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          if (refDetail1.isNotEmpty) pw.Text(refDetail1, style: const pw.TextStyle(fontSize: 7.5, color: darkTextColor)),
                          if (refDetail2.isNotEmpty) ...[
                            pw.SizedBox(height: 1.5),
                            pw.Text(refDetail2, style: const pw.TextStyle(fontSize: 7.5, color: darkTextColor)),
                          ],
                        ],
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        baseFare,
                        textAlign: pw.TextAlign.right,
                        style: const pw.TextStyle(fontSize: 8, color: darkTextColor),
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        tax,
                        textAlign: pw.TextAlign.right,
                        style: const pw.TextStyle(fontSize: 8, color: darkTextColor),
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        total,
                        textAlign: pw.TextAlign.right,
                        style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                      ),
                    ),
                  ],
                ),
              ),
              pw.Divider(color: borderColor, height: 1, thickness: 0.8),
              pw.SizedBox(height: 14),

              // ── Subtotal / Summary Right Aligned ──
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.SizedBox(
                  width: 210,
                  child: pw.Column(
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Subtotal:', style: const pw.TextStyle(fontSize: 8, color: mutedTextColor)),
                          pw.Text(
                            'BDT ${_formatCurrency(totalAmount)}',
                            style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                          ),
                        ],
                      ),
                      pw.SizedBox(height: 4),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Total Amount:', style: const pw.TextStyle(fontSize: 8, color: mutedTextColor)),
                          pw.Text(
                            'BDT ${_formatCurrency(totalAmount)}',
                            style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                          ),
                        ],
                      ),
                      pw.SizedBox(height: 4),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Amount Paid:', style: const pw.TextStyle(fontSize: 8, color: mutedTextColor)),
                          pw.Text('BDT ${_formatCurrency(amountPaid)}', style: const pw.TextStyle(fontSize: 8, color: mutedTextColor)),
                        ],
                      ),
                      pw.SizedBox(height: 8),

                      // Highlighted Amount Due Box
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: pw.BoxDecoration(
                          color: lightGreyBg,
                          borderRadius: pw.BorderRadius.circular(5),
                          border: pw.Border.all(color: borderColor, width: 0.8),
                        ),
                        child: pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              'Amount Due:',
                              style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                            ),
                            pw.Text(
                              'BDT ${_formatCurrency(dueAmount)}',
                              style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              pw.SizedBox(height: 24),
              pw.Divider(color: borderColor, height: 1, thickness: 0.8),
              pw.SizedBox(height: 12),

              // ── Footer: Notes & Authority Info ──
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Left: Notes
                  pw.Expanded(
                    flex: 5,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Notes:',
                          style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text(notesText, style: const pw.TextStyle(fontSize: 7.5, color: mutedTextColor, lineSpacing: 1.3)),
                        pw.SizedBox(height: 1.5),
                        pw.Text('Payment method: $paymentMethod.', style: const pw.TextStyle(fontSize: 7.5, color: mutedTextColor)),
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 14),

                  // Right: Company Info & Timestamp
                  pw.Expanded(
                    flex: 5,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          'Fly MM Trip & Tours Ltd.',
                          style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          'Email: support@aabrootravels.com | Phone: 09617881182',
                          style: const pw.TextStyle(fontSize: 7.5, color: mutedTextColor),
                          textAlign: pw.TextAlign.right,
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text('Generated: $generatedDateStr', style: const pw.TextStyle(fontSize: 7, color: mutedTextColor)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    return doc.save();
  }
}

class _InvoiceDetailsPdfPreviewPageState extends State<InvoiceDetailsPdfPreviewPage> {
  @override
  void initState() {
    super.initState();
    if (widget.invoiceData == null && widget.invoiceId != null) {
      context.read<InvoiceBloc>().add(GetInvoiceDetailsEvent(widget.invoiceId!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Invoice PDF Preview', backgroundColor: Colors.white),
      body: widget.invoiceData != null
          ? _buildPdfPreview(widget.invoiceData!)
          : BlocBuilder<InvoiceBloc, InvoiceState>(
              builder: (context, state) {
                if (state is InvoiceDetailsLoadingState) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.seed));
                } else if (state is InvoiceDetailsErrorState) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red, size: 48),
                          const SizedBox(height: 12),
                          Text(
                            state.message,
                            style: const TextStyle(color: Colors.red, fontSize: 14),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.seed),
                            onPressed: () {
                              if (widget.invoiceId != null) {
                                context.read<InvoiceBloc>().add(GetInvoiceDetailsEvent(widget.invoiceId!));
                              }
                            },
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
                  return _buildPdfPreview(data);
                }
                return const SizedBox.shrink();
              },
            ),
    );
  }

  Widget _buildPdfPreview(InvoiceDetailsDataEntities data) {
    return ExcludeSemantics(
      child: PdfPreview(
        maxPageWidth: 700,
        canChangeOrientation: false,
        canChangePageFormat: false,
        canDebug: false,
        pdfFileName: 'Invoice_${data.invoiceNumber ?? data.id ?? 'document'}.pdf',
        loadingWidget: const Center(child: CircularProgressIndicator(color: AppColors.seed)),
        build: (format) => InvoiceDetailsPdfPreviewPage.generateInvoicePdf(format, data),
      ),
    );
  }
}
