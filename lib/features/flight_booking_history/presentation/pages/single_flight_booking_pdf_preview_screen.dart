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
import '../../domain/entities/get_single_flight_booking_entities.dart';
import '../bloc/single_flight_booking_bloc.dart';

class SingleFlightBookingPdfPreviewScreen extends StatefulWidget {
  final GetSingleFlightBookingDataEntities? data;
  final dynamic id;

  const SingleFlightBookingPdfPreviewScreen({super.key, this.data, this.id});

  @override
  State<SingleFlightBookingPdfPreviewScreen> createState() => _SingleFlightBookingPdfPreviewScreenState();

  static Future<Uint8List> generateFlightBookingPdf(PdfPageFormat format, GetSingleFlightBookingDataEntities data) async {
    final doc = pw.Document();

    pw.ImageProvider? logoImage;
    try {
      logoImage = await imageFromAssetBundle(AppImages.logo);
    } catch (_) {}

    // Exact color palette sampled from reference screenshot
    const headerBgColor = PdfColor.fromInt(0xffDCE6F1); // soft steel blue header background (RGB 220, 230, 241)
    const borderColor = PdfColor.fromInt(0xff8FAADC); // slate/steel blue border lines (RGB 143, 170, 220)
    const statusRedColor = PdfColor.fromInt(0xffCC2229); // banner status red badge (RGB 204, 34, 41)
    const darkTextColor = PdfColor.fromInt(0xff000000); // black text
    const bodyTextColor = PdfColor.fromInt(0xff222222); // dark text
    const greyTextColor = PdfColor.fromInt(0xff555555); // notice text
    const primaryOrangeColor = PdfColor.fromInt(0xffE65405); // orange badge for Primary (RGB 230, 84, 5)
    const nullPurpleColor = PdfColor.fromInt(0xff7F5FA9); // purple color for null reservation PNR (RGB 127, 95, 169)

    String statusStr = (data.bookingStatus ?? data.status ?? 'BOOKING IN PROCESS').toString().trim().toUpperCase();
    if (statusStr == 'PENDING' || statusStr == 'PROCESSING' || statusStr == 'IN_PROCESS' || statusStr == 'IN PROCESS') {
      statusStr = 'BOOKING IN PROCESS';
    }

    final DateTime bookingDate = data.createdAt ?? DateTime.now();
    final String formattedBookingDate = DateFormat('EEE, dd MMM,yy').format(bookingDate);

    final bool hasPnr = _isValid(data.pnrCode);
    final String pnrValue = hasPnr ? data.pnrCode.toString() : 'null';
    final PdfColor pnrValueColor = hasPnr ? darkTextColor : nullPurpleColor;

    final currencyFormat = NumberFormat('#,##0.00');

    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0.0;
    }

    final double baseFare = parseDouble(data.baseFare);
    final double taxes = parseDouble(data.totalTax);
    final double ait = parseDouble(data.ait);
    final double discount = parseDouble(data.discount);
    final double payable = parseDouble(
      data.payableAmount != null && parseDouble(data.payableAmount) > 0 ? data.payableAmount : (baseFare + taxes + ait - discount),
    );

    // Travelers
    final travelers = data.traveler ?? [];
    final int travelerCount = travelers.isNotEmpty ? travelers.length : (int.tryParse(data.totalPassenger?.toString() ?? '1') ?? 1);
    final String travelerCountStr = travelerCount.toString().padLeft(2, '0');

    // Segments
    final segments = data.segment ?? [];

    doc.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          buildBackground: (pw.Context context) {
            if (logoImage != null) {
              return pw.FullPage(
                ignoreMargins: true,
                child: pw.Center(
                  child: pw.Opacity(
                    opacity: 0.05,
                    child: pw.Image(logoImage, width: 380, fit: pw.BoxFit.contain),
                  ),
                ),
              );
            }
            return pw.SizedBox();
          },
        ),
        build: (pw.Context context) {
          return [
            // 1. Top Centered Title
            pw.Center(
              child: pw.Text(
                statusStr,
                style: pw.TextStyle(
                  fontSize: 14.5,
                  fontWeight: pw.FontWeight.bold,
                  letterSpacing: 0.8,
                  color: darkTextColor,
                ),
              ),
            ),
            pw.SizedBox(height: 10),

            // 2. Company Info Header (Left) & Logo + Booking Reference (Right)
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Fly MM Trip',
                      style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: darkTextColor),
                    ),
                    pw.SizedBox(height: 2),
                    pw.RichText(
                      text: pw.TextSpan(
                        children: [
                          pw.TextSpan(
                            text: 'Head Office:\n',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 7.2, color: darkTextColor),
                          ),
                          pw.TextSpan(
                            text: 'House-3, Block-B, Road-1, Level-4, Shop-13,\nModina Shopping Complex, Bosila Road, Mohammadpur, Dhaka-1207, Bangladesh.',
                            style: const pw.TextStyle(fontSize: 7.2, color: darkTextColor),
                          ),
                        ],
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.RichText(
                      text: pw.TextSpan(
                        children: [
                          pw.TextSpan(
                            text: 'Mohammadpur Branch:\n',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 7.2, color: darkTextColor),
                          ),
                          pw.TextSpan(
                            text: 'Washmiyum Tower, 1/1, Block-E, Shatmasjid Road,\n7th Floor, Mohammadpur, Dhaka-1207, Bangladesh.',
                            style: const pw.TextStyle(fontSize: 7.2, color: darkTextColor),
                          ),
                        ],
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.RichText(
                      text: pw.TextSpan(
                        children: [
                          pw.TextSpan(
                            text: 'Banani Branch:\n',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 7.2, color: darkTextColor),
                          ),
                          pw.TextSpan(
                            text: 'Colibri Apartment, House No-60, Road No-08, Block-C,\nBanani, Dhaka-1213.',
                            style: const pw.TextStyle(fontSize: 7.2, color: darkTextColor),
                          ),
                        ],
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      '09617881182, 02223311882, 01901929600',
                      style: const pw.TextStyle(fontSize: 7.2, color: darkTextColor),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    if (logoImage != null)
                      pw.Container(
                        width: 140,
                        height: 40,
                        child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                      )
                    else
                      pw.Text(
                        'Fly MM Trip',
                        style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: statusRedColor),
                      ),
                    pw.SizedBox(height: 8),
                    pw.RichText(
                      text: pw.TextSpan(
                        children: [
                          pw.TextSpan(
                            text: 'Booking Ref: ',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8.5, color: darkTextColor),
                          ),
                          pw.TextSpan(
                            text: '${data.bookingRef ?? data.pnrCode ?? 'N/A'}',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8.5, color: darkTextColor),
                          ),
                        ],
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'Booking Dates: $formattedBookingDate',
                      style: const pw.TextStyle(fontSize: 7.5, color: darkTextColor),
                    ),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 9),

            // 3. Reservation PNR & Status Bar
            pw.Table(
              border: pw.TableBorder.all(color: borderColor, width: 0.8),
              defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
              columnWidths: const {
                0: pw.FlexColumnWidth(1),
                1: pw.FixedColumnWidth(152),
              },
              children: [
                pw.TableRow(
                  children: [
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      child: pw.Row(
                        children: [
                          pw.Text(
                            'Reservation PNR : ',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8.5, color: darkTextColor),
                          ),
                          pw.Text(
                            pnrValue,
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8.5, color: pnrValueColor),
                          ),
                        ],
                      ),
                    ),
                    pw.Container(
                      color: statusRedColor,
                      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                      alignment: pw.Alignment.center,
                      child: pw.Text(
                        statusStr,
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 8.5,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 9),

            // 4. Passenger Details Section
            pw.Container(
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: borderColor, width: 0.8),
              ),
              child: pw.Column(
                children: [
                  // Section Header Banner
                  _buildHeaderBanner('Passenger Details ($travelerCountStr)', headerBgColor, borderColor),

                  // Passenger Table (Exact pixel ratio columns)
                  pw.Table(
                    border: pw.TableBorder(
                      horizontalInside: const pw.BorderSide(color: borderColor, width: 0.8),
                      verticalInside: const pw.BorderSide(color: borderColor, width: 0.8),
                    ),
                    defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
                    columnWidths: const {
                      0: pw.FixedColumnWidth(71.5),
                      1: pw.FlexColumnWidth(171.2),
                      2: pw.FlexColumnWidth(98.8),
                      3: pw.FlexColumnWidth(105.4),
                      4: pw.FlexColumnWidth(104.4),
                    },
                    children: [
                      // Header Row
                      pw.TableRow(
                        children: [
                          _buildCellText('Passenger', isHeader: true),
                          _buildCellText('Name', isHeader: true),
                          _buildCellText('Type', isHeader: true),
                          _buildCellText('Airline PNR', isHeader: true),
                          _buildCellText('Ticket No', isHeader: true),
                        ],
                      ),

                      // Passenger Data Rows
                      if (travelers.isNotEmpty)
                        ...travelers.asMap().entries.map((entry) {
                          final int idx = entry.key;
                          final t = entry.value;
                          final String numStr = (idx + 1).toString().padLeft(2, '0');
                          final bool isPrimary = idx == 0 || t.isLeadPassenger == true;

                          final nameParts = [
                            if (_isValid(t.title)) t.title.toString().trim(),
                            if (_isValid(t.firstName)) t.firstName.toString().trim(),
                            if (_isValid(t.lastName)) t.lastName.toString().trim(),
                          ];
                          final String fullName = nameParts.join(' ').toUpperCase();

                          final String typeStr = _formatPassengerTypeAndGender(t.type, t.gender);
                          final String airlinePnrStr = _isValid(data.airlinePnr) ? data.airlinePnr.toString() : 'undefined';
                          final String ticketNoStr = _isValid(t.ticketNumber) ? t.ticketNumber.toString() : 'N/A';

                          return pw.TableRow(
                            children: [
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                                child: pw.Column(
                                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                                  mainAxisAlignment: pw.MainAxisAlignment.center,
                                  children: [
                                    pw.Text(numStr, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8.5, color: darkTextColor)),
                                    if (isPrimary)
                                      pw.Text('Primary', style: pw.TextStyle(color: primaryOrangeColor, fontWeight: pw.FontWeight.bold, fontSize: 7)),
                                  ],
                                ),
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                                child: pw.Text(
                                  fullName.isNotEmpty ? fullName : '–',
                                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8.5, color: darkTextColor),
                                ),
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                                child: pw.Text(typeStr, style: const pw.TextStyle(fontSize: 8, color: bodyTextColor)),
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                                child: pw.Text(airlinePnrStr, style: const pw.TextStyle(fontSize: 8, color: bodyTextColor)),
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                                child: pw.Text(ticketNoStr, style: const pw.TextStyle(fontSize: 8, color: bodyTextColor)),
                              ),
                            ],
                          );
                        })
                      else
                        pw.TableRow(
                          children: [
                            pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                              child: pw.Column(
                                crossAxisAlignment: pw.CrossAxisAlignment.start,
                                mainAxisAlignment: pw.MainAxisAlignment.center,
                                children: [
                                  pw.Text('01', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8.5, color: darkTextColor)),
                                  pw.Text('Primary', style: pw.TextStyle(color: primaryOrangeColor, fontWeight: pw.FontWeight.bold, fontSize: 7)),
                                ],
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                              child: pw.Text('–', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8.5, color: darkTextColor)),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                              child: pw.Text('Adt', style: const pw.TextStyle(fontSize: 8, color: bodyTextColor)),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                              child: pw.Text(_isValid(data.airlinePnr) ? data.airlinePnr.toString() : 'undefined', style: const pw.TextStyle(fontSize: 8, color: bodyTextColor)),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                              child: pw.Text('N/A', style: const pw.TextStyle(fontSize: 8, color: bodyTextColor)),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 9),

            // 5. Flight Details Section
            pw.Container(
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: borderColor, width: 0.8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Section Header Banner
                  _buildHeaderBanner('Flight Details', headerBgColor, borderColor),

                  if (segments.isNotEmpty)
                    ...segments.asMap().entries.map((segEntry) {
                      final int segIdx = segEntry.key;
                      final seg = segEntry.value;
                      final bool isLastSegment = segIdx == segments.length - 1;

                      final String routeStr = _clean(data.route).isNotEmpty
                          ? _clean(data.route)
                          : '${_extractCode(seg.origin)}-${_extractCode(seg.destination)}';

                      final String airlineName = _clean(seg.airline).isNotEmpty
                          ? _clean(seg.airline)
                          : (_clean(seg.airlineCode).isNotEmpty ? _clean(seg.airlineCode) : 'Airline');
                      final String flightNumber = _clean(seg.flightNumber).isNotEmpty ? _clean(seg.flightNumber) : 'N/A';
                      final String aircraftModel = _clean(seg.aircraft).isNotEmpty ? _clean(seg.aircraft) : '';

                      final String flightSummaryStr = aircraftModel.isNotEmpty
                          ? '$airlineName | Flight No - $flightNumber | Aircraft Model - $aircraftModel'
                          : '$airlineName | Flight No - $flightNumber';

                      final String depDate = seg.departureDate != null
                          ? DateFormat('d MMM, yyyy').format(seg.departureDate!)
                          : '';
                      final String depTime = _formatTime24(seg.departureTime);
                      final String depAirportStr = _buildAirportString(
                        isDep: true,
                        airport: seg.origin,
                        terminal: seg.departureTerminal,
                      );

                      final String arrDate = seg.arrivalDate != null
                          ? DateFormat('d MMM, yyyy').format(seg.arrivalDate!)
                          : '';
                      final String arrTime = _formatTime24(seg.arrivalTime);
                      final String arrAirportStr = _buildAirportString(
                        isDep: false,
                        airport: seg.destination,
                        terminal: seg.arrivalTerminal,
                      );

                      final String durationStr = _formatDuration(seg.duration);
                      final String cabinStr = _clean(seg.segmentClass).isNotEmpty ? _clean(seg.segmentClass) : 'Economy';
                      final String baggageStr = _clean(seg.baggage).isNotEmpty ? _clean(seg.baggage) : '–';

                      return pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          // Route sub-header e.g. DAC-KUL
                          pw.Container(
                            width: double.infinity,
                            padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4.5),
                            decoration: const pw.BoxDecoration(
                              border: pw.Border(bottom: pw.BorderSide(color: borderColor, width: 0.8)),
                            ),
                            child: pw.Text(
                              routeStr,
                              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8.5, color: darkTextColor),
                            ),
                          ),

                          // Flight Summary sub-header e.g. US-Bangla Airlines | Flight No - 315 | Aircraft Model - AIRBUS...
                          pw.Container(
                            width: double.infinity,
                            padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4.5),
                            decoration: const pw.BoxDecoration(
                              border: pw.Border(bottom: pw.BorderSide(color: borderColor, width: 0.8)),
                            ),
                            child: pw.Text(
                              flightSummaryStr,
                              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8.5, color: darkTextColor),
                            ),
                          ),

                          // Combined Header & Data Table with aligned borders and centered right columns
                          pw.Table(
                            border: pw.TableBorder(
                              horizontalInside: const pw.BorderSide(color: borderColor, width: 0.8),
                              verticalInside: const pw.BorderSide(color: borderColor, width: 0.8),
                              bottom: isLastSegment ? pw.BorderSide.none : const pw.BorderSide(color: borderColor, width: 0.8),
                            ),
                            defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
                            columnWidths: const {
                              0: pw.FixedColumnWidth(364.0),
                              1: pw.FixedColumnWidth(60.2),
                              2: pw.FixedColumnWidth(61.1),
                              3: pw.FixedColumnWidth(65.8),
                            },
                            children: [
                              // 1. Column Headers Row
                              pw.TableRow(
                                children: [
                                  // Left Part Headers: Date | Time | Flight Info
                                  pw.Table(
                                    border: const pw.TableBorder(
                                      verticalInside: pw.BorderSide(color: borderColor, width: 0.8),
                                    ),
                                    columnWidths: const {
                                      0: pw.FixedColumnWidth(71.5),
                                      1: pw.FixedColumnWidth(49.9),
                                      2: pw.FlexColumnWidth(242.6),
                                    },
                                    children: [
                                      pw.TableRow(
                                        children: [
                                          _buildCellText('Date', isHeader: true),
                                          _buildCellText('Time', isHeader: true),
                                          _buildCellText('Flight Info', isHeader: true),
                                        ],
                                      ),
                                    ],
                                  ),
                                  _buildCellText('Flight Time', isHeader: true, textAlign: pw.TextAlign.center),
                                  _buildCellText('Cabin', isHeader: true, textAlign: pw.TextAlign.center),
                                  _buildCellText('Baggage', isHeader: true, textAlign: pw.TextAlign.center),
                                ],
                              ),

                              // 2. Data Row (Departure + Arrival on Left, Centered Right Cells)
                              pw.TableRow(
                                children: [
                                  // Left Part: Table with 2 rows (Departure & Arrival)
                                  pw.Table(
                                    border: const pw.TableBorder(
                                      horizontalInside: pw.BorderSide(color: borderColor, width: 0.8),
                                      verticalInside: pw.BorderSide(color: borderColor, width: 0.8),
                                    ),
                                    defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
                                    columnWidths: const {
                                      0: pw.FixedColumnWidth(71.5),
                                      1: pw.FixedColumnWidth(49.9),
                                      2: pw.FlexColumnWidth(242.6),
                                    },
                                    children: [
                                      // Row 1: Departure
                                      pw.TableRow(
                                        children: [
                                          pw.Padding(
                                            padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 7),
                                            child: pw.Text(depDate, style: const pw.TextStyle(fontSize: 7.5, color: darkTextColor)),
                                          ),
                                          pw.Padding(
                                            padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 7),
                                            child: pw.Text(depTime, style: const pw.TextStyle(fontSize: 7.5, color: darkTextColor)),
                                          ),
                                          pw.Padding(
                                            padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 7),
                                            child: pw.Text(depAirportStr, style: const pw.TextStyle(fontSize: 7.5, color: darkTextColor, height: 1.25)),
                                          ),
                                        ],
                                      ),
                                      // Row 2: Arrival
                                      pw.TableRow(
                                        children: [
                                          pw.Padding(
                                            padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 7),
                                            child: pw.Text(arrDate, style: const pw.TextStyle(fontSize: 7.5, color: darkTextColor)),
                                          ),
                                          pw.Padding(
                                            padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 7),
                                            child: pw.Text(arrTime, style: const pw.TextStyle(fontSize: 7.5, color: darkTextColor)),
                                          ),
                                          pw.Padding(
                                            padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 7),
                                            child: pw.Text(arrAirportStr, style: const pw.TextStyle(fontSize: 7.5, color: darkTextColor, height: 1.25)),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),

                                  // Right Columns (Vertically Centered across both rows)
                                  pw.Container(
                                    padding: const pw.EdgeInsets.all(4),
                                    alignment: pw.Alignment.center,
                                    child: pw.Text(durationStr, textAlign: pw.TextAlign.center, style: const pw.TextStyle(fontSize: 7.5, color: darkTextColor)),
                                  ),
                                  pw.Container(
                                    padding: const pw.EdgeInsets.all(4),
                                    alignment: pw.Alignment.center,
                                    child: pw.Text(cabinStr, textAlign: pw.TextAlign.center, style: const pw.TextStyle(fontSize: 7.5, color: darkTextColor)),
                                  ),
                                  pw.Container(
                                    padding: const pw.EdgeInsets.all(4),
                                    alignment: pw.Alignment.center,
                                    child: pw.Text(baggageStr, textAlign: pw.TextAlign.center, style: const pw.TextStyle(fontSize: 7.5, color: darkTextColor)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      );
                    })
                  else
                    pw.Container(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('No flight segment details available', style: const pw.TextStyle(fontSize: 8)),
                    ),
                ],
              ),
            ),
            pw.SizedBox(height: 9),

            // 6. Fare Details Section (6 Columns matching reference image)
            pw.Container(
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: borderColor, width: 0.8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Section Header Banner
                  _buildHeaderBanner('Fare Details', headerBgColor, borderColor),

                  // Fare Table (Exact pixel ratio columns)
                  pw.Table(
                    border: const pw.TableBorder(
                      horizontalInside: pw.BorderSide(color: borderColor, width: 0.8),
                      verticalInside: pw.BorderSide(color: borderColor, width: 0.8),
                    ),
                    defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
                    columnWidths: const {
                      0: pw.FixedColumnWidth(71.5),
                      1: pw.FlexColumnWidth(99.7),
                      2: pw.FlexColumnWidth(110.1),
                      3: pw.FlexColumnWidth(104.4),
                      4: pw.FlexColumnWidth(66.8),
                      5: pw.FlexColumnWidth(98.8),
                    },
                    children: [
                      // Header Row: Type | (empty) | Base Fare | Tax | Person | Total
                      pw.TableRow(
                        children: [
                          _buildCellText('Type', isHeader: true),
                          pw.Container(),
                          _buildCellText('Base Fare', isHeader: true, textAlign: pw.TextAlign.right),
                          _buildCellText('Tax', isHeader: true, textAlign: pw.TextAlign.right),
                          _buildCellText('Person', isHeader: true, textAlign: pw.TextAlign.center),
                          _buildCellText('Total', isHeader: true, textAlign: pw.TextAlign.right),
                        ],
                      ),

                      // Adult Fare Row
                      ..._buildFareRows(
                        data: data,
                        baseFare: baseFare,
                        taxes: taxes,
                        travelers: travelers,
                        currencyFormat: currencyFormat,
                        darkTextColor: darkTextColor,
                      ),

                      // Grand Total Row
                      pw.TableRow(
                        children: [
                          pw.Container(),
                          pw.Container(),
                          pw.Container(),
                          pw.Container(),
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 5),
                            child: pw.Text(
                              'Grand Total',
                              textAlign: pw.TextAlign.right,
                              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8.5, color: darkTextColor),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                            child: pw.Text(
                              'BDT ${currencyFormat.format(payable)}',
                              textAlign: pw.TextAlign.right,
                              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8.5, color: darkTextColor),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 9),

            // 7. Important Notice For Passengers Section
            pw.Container(
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: borderColor, width: 0.8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Section Header Banner
                  _buildHeaderBanner('Important Notice For Passengers', headerBgColor, borderColor),

                  // Notice Paragraphs
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(7),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        _buildNoticeItem(
                          title: 'E-Ticket Notice:',
                          content: 'Carriage and other services provided by the carrier are subject to conditions of carriage which are here by incorporated by reference. These conditions may be obtained from the issuing carrier.',
                          darkTextColor: darkTextColor,
                          greyTextColor: greyTextColor,
                        ),
                        pw.SizedBox(height: 5),
                        _buildNoticeItem(
                          title: 'Passport/Visa/Health:',
                          content: 'Please ensure that you have all the required travel documents for your entire journey - i.e. valid passport & necessary Visas - and that you have had the recommended vaccinations / immunizations for your destination(s).',
                          darkTextColor: darkTextColor,
                          greyTextColor: greyTextColor,
                        ),
                        pw.SizedBox(height: 5),
                        _buildNoticeItem(
                          title: 'Carry-on Baggage Allowance:',
                          content: 'LIMIT: 1 Carry-on bag per passenger / SIZE LIMIT: 22in x 15in x 8in (L+W+H=45 inches) / WEIGHT LIMIT: Max weight 7 kg / 15 lb.',
                          darkTextColor: darkTextColor,
                          greyTextColor: greyTextColor,
                        ),
                        pw.SizedBox(height: 5),
                        _buildNoticeItem(
                          title: 'Reporting Time:',
                          content: 'Flights open for check-in 1 hour before scheduled departure time on domestic flights and 3 hours before scheduled departure time on international flights. Passengers must check-in 1 hour before flight departure. Check-in counters close 30 minutes before flight departure for domestic, and 90 minutes before the scheduled departure for international flights.',
                          darkTextColor: darkTextColor,
                          greyTextColor: greyTextColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ];
        },
      ),
    );

    return doc.save();
  }

  // ── Helper Widgets & Formatter Methods ──

  static pw.Widget _buildHeaderBanner(String title, PdfColor bgColor, PdfColor borderCol) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4.5),
      decoration: pw.BoxDecoration(
        color: bgColor,
        border: pw.Border(bottom: pw.BorderSide(color: borderCol, width: 0.8)),
      ),
      child: pw.Text(
        title,
        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8.5, color: const PdfColor.fromInt(0xff000000)),
      ),
    );
  }

  static pw.Widget _buildCellText(String text, {bool isHeader = false, pw.TextAlign textAlign = pw.TextAlign.left}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      child: pw.Text(
        text,
        textAlign: textAlign,
        style: pw.TextStyle(
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          fontSize: 8,
          color: const PdfColor.fromInt(0xff000000),
        ),
      ),
    );
  }

  static List<pw.TableRow> _buildFareRows({
    required GetSingleFlightBookingDataEntities data,
    required double baseFare,
    required double taxes,
    required List<TravelerEntities> travelers,
    required NumberFormat currencyFormat,
    required PdfColor darkTextColor,
  }) {
    int adultCount = 0;
    int childCount = 0;
    int infantCount = 0;

    for (var t in travelers) {
      final type = t.type?.toString().toUpperCase() ?? '';
      if (type == 'ADT') {
        adultCount++;
      } else if (type == 'INF') {
        infantCount++;
      } else {
        childCount++;
      }
    }

    if (adultCount == 0 && childCount == 0 && infantCount == 0) {
      adultCount = int.tryParse(data.totalPassenger?.toString() ?? '1') ?? 1;
    }

    final double totalSum = baseFare + taxes;

    return [
      pw.TableRow(
        children: [
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            child: pw.Text('Adult', style: pw.TextStyle(fontSize: 8, color: darkTextColor)),
          ),
          pw.Container(),
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            child: pw.Text(currencyFormat.format(baseFare), textAlign: pw.TextAlign.right, style: pw.TextStyle(fontSize: 8, color: darkTextColor)),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            child: pw.Text(currencyFormat.format(taxes), textAlign: pw.TextAlign.right, style: pw.TextStyle(fontSize: 8, color: darkTextColor)),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            child: pw.Text('$adultCount', textAlign: pw.TextAlign.center, style: pw.TextStyle(fontSize: 8, color: darkTextColor)),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            child: pw.Text(currencyFormat.format(totalSum), textAlign: pw.TextAlign.right, style: pw.TextStyle(fontSize: 8, color: darkTextColor)),
          ),
        ],
      ),
    ];
  }

  static pw.Widget _buildNoticeItem({
    required String title,
    required String content,
    required PdfColor darkTextColor,
    required PdfColor greyTextColor,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 7.5, color: darkTextColor),
        ),
        pw.SizedBox(height: 1.5),
        pw.Text(
          content,
          style: pw.TextStyle(fontSize: 6.8, height: 1.25, color: greyTextColor),
        ),
      ],
    );
  }

  static String _formatPassengerTypeAndGender(dynamic type, dynamic gender) {
    String typeLabel = 'Adt';
    final tStr = type?.toString().trim().toUpperCase() ?? '';
    if (tStr == 'ADT') {
      typeLabel = 'Adt';
    } else if (tStr == 'INF') {
      typeLabel = 'Inf';
    } else if (tStr.isNotEmpty) {
      typeLabel = 'Chd';
    }

    String genderLabel = '';
    final gStr = gender?.toString().trim().toLowerCase() ?? '';
    if (gStr == 'male' || gStr == 'm') {
      genderLabel = 'Male';
    } else if (gStr == 'female' || gStr == 'f') {
      genderLabel = 'Female';
    }

    if (genderLabel.isNotEmpty) {
      return '$typeLabel $genderLabel';
    }
    return typeLabel;
  }

  static String _buildAirportString({required bool isDep, dynamic airport, dynamic terminal}) {
    String prefix = isDep ? 'Departs: ' : 'Arrival: ';
    String airportStr = _clean(airport);
    if (airportStr.toLowerCase().startsWith('departs:') || airportStr.toLowerCase().startsWith('arrival:')) {
      prefix = '';
    }
    String terminalStr = '';
    if (_isValid(terminal)) {
      terminalStr = ' | Terminal: $terminal';
    }
    return '$prefix$airportStr$terminalStr';
  }

  static String _extractCode(dynamic val) {
    if (val == null) return '';
    final s = val.toString().trim();
    final match = RegExp(r'\(([A-Z]{3})\)').firstMatch(s);
    if (match != null) return match.group(1)!;
    if (s.length == 3) return s.toUpperCase();
    return s;
  }

  static bool _isValid(dynamic val) {
    if (val == null) return false;
    final str = val.toString().trim();
    if (str.isEmpty) return false;
    final lower = str.toLowerCase();
    return lower != 'null' && lower != 'undefined' && lower != 'n/a' && lower != '--' && lower != '-';
  }

  static String _clean(dynamic val) {
    if (!_isValid(val)) return '';
    return val.toString().trim();
  }

  static String _formatDuration(dynamic minutes) {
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

  static String _formatTime24(dynamic timeStr) {
    if (timeStr == null) return '';
    final s = timeStr.toString().trim();
    if (s.isEmpty || s.toLowerCase() == 'null' || s.toLowerCase() == 'undefined') return '';
    try {
      final String timePart = s.split('+').first.split('-').first.trim();
      final parts = timePart.split(':');
      if (parts.length >= 2) {
        final int h = int.parse(parts[0]);
        final int m = int.parse(parts[1]);
        return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
      }
      return timePart;
    } catch (_) {
      return s;
    }
  }
}

class _SingleFlightBookingPdfPreviewScreenState extends State<SingleFlightBookingPdfPreviewScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.data == null && widget.id != null) {
      context.read<SingleFlightBookingBloc>().add(FetchSingleFlightBookingEvent(widget.id.toString()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Flight Booking PDF Preview',
      ),
      body: widget.data != null
          ? _buildPdfPreview(widget.data!)
          : BlocBuilder<SingleFlightBookingBloc, SingleFlightBookingState>(
              builder: (context, state) {
                if (state is SingleFlightBookingLoadingState) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.seed));
                } else if (state is SingleFlightBookingFailureState) {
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
                              if (widget.id != null) {
                                context.read<SingleFlightBookingBloc>().add(FetchSingleFlightBookingEvent(widget.id.toString()));
                              }
                            },
                            icon: const Icon(Icons.refresh, color: Colors.white),
                            label: const Text('Retry', style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    ),
                  );
                } else if (state is SingleFlightBookingSuccessState) {
                  final data = state.singleFlightBookingEntities.data;
                  if (data == null) {
                    return const Center(child: Text('No flight booking details found.'));
                  }
                  return _buildPdfPreview(data);
                }
                return const SizedBox.shrink();
              },
            ),
    );
  }

  Widget _buildPdfPreview(GetSingleFlightBookingDataEntities data) {
    return ExcludeSemantics(
      child: PdfPreview(
        maxPageWidth: 700,
        canChangeOrientation: false,
        canChangePageFormat: false,
        canDebug: false,
        pdfFileName: 'Flight_Booking_${data.bookingRef ?? data.pnrCode ?? data.id ?? 'ticket'}.pdf',
        loadingWidget: const Center(child: CircularProgressIndicator(color: AppColors.seed)),
        build: (format) => SingleFlightBookingPdfPreviewScreen.generateFlightBookingPdf(format, data),
      ),
    );
  }
}
