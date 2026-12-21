import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
    if (lower.contains('cash')) return const Color(0xFF059669);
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
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.r)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Payment Slip',
                      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.black54),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: Container(
                  constraints: BoxConstraints(maxHeight: 400.h),
                  padding: EdgeInsets.all(12.w),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: InteractiveViewer(
                      panEnabled: true,
                      minScale: 0.5,
                      maxScale: 3.5,
                      child: CachedNetworkImage(
                        imageUrl: fullUrl,
                        fit: BoxFit.contain,
                        placeholder: (context, url) => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                        errorWidget: (context, url, error) => Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.broken_image_outlined, size: 48.r, color: Colors.grey),
                              SizedBox(height: 8.h),
                              Text(
                                'Unable to load payment slip',
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 13.sp),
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

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200, width: 1.2),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 14, spreadRadius: 1, offset: const Offset(0, 6))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Header
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [AppColors.seed, Color(0xFFE53935)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(6.r)),
                              child: Text(
                                'MONEY RECEIPT',
                                style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w800, letterSpacing: 1.1, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 6.h),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                trxId,
                                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: Colors.white),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            SizedBox(width: 8.w),
                            _ReceiptCopyButton(textToCopy: trxId),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle, size: 14.r, color: Colors.white),
                        SizedBox(width: 4.w),
                        Text(
                          'PAID',
                          style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Amount Section
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              color: const Color(0xFFF8FAFC),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Amount Received',
                        style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: Colors.grey.shade600),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'BDT ${amountFormatter(receipt.amount)}',
                        style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w800, color: const Color(0xFF16A34A)),
                      ),
                    ],
                  ),
                  if (gateway.isNotEmpty)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: gatewayColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: gatewayColor.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.account_balance_wallet_outlined, size: 14.r, color: gatewayColor),
                          SizedBox(width: 5.w),
                          Text(
                            gateway.toUpperCase(),
                            style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: gatewayColor),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            // Dashed Divider
            Row(
              children: List.generate(
                300 ~/ 5,
                (index) => Expanded(child: Container(color: index % 2 == 0 ? Colors.transparent : Colors.grey.shade300, height: 1.2)),
              ),
            ),

            // Details Body
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (invoiceNo.isNotEmpty) ...[
                    _buildInfoRow(
                      icon: Icons.receipt_long_outlined,
                      label: 'Invoice Number',
                      value: invoiceNo,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _ReceiptCopyButton(textToCopy: invoiceNo, iconColor: Colors.grey.shade600),
                          if (parsedInvoiceId != null) ...[
                            SizedBox(width: 8.w),
                            InkWell(
                              onTap: () {
                                Navigator.pushNamed(context, AppRoutes.invoiceDetailsScreen, arguments: parsedInvoiceId);
                              },
                              borderRadius: BorderRadius.circular(6.r),
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                decoration: BoxDecoration(color: AppColors.seedLight, borderRadius: BorderRadius.circular(6.r)),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'View Invoice',
                                      style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: AppColors.seed),
                                    ),
                                    SizedBox(width: 2.w),
                                    Icon(Icons.arrow_forward_ios, size: 10.r, color: AppColors.seed),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(height: 12.h),
                  ],

                  if (bookingRef.isNotEmpty || pnr.isNotEmpty) ...[
                    Row(
                      children: [
                        if (bookingRef.isNotEmpty)
                          Expanded(
                            child: _buildInfoRow(icon: Icons.bookmark_border_rounded, label: 'Booking Ref', value: bookingRef),
                          ),
                        if (bookingRef.isNotEmpty && pnr.isNotEmpty) SizedBox(width: 12.w),
                        if (pnr.isNotEmpty)
                          Expanded(
                            child: _buildInfoRow(
                              icon: Icons.airplane_ticket_outlined,
                              label: 'PNR Code',
                              value: pnr,
                              trailing: _ReceiptCopyButton(textToCopy: pnr, iconColor: Colors.grey.shade600),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                  ],

                  if (customerName.isNotEmpty) ...[
                    _buildInfoRow(icon: Icons.person_outline, label: 'Customer', value: customerName),
                    SizedBox(height: 12.h),
                  ],

                  if (phone.isNotEmpty || email.isNotEmpty) ...[
                    Row(
                      children: [
                        if (phone.isNotEmpty)
                          Expanded(
                            child: _buildInfoRow(icon: Icons.phone_outlined, label: 'Phone', value: phone),
                          ),
                        if (phone.isNotEmpty && email.isNotEmpty) SizedBox(width: 12.w),
                        if (email.isNotEmpty)
                          Expanded(
                            child: _buildInfoRow(icon: Icons.email_outlined, label: 'Email', value: email),
                          ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                  ],

                  if (details.isNotEmpty) ...[
                    _buildInfoRow(icon: Icons.notes_outlined, label: 'Payment Note', value: details),
                    SizedBox(height: 12.h),
                  ],

                  SizedBox(height: 14.h),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.seed,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                            padding: EdgeInsets.symmetric(vertical: 10.h),
                            elevation: 0,
                          ),
                          onPressed: () {
                            Navigator.pushNamed(context, AppRoutes.moneyReceiptPdfPreview, arguments: receipt);
                          },
                          icon: Icon(Icons.download_rounded, size: 16.r),
                          label: Text(
                            'Download Receipt',
                            style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      if (slip.isNotEmpty) ...[
                        SizedBox(width: 10.w),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.seed,
                            side: const BorderSide(color: AppColors.seed),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                          ),
                          onPressed: () => _showSlipDialog(context, slip),
                          icon: Icon(Icons.attachment_rounded, size: 16.r),
                          label: Text(
                            'View Slip',
                            style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // Bottom Footer (Date & ID)
            Builder(
              builder: (context) {
                final hasDate = receipt.paymentTime != null && MoneyReceiptDateText.formatDate(receipt.paymentTime).isNotEmpty;
                final hasReceiptId = receipt.id != null;
                if (!hasDate && !hasReceiptId) return const SizedBox.shrink();

                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    border: Border(top: BorderSide(color: Colors.grey.shade200, width: 1)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (hasDate)
                        Row(
                          children: [
                            Icon(Icons.calendar_today_outlined, size: 13.r, color: Colors.grey.shade600),
                            SizedBox(width: 6.w),
                            MoneyReceiptDateText(
                              paymentTime: receipt.paymentTime,
                              style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w500, color: Colors.grey.shade700),
                            ),
                          ],
                        )
                      else
                        const SizedBox.shrink(),
                      if (hasReceiptId)
                        Text(
                          'Receipt #${receipt.id}',
                          style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: Colors.grey.shade500),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({required IconData icon, required String label, required String value, Widget? trailing}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.all(7.r),
          decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.08), shape: BoxShape.circle),
          child: Icon(icon, size: 15.r, color: AppColors.seed),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w600, color: Colors.grey.shade500, letterSpacing: 0.3),
              ),
              SizedBox(height: 2.h),
              Text(
                value,
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.black87),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class _ReceiptCopyButton extends StatefulWidget {
  final String textToCopy;
  final Color? iconColor;

  const _ReceiptCopyButton({required this.textToCopy, this.iconColor});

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
    Clipboard.setData(ClipboardData(text: widget.textToCopy));
    _isCopiedNotifier.value = true;
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      _isCopiedNotifier.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultColor = widget.iconColor ?? Colors.white.withValues(alpha: 0.85);

    return ValueListenableBuilder<bool>(
      valueListenable: _isCopiedNotifier,
      builder: (context, isCopied, _) {
        return InkWell(
          onTap: _copy,
          borderRadius: BorderRadius.circular(4.r),
          child: Padding(
            padding: EdgeInsets.all(3.r),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Icon(
                isCopied ? Icons.check_rounded : Icons.copy_rounded,
                key: ValueKey<bool>(isCopied),
                size: 15.r,
                color: isCopied ? Colors.greenAccent : defaultColor,
              ),
            ),
          ),
        );
      },
    );
  }
}
