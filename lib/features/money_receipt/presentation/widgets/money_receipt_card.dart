import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/utilities/amount_formatter.dart';
import '../../domain/entities/money_receipt_response_entities.dart';
import 'money_receipt_date_text.dart';

class MoneyReceiptCard extends StatelessWidget {
  final MoneyReceiptResponseDataEntities receipt;

  const MoneyReceiptCard({super.key, required this.receipt});

  Color _getGatewayColor(String? gateway) {
    if (gateway == null) return const Color(0xFF475569);
    final lower = gateway.toLowerCase();
    if (lower.contains('bkash')) return const Color(0xFFE2136E);
    if (lower.contains('nagad')) return const Color(0xFFF7941D);
    if (lower.contains('rocket')) return const Color(0xFF8C3494);
    if (lower.contains('ssl')) return const Color(0xFF00629B);
    if (lower.contains('brac') || lower.contains('ebl') || lower.contains('bank')) {
      return const Color(0xFF1E3A8A);
    }
    if (lower.contains('cash')) return const Color(0xFF047857);
    return const Color(0xFF475569);
  }

  void _showSlipDialog(BuildContext context, String slipPath) {
    String fullUrl = slipPath;
    if (!fullUrl.startsWith('http://') && !fullUrl.startsWith('https://')) {
      final cleanPath = fullUrl.startsWith('/') ? fullUrl.substring(1) : fullUrl;
      fullUrl = '${AppUrls.imageBaseUrl}/$cleanPath';
    }

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20.r),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(18.w, 12.h, 12.w, 12.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Payment Slip',
                      style: GoogleFonts.montserrat(
                        fontSize: 15.5.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: AppColors.textSecondary, size: 20.sp),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: AppColors.borderLight),
              Flexible(
                child: Container(
                  constraints: BoxConstraints(maxHeight: 400.h),
                  padding: EdgeInsets.all(14.w),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: InteractiveViewer(
                      panEnabled: true,
                      minScale: 0.5,
                      maxScale: 3.5,
                      child: CachedNetworkImage(
                        imageUrl: fullUrl,
                        fit: BoxFit.contain,
                        placeholder: (context, url) => const Center(
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.seed),
                        ),
                        errorWidget: (context, url, error) => Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.broken_image_outlined, size: 46.r, color: AppColors.textSecondary),
                              SizedBox(height: 8.h),
                              Text(
                                'Unable to load payment slip',
                                style: GoogleFonts.montserrat(
                                  color: AppColors.textSecondary,
                                  fontSize: 12.5.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _isValid(dynamic val) {
    if (val == null) return false;
    final str = val.toString().trim();
    if (str.isEmpty) return false;
    final lower = str.toLowerCase();
    return lower != 'null' && lower != 'undefined' && lower != 'n/a' && lower != '--' && lower != '-';
  }

  @override
  Widget build(BuildContext context) {
    final rawGateway = receipt.paymentType?.toString().trim() ?? receipt.paymentGateway?.toString().trim();
    final gateway = _isValid(rawGateway) ? rawGateway! : '';
    final gatewayColor = _getGatewayColor(gateway.isNotEmpty ? gateway : null);
    final String rawTrx = receipt.transactionId?.toString().trim() ?? '';
    final String trxId = _isValid(rawTrx) ? rawTrx : (_isValid(receipt.id) ? '#${receipt.id}' : '');
    final String invoiceNo = _isValid(receipt.invoiceNumber) ? receipt.invoiceNumber.toString().trim() : '';
    final String customerName = _isValid(receipt.username) ? receipt.username.toString().trim() : '';
    final String phone = _isValid(receipt.phoneNumber) ? receipt.phoneNumber.toString().trim() : '';
    final String email = _isValid(receipt.email) ? receipt.email.toString().trim() : '';
    final String bookingRef = _isValid(receipt.bookingRef) ? receipt.bookingRef.toString().trim() : '';
    final String pnr = _isValid(receipt.pnrCode) ? receipt.pnrCode.toString().trim() : '';
    final String details = _isValid(receipt.details) ? receipt.details.toString().trim() : '';
    final String slip = _isValid(receipt.paymentSlip) ? receipt.paymentSlip.toString().trim() : '';

    final int? parsedInvoiceId = (_isValid(receipt.invoiceId) && int.tryParse(receipt.invoiceId.toString()) != null)
        ? int.parse(receipt.invoiceId.toString())
        : null;

    final hasDate = receipt.paymentTime != null && MoneyReceiptDateText.formatDate(receipt.paymentTime).isNotEmpty;
    final hasReceiptId = receipt.id != null;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.75), width: 1.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.all(15.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header: Icon + TrxID + PAID badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 38.w,
                  height: 38.w,
                  decoration: BoxDecoration(
                    color: AppColors.seedLightest,
                    borderRadius: BorderRadius.circular(11.r),
                  ),
                  child: Icon(Icons.receipt_outlined, color: AppColors.seed, size: 19.sp),
                ),
                SizedBox(width: 11.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              trxId.isNotEmpty ? trxId : 'Money Receipt',
                              style: GoogleFonts.montserrat(
                                fontSize: 13.5.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (trxId.isNotEmpty) ...[
                            SizedBox(width: 4.w),
                            _ReceiptCopyButton(textToCopy: trxId),
                          ],
                        ],
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'TRANSACTION ID',
                        style: GoogleFonts.montserrat(
                          fontSize: 9.5.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6.r,
                        height: 6.r,
                        decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle),
                      ),
                      SizedBox(width: 5.w),
                      Text(
                        'PAID',
                        style: GoogleFonts.montserrat(
                          fontSize: 9.5.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF047857),
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),

            // 2. Amount Received Strip
            Container(
              padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 11.h),
              decoration: BoxDecoration(
                color: AppColors.scaffoldBg,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AMOUNT RECEIVED',
                        style: GoogleFonts.montserrat(
                          fontSize: 9.5.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        '৳${amountFormatter(receipt.amount)}',
                        style: GoogleFonts.montserrat(
                          fontSize: 17.5.sp,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF047857),
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),
                  if (gateway.isNotEmpty)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                      decoration: BoxDecoration(
                        color: gatewayColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: gatewayColor.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.account_balance_wallet_outlined, size: 13.sp, color: gatewayColor),
                          SizedBox(width: 5.w),
                          Text(
                            gateway.toUpperCase(),
                            style: GoogleFonts.montserrat(
                              fontSize: 10.5.sp,
                              fontWeight: FontWeight.w700,
                              color: gatewayColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 12.h),

            // 3. Compact Meta Info
            if (invoiceNo.isNotEmpty) ...[
              _buildInfoRow(
                icon: Icons.receipt_long_outlined,
                label: 'Invoice',
                value: invoiceNo,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _ReceiptCopyButton(textToCopy: invoiceNo),
                    if (parsedInvoiceId != null) ...[
                      SizedBox(width: 6.w),
                      InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          Navigator.pushNamed(context, AppRoutes.invoiceDetailsScreen, arguments: parsedInvoiceId);
                        },
                        borderRadius: BorderRadius.circular(8.r),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: AppColors.seedLightest,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'View',
                                style: GoogleFonts.montserrat(
                                  fontSize: 10.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.seed,
                                ),
                              ),
                              SizedBox(width: 2.w),
                              Icon(Icons.chevron_right_rounded, size: 14.sp, color: AppColors.seed),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 9.h),
            ],
            if (bookingRef.isNotEmpty || pnr.isNotEmpty) ...[
              Row(
                children: [
                  if (bookingRef.isNotEmpty)
                    Expanded(
                      child: _buildInfoRow(
                        icon: Icons.bookmark_border_rounded,
                        label: 'Booking Ref',
                        value: bookingRef,
                      ),
                    ),
                  if (bookingRef.isNotEmpty && pnr.isNotEmpty) SizedBox(width: 10.w),
                  if (pnr.isNotEmpty)
                    Expanded(
                      child: _buildInfoRow(
                        icon: Icons.confirmation_num_outlined,
                        label: 'PNR',
                        value: pnr,
                        trailing: _ReceiptCopyButton(textToCopy: pnr),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 9.h),
            ],
            if (customerName.isNotEmpty) ...[
              _buildInfoRow(icon: Icons.person_outline_rounded, label: 'Customer', value: customerName),
              SizedBox(height: 9.h),
            ],
            if (phone.isNotEmpty || email.isNotEmpty) ...[
              Row(
                children: [
                  if (phone.isNotEmpty)
                    Expanded(
                      child: _buildInfoRow(icon: Icons.phone_outlined, label: 'Phone', value: phone),
                    ),
                  if (phone.isNotEmpty && email.isNotEmpty) SizedBox(width: 10.w),
                  if (email.isNotEmpty)
                    Expanded(
                      child: _buildInfoRow(icon: Icons.email_outlined, label: 'Email', value: email),
                    ),
                ],
              ),
              SizedBox(height: 9.h),
            ],
            if (details.isNotEmpty) ...[
              _buildInfoRow(icon: Icons.notes_rounded, label: 'Note', value: details),
              SizedBox(height: 9.h),
            ],

            SizedBox(height: 6.h),

            // 4. Actions
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 42.h,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.seed,
                        foregroundColor: AppColors.surface,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                        elevation: 0,
                      ),
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        Navigator.pushNamed(context, AppRoutes.moneyReceiptPdfPreview, arguments: receipt);
                      },
                      icon: Icon(Icons.download_rounded, size: 16.sp),
                      label: Text(
                        'Download Receipt',
                        style: GoogleFonts.montserrat(fontSize: 12.sp, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
                if (slip.isNotEmpty) ...[
                  SizedBox(width: 10.w),
                  SizedBox(
                    height: 42.h,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                        padding: EdgeInsets.symmetric(horizontal: 14.w),
                      ),
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        _showSlipDialog(context, slip);
                      },
                      icon: Icon(Icons.attachment_rounded, size: 16.sp),
                      label: Text(
                        'View Slip',
                        style: GoogleFonts.montserrat(fontSize: 12.sp, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ],
            ),

            // 5. Footer
            if (hasDate || hasReceiptId) ...[
              Padding(
                padding: EdgeInsets.only(top: 12.h, bottom: 8.h),
                child: Divider(height: 1, thickness: 1, color: AppColors.borderLight),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (hasDate)
                    Row(
                      children: [
                        Icon(Icons.calendar_today_outlined, size: 12.sp, color: AppColors.textSecondary),
                        SizedBox(width: 6.w),
                        MoneyReceiptDateText(
                          paymentTime: receipt.paymentTime,
                          style: GoogleFonts.montserrat(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    )
                  else
                    const SizedBox.shrink(),
                  if (hasReceiptId)
                    Text(
                      'Receipt #${receipt.id}',
                      style: GoogleFonts.montserrat(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    Widget? trailing,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 28.w,
          height: 28.w,
          decoration: BoxDecoration(
            color: AppColors.borderLight,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(icon, size: 14.sp, color: AppColors.textSecondary),
        ),
        SizedBox(width: 9.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.montserrat(
                  fontSize: 9.5.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.3,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                value,
                style: GoogleFonts.montserrat(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (trailing != null) trailing,
      ],
    );
  }
}

class _ReceiptCopyButton extends StatefulWidget {
  final String textToCopy;

  const _ReceiptCopyButton({required this.textToCopy});

  @override
  State<_ReceiptCopyButton> createState() => _ReceiptCopyButtonState();
}

class _ReceiptCopyButtonState extends State<_ReceiptCopyButton> {
  final ValueNotifier<bool> _isCopiedNotifier = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _isCopiedNotifier.dispose();
    super.dispose();
  }

  void _copy() async {
    if (_isCopiedNotifier.value || widget.textToCopy.isEmpty) return;
    HapticFeedback.selectionClick();
    Clipboard.setData(ClipboardData(text: widget.textToCopy));
    _isCopiedNotifier.value = true;
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      _isCopiedNotifier.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _isCopiedNotifier,
      builder: (context, isCopied, _) {
        return InkWell(
          onTap: _copy,
          borderRadius: BorderRadius.circular(4.r),
          child: Padding(
            padding: EdgeInsets.all(3.r),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: Icon(
                isCopied ? Icons.check_rounded : Icons.copy_rounded,
                key: ValueKey<bool>(isCopied),
                size: 14.sp,
                color: isCopied ? AppColors.success : AppColors.textSecondary,
              ),
            ),
          ),
        );
      },
    );
  }
}
