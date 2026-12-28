import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/entities/money_receipt_response_entities.dart';

class MoneyReceiptPdfPreviewPage extends StatelessWidget {
  final MoneyReceiptResponseDataEntities receipt;

  const MoneyReceiptPdfPreviewPage({super.key, required this.receipt});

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

  static Future<Uint8List> generateMoneyReceiptPdf(
    PdfPageFormat format,
    MoneyReceiptResponseDataEntities receipt,
  ) async {
    final doc = pw.Document();

    pw.ImageProvider? logoImage;
    try {
      logoImage = await imageFromAssetBundle(AppImages.appLogo);
    } catch (_) {}

    // Formatted Data
    final String formattedAmount = _formatCurrency(receipt.amount);

    DateTime? paymentDateTime;
    if (receipt.paymentTime != null) {
      if (receipt.paymentTime is DateTime) {
        paymentDateTime = receipt.paymentTime as DateTime;
      } else {
        paymentDateTime = DateTime.tryParse(receipt.paymentTime.toString());
      }
    }
    final String formattedDate = paymentDateTime != null
        ? DateFormat('dd MMM yyyy, hh:mm a').format(paymentDateTime.toLocal())
        : DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());

    final String rawGateway = (receipt.paymentGateway?.toString().trim() ?? '').isNotEmpty
        ? receipt.paymentGateway.toString().trim()
        : (receipt.paymentType?.toString().trim() ?? '');

    final String rawPaymentType = (receipt.paymentType?.toString().trim() ?? '').isNotEmpty
        ? receipt.paymentType.toString().trim()
        : rawGateway;

    final String bannerBadgeText = _isValid(rawPaymentType)
        ? rawPaymentType
        : (_isValid(rawGateway) ? rawGateway : 'PAID');

    final String invoiceNumber = _isValid(receipt.invoiceNumber) ? receipt.invoiceNumber.toString().trim() : 'N/A';
    final String bookingRef = _isValid(receipt.bookingRef) ? receipt.bookingRef.toString().trim() : 'N/A';
    final String pnrCode = _isValid(receipt.pnrCode) ? receipt.pnrCode.toString().trim() : 'null';
    final String paymentType = _isValid(rawPaymentType) ? rawPaymentType : 'CASH';
    final String trxId = _isValid(receipt.transactionId) ? receipt.transactionId.toString().trim() : 'N/A';
    final String paymentGateway = _isValid(rawGateway) ? rawGateway : 'SSL';

    final String username = _isValid(receipt.username) ? receipt.username.toString().trim() : 'N/A';
    final String email = _isValid(receipt.email) ? receipt.email.toString().trim() : 'N/A';
    final String phone = _isValid(receipt.phoneNumber) ? receipt.phoneNumber.toString().trim() : 'N/A';

    final String detailsText = _isValid(receipt.details)
        ? receipt.details.toString().trim()
        : 'Payment has been made using $paymentGateway payment gateway.';

    const borderColor = PdfColor.fromInt(0xffE2E8F0);
    const mutedTextColor = PdfColor.fromInt(0xff64748B);
    const lightGreyBg = PdfColor.fromInt(0xffF8FAFC);
    const redBannerColor = PdfColor.fromInt(0xffDA2626);

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 40, vertical: 36),
        build: (pw.Context context) {
          return pw.Container(
            decoration: pw.BoxDecoration(
              color: PdfColors.white,
              borderRadius: pw.BorderRadius.circular(12),
              border: pw.Border.all(color: borderColor, width: 1),
            ),
            padding: const pw.EdgeInsets.all(26),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              mainAxisSize: pw.MainAxisSize.min,
              children: [
                // ── Top Header ──
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    // Left: Logo & Subtitle
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        if (logoImage != null)
                          pw.Container(
                            height: 36,
                            alignment: pw.Alignment.centerLeft,
                            child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                          )
                        else
                          pw.Text(
                            'Fly MM Trip',
                            style: pw.TextStyle(
                              fontSize: 16,
                              fontWeight: pw.FontWeight.bold,
                              color: const PdfColor.fromInt(0xffCC2C22),
                            ),
                          ),
                        pw.SizedBox(height: 6),
                        pw.Text(
                          'Official Payment & Money Receipt',
                          style: const pw.TextStyle(fontSize: 8.5, color: mutedTextColor),
                        ),
                      ],
                    ),

                    // Right: PAID Badge & Date
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                          decoration: pw.BoxDecoration(
                            color: const PdfColor.fromInt(0xffECFDF5),
                            borderRadius: pw.BorderRadius.circular(12),
                            border: pw.Border.all(color: const PdfColor.fromInt(0xffA7F3D0), width: 0.8),
                          ),
                          child: pw.Text(
                            'PAID',
                            style: pw.TextStyle(
                              fontSize: 8.5,
                              fontWeight: pw.FontWeight.bold,
                              color: const PdfColor.fromInt(0xff065F46),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 6),
                        pw.Text(
                          formattedDate,
                          style: const pw.TextStyle(fontSize: 8, color: mutedTextColor),
                        ),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 14),
                pw.Divider(color: borderColor, height: 1, thickness: 0.8),
                pw.SizedBox(height: 14),

                // ── Total Amount Received (Red Banner) ──
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: pw.BoxDecoration(
                    color: redBannerColor,
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      // Left: Label & Amount
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'TOTAL AMOUNT RECEIVED',
                            style: pw.TextStyle(
                              fontSize: 8,
                              fontWeight: pw.FontWeight.bold,
                              color: const PdfColor.fromInt(0xffFECACA),
                              letterSpacing: 0.8,
                            ),
                          ),
                          pw.SizedBox(height: 6),
                          pw.Text(
                            'BDT  $formattedAmount',
                            style: pw.TextStyle(
                              fontSize: 22,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.white,
                            ),
                          ),
                        ],
                      ),

                      // Right: Payment Type / Gateway Pill Badge
                      if (bannerBadgeText.isNotEmpty)
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                          decoration: pw.BoxDecoration(
                            color: const PdfColor.fromInt(0xffCD4B4B),
                            borderRadius: pw.BorderRadius.circular(16),
                          ),
                          child: pw.Text(
                            bannerBadgeText,
                            style: pw.TextStyle(
                              fontSize: 9.5,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 14),

                // ── Transaction & Reference Info Box (3 cols x 2 rows) ──
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: pw.BoxDecoration(
                    color: lightGreyBg,
                    borderRadius: pw.BorderRadius.circular(8),
                    border: pw.Border.all(color: borderColor, width: 0.8),
                  ),
                  child: pw.Column(
                    children: [
                      // Row 1: INVOICE NUMBER, BOOKING REFERENCE, PNR CODE
                      pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Expanded(
                            child: _buildGridItem('INVOICE NUMBER', invoiceNumber),
                          ),
                          pw.SizedBox(width: 12),
                          pw.Expanded(
                            child: _buildGridItem('BOOKING REFERENCE', bookingRef),
                          ),
                          pw.SizedBox(width: 12),
                          pw.Expanded(
                            child: _buildGridItem('PNR CODE', pnrCode),
                          ),
                        ],
                      ),
                      pw.SizedBox(height: 12),

                      // Row 2: PAYMENT TYPE, TRANSACTION ID, PAYMENT GATEWAY
                      pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Expanded(
                            child: _buildGridItem('PAYMENT TYPE', paymentType),
                          ),
                          pw.SizedBox(width: 12),
                          pw.Expanded(
                            child: _buildGridItem('TRANSACTION ID', trxId, isSmallText: trxId.length > 20),
                          ),
                          pw.SizedBox(width: 12),
                          pw.Expanded(
                            child: _buildGridItem('PAYMENT GATEWAY', paymentGateway),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 14),

                // ── Side-by-Side Cards: Customer Info & Payment Details / Note ──
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    // Left Card: Customer Information
                    pw.Expanded(
                      flex: 5,
                      child: pw.Container(
                        padding: const pw.EdgeInsets.all(14),
                        decoration: pw.BoxDecoration(
                          color: PdfColors.white,
                          borderRadius: pw.BorderRadius.circular(8),
                          border: pw.Border.all(color: borderColor, width: 0.8),
                        ),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              'CUSTOMER INFORMATION',
                              style: pw.TextStyle(
                                fontSize: 8,
                                fontWeight: pw.FontWeight.bold,
                                color: const PdfColor.fromInt(0xff475569),
                                letterSpacing: 0.5,
                              ),
                            ),
                            pw.SizedBox(height: 12),
                            _buildInfoRow('Username', username),
                            pw.SizedBox(height: 8),
                            _buildInfoRow('Email', email),
                            pw.SizedBox(height: 8),
                            _buildInfoRow('Phone', phone),
                          ],
                        ),
                      ),
                    ),
                    pw.SizedBox(width: 14),

                    // Right Card: Payment Details / Note
                    pw.Expanded(
                      flex: 5,
                      child: pw.Container(
                        padding: const pw.EdgeInsets.all(14),
                        decoration: pw.BoxDecoration(
                          color: PdfColors.white,
                          borderRadius: pw.BorderRadius.circular(8),
                          border: pw.Border.all(color: borderColor, width: 0.8),
                        ),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              'PAYMENT DETAILS / NOTE',
                              style: pw.TextStyle(
                                fontSize: 8,
                                fontWeight: pw.FontWeight.bold,
                                color: const PdfColor.fromInt(0xff475569),
                                letterSpacing: 0.5,
                              ),
                            ),
                            pw.SizedBox(height: 10),
                            pw.Container(
                              padding: const pw.EdgeInsets.all(10),
                              decoration: pw.BoxDecoration(
                                color: lightGreyBg,
                                borderRadius: pw.BorderRadius.circular(6),
                                border: pw.Border.all(color: borderColor, width: 0.8),
                              ),
                              child: pw.Text(
                                detailsText,
                                style: const pw.TextStyle(
                                  fontSize: 8,
                                  color: PdfColor.fromInt(0xff475569),
                                  lineSpacing: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 20),
                pw.Divider(color: borderColor, height: 1, thickness: 0.8),
                pw.SizedBox(height: 10),

                // ── Footer ──
                pw.Center(
                  child: pw.Text(
                    'Thank you for choosing Fly MM Trip. This is a computer-generated money receipt and does not require a signature.',
                    style: const pw.TextStyle(
                      fontSize: 7.5,
                      color: PdfColor.fromInt(0xff94A3B8),
                    ),
                    textAlign: pw.TextAlign.center,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    return doc.save();
  }

  static pw.Widget _buildGridItem(String label, String value, {bool isSmallText = false}) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: 7,
            fontWeight: pw.FontWeight.bold,
            color: const PdfColor.fromInt(0xff64748B),
            letterSpacing: 0.3,
          ),
        ),
        pw.SizedBox(height: 3.5),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: isSmallText ? 8 : 9,
            fontWeight: pw.FontWeight.bold,
            color: const PdfColor.fromInt(0xff0F172A),
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildInfoRow(String label, String value) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: const pw.TextStyle(fontSize: 7.5, color: PdfColor.fromInt(0xff64748B)),
        ),
        pw.SizedBox(width: 8),
        pw.Flexible(
          child: pw.Text(
            value,
            textAlign: pw.TextAlign.right,
            style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xff0F172A)),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final String trx = receipt.transactionId?.toString().trim() ?? receipt.id?.toString() ?? 'receipt';
    final fileName = 'Money_Receipt_$trx.pdf';

    return Scaffold(
      appBar: const CustomAppBar(title: 'Money Receipt PDF', backgroundColor: Colors.white),
      body: ExcludeSemantics(
        child: PdfPreview(
          maxPageWidth: 700,
          canChangeOrientation: false,
          canChangePageFormat: false,
          canDebug: false,
          pdfFileName: fileName,
          loadingWidget: const Center(child: CircularProgressIndicator(color: AppColors.seed)),
          build: (format) => MoneyReceiptPdfPreviewPage.generateMoneyReceiptPdf(format, receipt),
        ),
      ),
    );
  }
}
