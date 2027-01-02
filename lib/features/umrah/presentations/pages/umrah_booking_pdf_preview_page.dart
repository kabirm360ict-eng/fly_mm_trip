import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/entities/umrah_booking_details_response_entities.dart';

class UmrahBookingPdfPreviewPage extends StatelessWidget {
  final UmrahBookingDetailsResponseDataEntities data;

  const UmrahBookingPdfPreviewPage({super.key, required this.data});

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

  static const primaryEmerald = PdfColor.fromInt(0xff047857); // #047857
  static const sectionTitleColor = PdfColor.fromInt(0xff065F46); // #065F46
  static const borderColor = PdfColor.fromInt(0xff94A3B8); // #94A3B8
  static const darkTextColor = PdfColor.fromInt(0xff0F172A); // #0F172A
  static const slateTextColor = PdfColor.fromInt(0xff475569); // #475569
  static const mutedTextColor = PdfColor.fromInt(0xff64748B); // #64748B
  static const tableHeaderBg = PdfColor.fromInt(0xffF0FDF4); // #F0FDF4 Soft mint

  static Future<Uint8List> generateUmrahBookingPdf(PdfPageFormat format, UmrahBookingDetailsResponseDataEntities data) async {
    final doc = pw.Document();

    pw.ImageProvider? logoImage;
    try {
      logoImage = await imageFromAssetBundle(AppImages.appLogo);
    } catch (_) {
      // Fallback if logo asset cannot be loaded
    }

    // Booking Reference
    final rawBookingRef = data.bookingRef?.toString().trim();
    final bool hasValidBookingRef = _isValid(rawBookingRef);
    final bookingRefStr = hasValidBookingRef
        ? rawBookingRef!
        : (data.bookingId != null ? 'AUB-${data.bookingId}' : (data.id != null ? 'AUB-${data.id}' : 'AUB-1'));

    // Booking Date
    final bookingDateStr = data.createdAt != null ? _formatDate(data.createdAt, 'EEE, dd MMM, yyyy') : 'Wed, 16 Sep, 2026';

    // Status
    String status = 'APPROVED';
    if (_isValid(data.status)) {
      status = data.status.toString().trim().toUpperCase();
    }
    PdfColor statusBgColor = const PdfColor.fromInt(0xff166534); // #166534 Dark Green
    if (status.contains('PENDING')) {
      statusBgColor = const PdfColor.fromInt(0xffD97706); // Amber
    } else if (status.contains('REJECT') || status.contains('CANCEL')) {
      statusBgColor = const PdfColor.fromInt(0xffDC2626); // Red
    }

    // Travelers
    final int adults = int.tryParse(data.travelerAdult?.toString() ?? '1') ?? 1;
    final int children = int.tryParse(data.travelerChild?.toString() ?? '0') ?? 0;
    final int totalTravelers = (adults + children) > 0 ? (adults + children) : 1;

    // Pricing
    final double basePrice = double.tryParse(data.pricePerPerson?.toString() ?? data.b2CPricePerPerson?.toString() ?? '0') ?? 0.0;
    final double discount = double.tryParse(data.discount?.toString() ?? data.b2CDiscount?.toString() ?? '0') ?? 0.0;
    final String discountType = (data.discountType ?? data.b2CDiscountType ?? '').toString().toUpperCase();

    double unitFinalPrice = basePrice;
    double discountPerPerson = 0.0;
    if (discount > 0) {
      if (discountType == 'PERCENTAGE') {
        discountPerPerson = basePrice * discount / 100;
        unitFinalPrice = basePrice - discountPerPerson;
      } else {
        discountPerPerson = discount;
        unitFinalPrice = basePrice - discount;
      }
      if (unitFinalPrice < 0) unitFinalPrice = 0;
    }
    final double finalTotalPrice = unitFinalPrice * totalTravelers;

    // Package details
    final String packageName = _isValid(data.packageName) ? data.packageName.toString().trim() : 'November Umrah Package Details';
    final String duration = _isValid(data.duration) ? data.duration.toString().trim() : '14 Days';
    final String groupSize = _isValid(data.groupSize)
        ? (data.groupSize.toString().contains('Person') ? data.groupSize.toString().trim() : '${data.groupSize} Persons')
        : '30 Persons';
    final String journeyStartDateStr = data.journeyStartDate != null ? _formatDate(data.journeyStartDate, 'dd MMM, yyyy') : '--';
    final String journeyEndDateStr = data.journeyEndDate != null ? _formatDate(data.journeyEndDate, 'dd MMM, yyyy') : '--';
    final String meetingPoint = _isValid(data.meetingPoint) ? data.meetingPoint.toString().trim() : 'Dhaka Airport';
    final String validTillDateStr = data.validTillDate != null ? _formatDate(data.validTillDate, 'dd MMM, yyyy') : '--';

    // Customer & Contact details
    final String contactPerson = _isValid(data.firstName) ? data.firstName.toString().trim() : 'Wakil Ahmed';
    final String phoneNumber = _isValid(data.phone) ? data.phone.toString().trim() : '+8801521319605';
    final String emailAddress = _isValid(data.email) ? data.email.toString().trim() : 'ahmed.m360ict@gmail.com';
    final String address = _isValid(data.address) ? data.address.toString().trim() : 'Narsingdi Bangladesh';

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 32, vertical: 26),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // 1. Top Centered Title
              pw.Center(
                child: pw.Text(
                  'UMRAH BOOKING - $status',
                  style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: primaryEmerald, letterSpacing: 0.5),
                ),
              ),
              pw.SizedBox(height: 12),

              // 2. Company Info (Left) & Logo / Ref (Right)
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
                          style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text(
                          'Head Office:',
                          style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                        ),
                        pw.Text(
                          'House-3, Block-B, Road-1, Level-4, Shop-13, Modina Shopping Complex, Bosila Road, Mohammadpur, Dhaka-1207, Bangladesh.',
                          style: const pw.TextStyle(fontSize: 6.2, color: slateTextColor, lineSpacing: 1.2),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          'Mohammadpur Branch:',
                          style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                        ),
                        pw.Text(
                          'Washmiyum Tower, 1/1, Block-E, Shatmasjid Road, 7th Floor, Mohammadpur, Dhaka-1207, Bangladesh.',
                          style: const pw.TextStyle(fontSize: 6.2, color: slateTextColor, lineSpacing: 1.2),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          'Banani Branch:',
                          style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                        ),
                        pw.Text(
                          'Colibri Apartment, House No-60, Road No-08, Block-C, Banani, Dhaka-1213.',
                          style: const pw.TextStyle(fontSize: 6.2, color: slateTextColor, lineSpacing: 1.2),
                        ),
                        pw.SizedBox(height: 2),
                        pw.RichText(
                          text: pw.TextSpan(
                            children: [
                              pw.TextSpan(
                                text: 'Hotline: ',
                                style: pw.TextStyle(fontSize: 6.5, fontWeight: pw.FontWeight.bold, color: primaryEmerald),
                              ),
                              const pw.TextSpan(
                                text: '09617881182, 02223311882, 01901929600 | ',
                                style: pw.TextStyle(fontSize: 6.5, color: slateTextColor),
                              ),
                              pw.TextSpan(
                                text: 'Email: ',
                                style: pw.TextStyle(fontSize: 6.5, fontWeight: pw.FontWeight.bold, color: primaryEmerald),
                              ),
                              const pw.TextSpan(
                                text: 'support@aabrootravels.com',
                                style: pw.TextStyle(fontSize: 6.5, color: slateTextColor),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 14),

                  // Right: Logo, Booking Ref & Booking Date
                  pw.Expanded(
                    flex: 4,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        if (logoImage != null)
                          pw.Container(
                            width: 130,
                            height: 38,
                            alignment: pw.Alignment.centerRight,
                            child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                          )
                        else
                          pw.Text(
                            'Fly MM Trip',
                            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xffCC2229)),
                          ),
                        pw.SizedBox(height: 6),
                        pw.RichText(
                          text: pw.TextSpan(
                            children: [
                              pw.TextSpan(
                                text: 'Booking Ref: ',
                                style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                              ),
                              pw.TextSpan(
                                text: bookingRefStr,
                                style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: primaryEmerald),
                              ),
                            ],
                          ),
                        ),
                        pw.SizedBox(height: 2),
                        pw.RichText(
                          text: pw.TextSpan(
                            children: [
                              const pw.TextSpan(
                                text: 'Booking Date: ',
                                style: pw.TextStyle(fontSize: 7.5, color: slateTextColor),
                              ),
                              pw.TextSpan(
                                text: bookingDateStr,
                                style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 12),

              // 3. Booking Reference & Status Bar
              pw.Container(
                decoration: pw.BoxDecoration(border: pw.Border.all(color: borderColor, width: 0.6)),
                padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.RichText(
                      text: pw.TextSpan(
                        children: [
                          pw.TextSpan(
                            text: 'Booking Reference : ',
                            style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                          ),
                          pw.TextSpan(
                            text: bookingRefStr,
                            style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: primaryEmerald),
                          ),
                        ],
                      ),
                    ),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                      decoration: pw.BoxDecoration(color: statusBgColor, borderRadius: pw.BorderRadius.circular(2)),
                      child: pw.Text(
                        status,
                        style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColors.white, letterSpacing: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 14),

              // 4. Section 1: PACKAGE & JOURNEY DETAILS
              pw.Text(
                'PACKAGE & JOURNEY DETAILS',
                style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: sectionTitleColor, letterSpacing: 0.3),
              ),
              pw.SizedBox(height: 4),
              // Package Name (2 columns)
              pw.Table(
                border: pw.TableBorder(
                  top: pw.BorderSide(color: borderColor, width: 0.5),
                  left: pw.BorderSide(color: borderColor, width: 0.5),
                  right: pw.BorderSide(color: borderColor, width: 0.5),
                  bottom: pw.BorderSide(color: borderColor, width: 0.5),
                  verticalInside: pw.BorderSide(color: borderColor, width: 0.5),
                ),
                columnWidths: const {0: pw.FlexColumnWidth(2.2), 1: pw.FlexColumnWidth(8.8)},
                children: [
                  pw.TableRow(
                    children: [
                      _buildTableCell('Package Name', isLabel: true, slateTextColor: slateTextColor),
                      _buildTableCell(packageName, isBold: true, darkTextColor: darkTextColor),
                    ],
                  ),
                ],
              ),
              // Remaining 3 rows (4 columns)
              pw.Table(
                border: pw.TableBorder(
                  left: pw.BorderSide(color: borderColor, width: 0.5),
                  right: pw.BorderSide(color: borderColor, width: 0.5),
                  bottom: pw.BorderSide(color: borderColor, width: 0.5),
                  horizontalInside: pw.BorderSide(color: borderColor, width: 0.5),
                  verticalInside: pw.BorderSide(color: borderColor, width: 0.5),
                ),
                columnWidths: const {0: pw.FlexColumnWidth(2.2), 1: pw.FlexColumnWidth(3.3), 2: pw.FlexColumnWidth(2.2), 3: pw.FlexColumnWidth(3.3)},
                children: [
                  pw.TableRow(
                    children: [
                      _buildTableCell('Duration', isLabel: true, slateTextColor: slateTextColor),
                      _buildTableCell(duration, darkTextColor: darkTextColor),
                      _buildTableCell('Group Size', isLabel: true, slateTextColor: slateTextColor),
                      _buildTableCell(groupSize, darkTextColor: darkTextColor),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      _buildTableCell('Journey Start Date', isLabel: true, slateTextColor: slateTextColor),
                      _buildTableCell(journeyStartDateStr, darkTextColor: darkTextColor),
                      _buildTableCell('Journey End Date', isLabel: true, slateTextColor: slateTextColor),
                      _buildTableCell(journeyEndDateStr, darkTextColor: darkTextColor),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      _buildTableCell('Meeting Point', isLabel: true, slateTextColor: slateTextColor),
                      _buildTableCell(meetingPoint, darkTextColor: darkTextColor),
                      _buildTableCell('Valid Till', isLabel: true, slateTextColor: slateTextColor),
                      _buildTableCell(validTillDateStr, darkTextColor: darkTextColor),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 14),

              // 5. Section 2: CUSTOMER & TRAVELER INFORMATION
              pw.Text(
                'CUSTOMER & TRAVELER INFORMATION',
                style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: sectionTitleColor, letterSpacing: 0.3),
              ),
              pw.SizedBox(height: 4),
              pw.Table(
                border: pw.TableBorder.all(color: borderColor, width: 0.5),
                columnWidths: const {0: pw.FlexColumnWidth(2.2), 1: pw.FlexColumnWidth(3.3), 2: pw.FlexColumnWidth(2.2), 3: pw.FlexColumnWidth(3.3)},
                children: [
                  pw.TableRow(
                    children: [
                      _buildTableCell('Contact Person', isLabel: true, slateTextColor: slateTextColor),
                      _buildTableCell(contactPerson, isBold: true, darkTextColor: darkTextColor),
                      _buildTableCell('Phone Number', isLabel: true, slateTextColor: slateTextColor),
                      _buildTableCell(phoneNumber, darkTextColor: darkTextColor),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      _buildTableCell('Email Address', isLabel: true, slateTextColor: slateTextColor),
                      _buildTableCell(emailAddress, darkTextColor: darkTextColor),
                      _buildTableCell('Address', isLabel: true, slateTextColor: slateTextColor),
                      _buildTableCell(address, darkTextColor: darkTextColor),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      _buildTableCell('Adult Travelers', isLabel: true, slateTextColor: slateTextColor),
                      _buildTableCell('$adults Person(s)', isBold: true, darkTextColor: darkTextColor),
                      _buildTableCell('Child Travelers', isLabel: true, slateTextColor: slateTextColor),
                      _buildTableCell('$children Person(s)', darkTextColor: darkTextColor),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 14),

              // 6. Section 3: FARE & PAYMENT SUMMARY
              pw.Text(
                'FARE & PAYMENT SUMMARY',
                style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: sectionTitleColor, letterSpacing: 0.3),
              ),
              pw.SizedBox(height: 4),
              // Header & Data rows (4 columns)
              pw.Table(
                border: pw.TableBorder(
                  top: pw.BorderSide(color: borderColor, width: 0.5),
                  left: pw.BorderSide(color: borderColor, width: 0.5),
                  right: pw.BorderSide(color: borderColor, width: 0.5),
                  bottom: pw.BorderSide(color: borderColor, width: 0.5),
                  horizontalInside: pw.BorderSide(color: borderColor, width: 0.5),
                  verticalInside: pw.BorderSide(color: borderColor, width: 0.5),
                ),
                columnWidths: const {0: pw.FlexColumnWidth(4.5), 1: pw.FlexColumnWidth(2.5), 2: pw.FlexColumnWidth(1.5), 3: pw.FlexColumnWidth(2.5)},
                children: [
                  // Header Row
                  pw.TableRow(
                    decoration: pw.BoxDecoration(color: tableHeaderBg),
                    children: [
                      _buildTableCell('Description', isBold: true, darkTextColor: darkTextColor),
                      _buildTableCell('Rate (BDT)', isBold: true, textAlign: pw.TextAlign.center, darkTextColor: darkTextColor),
                      _buildTableCell('Qty', isBold: true, textAlign: pw.TextAlign.center, darkTextColor: darkTextColor),
                      _buildTableCell('Total (BDT)', isBold: true, textAlign: pw.TextAlign.right, darkTextColor: darkTextColor),
                    ],
                  ),
                  // Data Row
                  pw.TableRow(
                    children: [
                      _buildTableCell('Umrah Package Base Rate', darkTextColor: darkTextColor),
                      _buildTableCell(_formatCurrency(unitFinalPrice), textAlign: pw.TextAlign.center, darkTextColor: darkTextColor),
                      _buildTableCell('$totalTravelers', textAlign: pw.TextAlign.center, darkTextColor: darkTextColor),
                      _buildTableCell(_formatCurrency(finalTotalPrice), textAlign: pw.TextAlign.right, isBold: true, darkTextColor: darkTextColor),
                    ],
                  ),
                ],
              ),
              // Net Payable Row (2 columns: 8.5 vs 2.5)
              pw.Table(
                border: pw.TableBorder(
                  left: pw.BorderSide(color: borderColor, width: 0.5),
                  right: pw.BorderSide(color: borderColor, width: 0.5),
                  bottom: pw.BorderSide(color: borderColor, width: 0.5),
                  verticalInside: pw.BorderSide(color: borderColor, width: 0.5),
                ),
                columnWidths: const {0: pw.FlexColumnWidth(8.5), 1: pw.FlexColumnWidth(2.5)},
                children: [
                  pw.TableRow(
                    children: [
                      _buildTableCell('Net Payable Amount', isBold: true, darkTextColor: sectionTitleColor),
                      _buildTableCell(
                        'BDT ${_formatCurrency(finalTotalPrice)}',
                        textAlign: pw.TextAlign.right,
                        isBold: true,
                        darkTextColor: sectionTitleColor,
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 14),

              // 7. Section 4: IMPORTANT GUIDELINES & TERMS
              pw.Container(
                decoration: pw.BoxDecoration(border: pw.Border.all(color: borderColor, width: 0.6)),
                padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'IMPORTANT GUIDELINES & TERMS:',
                      style: pw.TextStyle(fontSize: 7.2, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                    ),
                    pw.SizedBox(height: 5),
                    _buildInstructionBullet('Please ensure all pilgrim passports have at least 6 months of validity from the date of departure.'),
                    pw.SizedBox(height: 2),
                    _buildInstructionBullet('Carry original copies of passports, visa documentation, and Umrah booking vouchers at the airport.'),
                    pw.SizedBox(height: 2),
                    _buildInstructionBullet(
                      'Hotel check-in and check-out times in Makkah & Madinah are standard according to local Saudi hotel regulations.',
                    ),
                    pw.SizedBox(height: 2),
                    _buildInstructionBullet(
                      'For any flight delay, emergency assistance, or ground support in Saudi Arabia, contact our dedicated helpline: +880 1901 929600.',
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 14),

              // 8. Footer
              pw.Divider(color: const PdfColor.fromInt(0xffE2E8F0), thickness: 0.5),
              pw.SizedBox(height: 4),
              pw.Center(
                child: pw.Text(
                  'Thank you for choosing Fly MM Trip for your sacred Umrah journey. May Allah accept your Umrah and prayers.',
                  style: pw.TextStyle(fontSize: 6.2, color: mutedTextColor, fontStyle: pw.FontStyle.italic),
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

  // ---------------------------------------------------------------------------
  // Helper Table Cells
  // ---------------------------------------------------------------------------
  static pw.Widget _buildTableCell(
    String text, {
    bool isLabel = false,
    bool isBold = false,
    pw.TextAlign textAlign = pw.TextAlign.left,
    PdfColor? darkTextColor,
    PdfColor? slateTextColor,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4.5),
      child: pw.Text(
        text,
        textAlign: textAlign,
        style: pw.TextStyle(
          fontSize: isLabel ? 7.0 : 7.2,
          fontWeight: (isBold || !isLabel) ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: isLabel ? (slateTextColor ?? const PdfColor.fromInt(0xff475569)) : (darkTextColor ?? const PdfColor.fromInt(0xff0F172A)),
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
          child: pw.Text(text, style: const pw.TextStyle(fontSize: 6.2, color: PdfColor.fromInt(0xff475569))),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final String bookingRef = _isValid(data.bookingRef)
        ? data.bookingRef.toString().trim()
        : (data.bookingId?.toString() ?? data.id?.toString() ?? 'booking');
    final fileName = 'Umrah_Booking_$bookingRef.pdf';

    return Scaffold(
      appBar: const CustomAppBar(title: 'Umrah E-Ticket PDF', backgroundColor: Colors.white),
      body: ExcludeSemantics(
        child: PdfPreview(
          maxPageWidth: 700,
          canChangeOrientation: false,
          canChangePageFormat: false,
          canDebug: false,
          pdfFileName: fileName,
          loadingWidget: const Center(child: CircularProgressIndicator(color: AppColors.seed)),
          build: (format) => UmrahBookingPdfPreviewPage.generateUmrahBookingPdf(format, data),
        ),
      ),
    );
  }
}
