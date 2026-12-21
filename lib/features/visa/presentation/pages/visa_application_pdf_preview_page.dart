import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/entities/visa_application_details_response_entities.dart';

class VisaApplicationPdfPreviewPage extends StatelessWidget {
  final VisaApplicationDetailsResponseDataEntities data;

  const VisaApplicationPdfPreviewPage({super.key, required this.data});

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

  static String _formatDate(DateTime? date, String pattern) {
    if (date == null) return '--';
    try {
      return DateFormat(pattern).format(date.toLocal());
    } catch (_) {
      return date.toString().split(' ').first;
    }
  }

  static Future<Uint8List> generateVisaApplicationPdf(PdfPageFormat format, VisaApplicationDetailsResponseDataEntities data) async {
    final doc = pw.Document();

    pw.ImageProvider? logoImage;
    try {
      logoImage = await imageFromAssetBundle(AppImages.logo);
    } catch (_) {
      // Fallback if logo asset cannot be loaded
    }

    const primaryBlue = PdfColor.fromInt(0xff1E3A8A); // #1E3A8A
    const borderColor = PdfColor.fromInt(0xff94A3B8); // #94A3B8
    const darkTextColor = PdfColor.fromInt(0xff0F172A); // #0F172A
    const slateTextColor = PdfColor.fromInt(0xff475569); // #475569
    const mutedTextColor = PdfColor.fromInt(0xff64748B); // #64748B
    const lightGreyBg = PdfColor.fromInt(0xffF1F5F9); // #F1F5F9
    const tableHeaderBg = PdfColor.fromInt(0xffF8FAFC); // #F8FAFC
    const noteBlue = PdfColor.fromInt(0xff0284C7); // #0284C7

    // Booking Reference
    final rawBookingRef = data.bookingRef?.toString().trim();
    final bool hasValidBookingRef = _isValid(rawBookingRef);
    final bookingRefStr = hasValidBookingRef ? rawBookingRef! : 'AVB-${(data.id ?? '').toString().padLeft(5, '0')}';

    // Application Date
    final applicationDateStr = data.applicationDate != null ? _formatDate(data.applicationDate, 'EEE, dd MMM, yyyy') : '';

    // Status
    String status = 'PENDING';
    if (data.trackingData != null && data.trackingData!.isNotEmpty) {
      final s = data.trackingData!.last.status?.toString();
      if (_isValid(s)) status = s!.trim().toUpperCase();
    }
    PdfColor statusColor = const PdfColor.fromInt(0xffD97706); // Amber
    if (status.contains('APPROV')) {
      statusColor = const PdfColor.fromInt(0xff16A34A);
    } else if (status.contains('REJECT')) {
      statusColor = const PdfColor.fromInt(0xffDC2626);
    }

    // Travelers
    final travelers = data.travelerData ?? [];
    final int travelerCount = travelers.isNotEmpty ? travelers.length : (int.tryParse(data.traveler?.toString() ?? '1') ?? 1);

    // Amounts
    final double visaFee = double.tryParse(data.visaFee?.toString() ?? '0') ?? 0.0;
    final double processingFee = double.tryParse(data.processingFee?.toString() ?? '0') ?? 0.0;
    final double payable = double.tryParse(data.payable?.toString() ?? '${visaFee + processingFee}') ?? (visaFee + processingFee);

    final double ratePerPersonVisa = travelerCount > 0 ? (visaFee / travelerCount) : visaFee;
    final double ratePerPersonProcessing = travelerCount > 0 ? (processingFee / travelerCount) : processingFee;

    // Contact info
    final nameParts = [if (_isValid(data.firstName)) data.firstName.toString().trim(), if (_isValid(data.lastName)) data.lastName.toString().trim()];
    final String primaryContact = nameParts.isNotEmpty ? nameParts.join(' ') : (_isValid(data.username) ? data.username.toString().trim() : '--');
    final String phone = _isValid(data.contactNumber) ? data.contactNumber.toString().trim() : '--';
    final String email = _isValid(data.contactEmail)
        ? data.contactEmail.toString().trim()
        : (_isValid(data.email) ? data.email.toString().trim() : '--');
    final String whatsapp = _isValid(data.whatsappNumber)
        ? data.whatsappNumber.toString().trim()
        : (_isValid(data.contactNumber) ? data.contactNumber.toString().trim() : '--');

    // Visa Details
    final String visaCategory = _isValid(data.type) ? data.type.toString().trim() : 'Tourist';
    final String maxValidity = _isValid(data.maxValidity) ? data.maxValidity.toString().trim() : '--';

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 35, vertical: 28),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // ── Top Title ──
              pw.Center(
                child: pw.Text(
                  'VISA APPLICATION SUMMARY & E-RECEIPT',
                  style: pw.TextStyle(fontSize: 12.5, fontWeight: pw.FontWeight.bold, color: primaryBlue, letterSpacing: 0.5),
                ),
              ),
              pw.SizedBox(height: 12),

              // ── Company Info (Left) & Logo / Ref (Right) ──
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  // Left: Company addresses
                  pw.Expanded(
                    flex: 6,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Fly MM Trip',
                          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text(
                          'Head Office: House-3, Block-B, Road-1, Level-4, Shop-13, Modina Shopping Complex, Bosila Road, Mohammadpur, Dhaka-1207, Bangladesh.',
                          style: const pw.TextStyle(fontSize: 6.5, color: slateTextColor, lineSpacing: 1.15),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          'Mohammadpur Branch: Washmiyum Tower, 1/1, Block-E, Shatmasjid Road, 7th Floor, Mohammadpur, Dhaka-1207, Bangladesh.',
                          style: const pw.TextStyle(fontSize: 6.5, color: slateTextColor, lineSpacing: 1.15),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          'Banani Branch: Colibri Apartment, House No-60, Road No-08, Block-C, Banani, Dhaka-1213.',
                          style: const pw.TextStyle(fontSize: 6.5, color: slateTextColor, lineSpacing: 1.15),
                        ),
                        pw.SizedBox(height: 3),
                        pw.RichText(
                          text: pw.TextSpan(
                            children: [
                              pw.TextSpan(
                                text: 'Hotline: ',
                                style: pw.TextStyle(fontSize: 6.5, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                              ),
                              const pw.TextSpan(
                                text: '09617881182, 02223311882, 01901929600 | ',
                                style: pw.TextStyle(fontSize: 6.5, color: darkTextColor),
                              ),
                              pw.TextSpan(
                                text: 'Email: ',
                                style: pw.TextStyle(fontSize: 6.5, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                              ),
                              const pw.TextSpan(
                                text: 'support@aabrootravels.com',
                                style: pw.TextStyle(fontSize: 6.5, color: darkTextColor),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 14),

                  // Right: Logo, Application Ref, Date
                  pw.Expanded(
                    flex: 4,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        if (logoImage != null)
                          pw.Container(
                            height: 28,
                            alignment: pw.Alignment.centerRight,
                            child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                          )
                        else
                          pw.Text(
                            'Fly MM Trip',
                            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xffCC2C22)),
                          ),
                        pw.SizedBox(height: 6),
                        pw.RichText(
                          textAlign: pw.TextAlign.right,
                          text: pw.TextSpan(
                            children: [
                              const pw.TextSpan(
                                text: 'Application Ref: ',
                                style: pw.TextStyle(fontSize: 7.5, color: darkTextColor),
                              ),
                              pw.TextSpan(
                                text: bookingRefStr,
                                style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: primaryBlue),
                              ),
                            ],
                          ),
                        ),
                        if (applicationDateStr.isNotEmpty) ...[
                          pw.SizedBox(height: 2),
                          pw.RichText(
                            textAlign: pw.TextAlign.right,
                            text: pw.TextSpan(
                              children: [
                                const pw.TextSpan(
                                  text: 'Application Date: ',
                                  style: pw.TextStyle(fontSize: 7, color: slateTextColor),
                                ),
                                pw.TextSpan(
                                  text: applicationDateStr,
                                  style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 12),

              // ── Application ID & Status Bar ──
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: borderColor, width: 0.8),
                  borderRadius: pw.BorderRadius.circular(3),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Row(
                      children: [
                        pw.Text(
                          'Application ID: ',
                          style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                        ),
                        pw.Text(
                          '${data.id ?? ''}  ',
                          style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                        ),
                        pw.Text(
                          '($travelerCount Traveler${travelerCount > 1 ? 's' : ''})',
                          style: const pw.TextStyle(fontSize: 7.5, color: mutedTextColor),
                        ),
                      ],
                    ),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 3.5),
                      decoration: pw.BoxDecoration(color: statusColor, borderRadius: pw.BorderRadius.circular(3)),
                      child: pw.Text(
                        status,
                        style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 10),

              // ── Side-by-Side: Visa Details & Contact Info ──
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Left Card: VISA APPLICATION DETAILS
                  pw.Expanded(
                    child: pw.Container(
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: borderColor, width: 0.8),
                        borderRadius: pw.BorderRadius.circular(3),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                        children: [
                          pw.Container(
                            padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4.5),
                            color: lightGreyBg,
                            child: pw.Text(
                              'VISA APPLICATION DETAILS',
                              style: pw.TextStyle(
                                fontSize: 7,
                                fontWeight: pw.FontWeight.bold,
                                color: const PdfColor.fromInt(0xff1E293B),
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Row(
                                  children: [
                                    pw.Text('Visa Category: ', style: const pw.TextStyle(fontSize: 7, color: mutedTextColor)),
                                    pw.Text(
                                      visaCategory,
                                      style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                                    ),
                                  ],
                                ),
                                pw.SizedBox(height: 3.5),
                                pw.Row(
                                  children: [
                                    pw.Text('Max Validity: ', style: const pw.TextStyle(fontSize: 7, color: mutedTextColor)),
                                    pw.Text(
                                      maxValidity,
                                      style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                                    ),
                                  ],
                                ),
                                pw.SizedBox(height: 6),
                                pw.Text(
                                  '* Visa issuance rights are strictly reserved by the embassy/consulate.',
                                  style: const pw.TextStyle(fontSize: 6, color: noteBlue, lineSpacing: 1.15),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  pw.SizedBox(width: 10),

                  // Right Card: CONTACT & APPLICANT INFO
                  pw.Expanded(
                    child: pw.Container(
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: borderColor, width: 0.8),
                        borderRadius: pw.BorderRadius.circular(3),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                        children: [
                          pw.Container(
                            padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4.5),
                            color: lightGreyBg,
                            child: pw.Text(
                              'CONTACT & APPLICANT INFO',
                              style: pw.TextStyle(
                                fontSize: 7,
                                fontWeight: pw.FontWeight.bold,
                                color: const PdfColor.fromInt(0xff1E293B),
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Row(
                                  children: [
                                    pw.Text('Primary Contact: ', style: const pw.TextStyle(fontSize: 7, color: mutedTextColor)),
                                    pw.Expanded(
                                      child: pw.Text(
                                        primaryContact,
                                        style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                                        overflow: pw.TextOverflow.clip,
                                      ),
                                    ),
                                  ],
                                ),
                                pw.SizedBox(height: 3),
                                pw.Row(
                                  children: [
                                    pw.Text('Phone Number: ', style: const pw.TextStyle(fontSize: 7, color: mutedTextColor)),
                                    pw.Text(
                                      phone,
                                      style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                                    ),
                                  ],
                                ),
                                pw.SizedBox(height: 3),
                                pw.Row(
                                  children: [
                                    pw.Text('Email: ', style: const pw.TextStyle(fontSize: 7, color: mutedTextColor)),
                                    pw.Expanded(
                                      child: pw.Text(
                                        email,
                                        style: const pw.TextStyle(fontSize: 7, color: darkTextColor),
                                        overflow: pw.TextOverflow.clip,
                                      ),
                                    ),
                                  ],
                                ),
                                pw.SizedBox(height: 3),
                                pw.Row(
                                  children: [
                                    pw.Text('WhatsApp: ', style: const pw.TextStyle(fontSize: 7, color: mutedTextColor)),
                                    pw.Text(whatsapp, style: const pw.TextStyle(fontSize: 7, color: darkTextColor)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 12),

              // ── Table 1: Traveler(s) Passport & Personal Information ──
              pw.Text(
                'TRAVELER(S) PASSPORT & PERSONAL INFORMATION',
                style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: darkTextColor, letterSpacing: 0.3),
              ),
              pw.SizedBox(height: 5),

              pw.Table(
                border: pw.TableBorder.all(color: borderColor, width: 0.8),
                columnWidths: const {
                  0: pw.FixedColumnWidth(26),
                  1: pw.FlexColumnWidth(5.5),
                  2: pw.FixedColumnWidth(42),
                  3: pw.FlexColumnWidth(2.6),
                  4: pw.FlexColumnWidth(3.0),
                  5: pw.FlexColumnWidth(2.6),
                },
                children: [
                  // Table Header
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: tableHeaderBg),
                    children: [
                      _buildTableCell('#', isHeader: true, align: pw.Alignment.center),
                      _buildTableCell('Passenger Name', isHeader: true),
                      _buildTableCell('Type', isHeader: true, align: pw.Alignment.center),
                      _buildTableCell('Date of Birth', isHeader: true, align: pw.Alignment.center),
                      _buildTableCell('Passport Number', isHeader: true, align: pw.Alignment.center),
                      _buildTableCell('Passport Expiry', isHeader: true, align: pw.Alignment.center),
                    ],
                  ),
                  // Traveler Rows
                  if (travelers.isNotEmpty)
                    ...travelers.asMap().entries.map((entry) {
                      final i = entry.key;
                      final t = entry.value;
                      final name = [t.title, t.firstName, t.lastName].where((e) => _isValid(e)).join(' ');
                      return pw.TableRow(
                        children: [
                          _buildTableCell('${i + 1}', align: pw.Alignment.center),
                          _buildTableCell(name.isNotEmpty ? name : 'Traveler ${i + 1}', isBold: true),
                          _buildTableCell(t.type?.toString() ?? 'ADT', align: pw.Alignment.center),
                          _buildTableCell(t.dateOfBirth != null ? _formatDate(t.dateOfBirth, 'dd MMM, yyyy') : '--', align: pw.Alignment.center),
                          _buildTableCell(t.passportNumber?.toString() ?? '--', align: pw.Alignment.center, isBold: true),
                          _buildTableCell(
                            t.passportExpiryDate != null ? _formatDate(t.passportExpiryDate, 'dd MMM, yyyy') : '--',
                            align: pw.Alignment.center,
                          ),
                        ],
                      );
                    })
                  else
                    pw.TableRow(
                      children: [
                        _buildTableCell('1', align: pw.Alignment.center),
                        _buildTableCell(primaryContact, isBold: true),
                        _buildTableCell('ADT', align: pw.Alignment.center),
                        _buildTableCell('--', align: pw.Alignment.center),
                        _buildTableCell('--', align: pw.Alignment.center),
                        _buildTableCell('--', align: pw.Alignment.center),
                      ],
                    ),
                ],
              ),
              pw.SizedBox(height: 12),

              // ── Table 2: Payment & Fare Breakdown ──
              pw.Text(
                'PAYMENT & FARE BREAKDOWN',
                style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: darkTextColor, letterSpacing: 0.3),
              ),
              pw.SizedBox(height: 5),

              pw.Table(
                border: pw.TableBorder.all(color: borderColor, width: 0.8),
                columnWidths: const {0: pw.FlexColumnWidth(5.8), 1: pw.FlexColumnWidth(2.6), 2: pw.FlexColumnWidth(1.6), 3: pw.FlexColumnWidth(2.6)},
                children: [
                  // Table Header
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: tableHeaderBg),
                    children: [
                      _buildTableCell('Description', isHeader: true),
                      _buildTableCell('Rate per Person', isHeader: true, align: pw.Alignment.centerRight),
                      _buildTableCell('Traveler(s)', isHeader: true, align: pw.Alignment.center),
                      _buildTableCell('Total Amount', isHeader: true, align: pw.Alignment.centerRight),
                    ],
                  ),
                  // Embassy Visa Fee
                  pw.TableRow(
                    children: [
                      _buildTableCell('Embassy Visa Fee'),
                      _buildTableCell('BDT ${_formatCurrency(ratePerPersonVisa)}', align: pw.Alignment.centerRight),
                      _buildTableCell('$travelerCount', align: pw.Alignment.center),
                      _buildTableCell('BDT ${_formatCurrency(visaFee)}', align: pw.Alignment.centerRight),
                    ],
                  ),
                  // Visa Processing & Service Fee
                  pw.TableRow(
                    children: [
                      _buildTableCell('Visa Processing & Service Fee'),
                      _buildTableCell('BDT ${_formatCurrency(ratePerPersonProcessing)}', align: pw.Alignment.centerRight),
                      _buildTableCell('$travelerCount', align: pw.Alignment.center),
                      _buildTableCell('BDT ${_formatCurrency(processingFee)}', align: pw.Alignment.centerRight),
                    ],
                  ),
                ],
              ),

              // Total Row (Aligned directly underneath matching column 4 border)
              pw.Container(
                decoration: const pw.BoxDecoration(
                  color: lightGreyBg,
                  border: pw.Border(
                    left: pw.BorderSide(color: borderColor, width: 0.8),
                    right: pw.BorderSide(color: borderColor, width: 0.8),
                    bottom: pw.BorderSide(color: borderColor, width: 0.8),
                  ),
                ),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                      flex: 58 + 26 + 16, // Sum of flex of cols 0, 1, 2 (100)
                      child: pw.Container(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                        alignment: pw.Alignment.centerRight,
                        child: pw.Text(
                          'Total Payable (BDT):',
                          style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                        ),
                      ),
                    ),
                    pw.Container(width: 0.8, height: 18, color: borderColor),
                    pw.Expanded(
                      flex: 26, // Flex of col 3 (26)
                      child: pw.Container(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                        alignment: pw.Alignment.centerRight,
                        child: pw.Text(
                          'BDT ${_formatCurrency(payable)}',
                          style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: primaryBlue),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 14),

              // ── Terms & Important Instructions ──
              pw.Text(
                'Terms & Important Instructions:',
                style: pw.TextStyle(fontSize: 6.5, fontWeight: pw.FontWeight.bold, color: slateTextColor),
              ),
              pw.SizedBox(height: 3),
              _buildInstructionBullet('Processing fees and Embassy visa fees are non-refundable once the application is submitted.'),
              pw.SizedBox(height: 2),
              _buildInstructionBullet('Visa grant/rejection is at the sole discretion of the respective Embassy/Consulate/High Commission.'),
              pw.SizedBox(height: 2),
              _buildInstructionBullet('Please verify all passport details, validity, and document requirements prior to appointment/submission.'),
              pw.SizedBox(height: 14),

              // ── Bottom Footer ──
              pw.Center(
                child: pw.Text(
                  'Thank you for choosing Fly MM Trip. For 24/7 support, contact: support@aabrootravels.com | 09617881182',
                  style: const pw.TextStyle(fontSize: 6, color: mutedTextColor),
                  textAlign: pw.TextAlign.center,
                ),
              ),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  static pw.Widget _buildTableCell(
    String text, {
    bool isHeader = false,
    bool isBold = false,
    pw.Alignment align = pw.Alignment.centerLeft,
    PdfColor? textColor,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4.5),
      alignment: align,
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 6.8 : 7,
          fontWeight: (isHeader || isBold) ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: textColor ?? (isHeader ? const PdfColor.fromInt(0xff0F172A) : const PdfColor.fromInt(0xff1E293B)),
        ),
      ),
    );
  }

  static pw.Widget _buildInstructionBullet(String text) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          width: 2.2,
          height: 2.2,
          margin: const pw.EdgeInsets.only(top: 2.5, right: 4),
          decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xff475569), shape: pw.BoxShape.circle),
        ),
        pw.Expanded(
          child: pw.Text(text, style: const pw.TextStyle(fontSize: 5.5, color: PdfColor.fromInt(0xff64748B))),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final String bookingRef = VisaApplicationPdfPreviewPage._isValid(data.bookingRef)
        ? data.bookingRef.toString().trim()
        : (data.id?.toString() ?? 'application');
    final fileName = 'Visa_Application_$bookingRef.pdf';

    return Scaffold(
      appBar: const CustomAppBar(title: 'Visa Application PDF', backgroundColor: Colors.white),
      body: ExcludeSemantics(
        child: PdfPreview(
          maxPageWidth: 700,
          canChangeOrientation: false,
          canChangePageFormat: false,
          canDebug: false,
          pdfFileName: fileName,
          loadingWidget: const Center(child: CircularProgressIndicator(color: AppColors.seed)),
          build: (format) => VisaApplicationPdfPreviewPage.generateVisaApplicationPdf(format, data),
        ),
      ),
    );
  }
}
