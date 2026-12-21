import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/utilities/amount_formatter.dart';
import '../../domain/entities/manual_bank_transfer_list_response_entities.dart';

class ManualBankTransferCard extends StatelessWidget {
  final ManualBankTransferItemEntities transfer;

  const ManualBankTransferCard({super.key, required this.transfer});

  bool _isValid(dynamic val) {
    if (val == null) return false;
    final str = val.toString().trim();
    if (str.isEmpty) return false;
    final lower = str.toLowerCase();
    return lower != 'null' && lower != 'undefined' && lower != 'n/a' && lower != '--' && lower != '-';
  }

  String _formatDate(dynamic dateVal) {
    if (dateVal == null) return '--';
    final str = dateVal.toString().trim();
    if (str.isEmpty || str == 'null') return '--';
    try {
      final parsed = DateTime.parse(str).toLocal();
      return DateFormat('dd MMM yyyy').format(parsed);
    } catch (_) {
      if (str.contains('T')) {
        return str.split('T').first;
      }
      return str;
    }
  }

  String _formatDateTime(dynamic dateVal) {
    if (dateVal == null) return '';
    final str = dateVal.toString().trim();
    if (str.isEmpty || str == 'null') return '';
    try {
      final parsed = DateTime.parse(str).toLocal();
      return DateFormat('dd MMM yyyy, hh:mm a').format(parsed);
    } catch (_) {
      return str;
    }
  }

  Color _getStatusColor(String? status) {
    final lower = status?.toLowerCase().trim() ?? '';
    if (lower == 'approved') {
      return const Color(0xFF16A34A);
    }
    if (lower == 'pending') {
      return const Color(0xFFF59E0B);
    }
    if (lower == 'rejected') {
      return const Color(0xFFDC2626);
    }
    return const Color(0xFF64748B);
  }

  Color _getStatusBgColor(String? status) {
    final lower = status?.toLowerCase().trim() ?? '';
    if (lower == 'approved') {
      return const Color(0xFFDCFCE7);
    }
    if (lower == 'pending') {
      return const Color(0xFFFEF3C7);
    }
    if (lower == 'rejected') {
      return const Color(0xFFFEE2E2);
    }
    return const Color(0xFFF1F5F9);
  }

  IconData _getStatusIcon(String? status) {
    final lower = status?.toLowerCase().trim() ?? '';
    if (lower == 'approved') {
      return Icons.check_circle_rounded;
    }
    if (lower == 'pending') {
      return Icons.access_time_rounded;
    }
    if (lower == 'rejected') {
      return Icons.cancel_rounded;
    }
    return Icons.info_outline_rounded;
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
                      'Bank Transfer Slip',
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
                  constraints: BoxConstraints(maxHeight: 420.h),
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
                                'Unable to load transfer slip',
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

  @override
  Widget build(BuildContext context) {
    final String bankName = _isValid(transfer.bankName) ? transfer.bankName.toString().trim() : 'Bank Transfer';
    final String amount = _isValid(transfer.amount) ? transfer.amount.toString().trim() : '0.00';
    final String formattedAmount = amountFormatter(amount);
    final String status = _isValid(transfer.status) ? transfer.status.toString().trim() : 'pending';
    final String displayStatus = status.toUpperCase();
    final Color statusColor = _getStatusColor(status);
    final Color statusBgColor = _getStatusBgColor(status);
    final IconData statusIcon = _getStatusIcon(status);

    final String transferDateStr = _formatDate(transfer.transferDate ?? transfer.createdAt);
    final String createdAtStr = _formatDateTime(transfer.createdAt);
    final String refType = _isValid(transfer.refType) ? transfer.refType.toString().trim() : 'flight';
    final String slip = _isValid(transfer.invoiceCopy) ? transfer.invoiceCopy.toString().trim() : '';

    final int? parsedInvoiceId = (_isValid(transfer.invoiceId) && int.tryParse(transfer.invoiceId.toString()) != null)
        ? int.parse(transfer.invoiceId.toString())
        : null;

    final String fullName = '${transfer.firstName ?? ''} ${transfer.lastName ?? ''}'.trim();
    final String customerName = fullName.isNotEmpty
        ? fullName
        : (_isValid(transfer.username) ? transfer.username.toString().trim() : '');

    final String transferIdStr = _isValid(transfer.id) ? '#${transfer.id}' : '';

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            spreadRadius: 1,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top Header ──
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.seed, Color(0xFFE53935)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            'BANK TRANSFER',
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        if (transferIdStr.isNotEmpty) ...[
                          SizedBox(height: 6.h),
                          Row(
                            children: [
                              Text(
                                'Transfer ID: $transferIdStr',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              _TransferCopyButton(textToCopy: transfer.id.toString()),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),

                  // Status Badge
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: statusBgColor,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, size: 14.r, color: statusColor),
                        SizedBox(width: 4.w),
                        Text(
                          displayStatus,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Amount & Bank Section ──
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
                        'Transfer Amount',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'BDT $formattedAmount',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w800,
                          color: status == 'approved' ? const Color(0xFF16A34A) : AppColors.seed,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    constraints: BoxConstraints(maxWidth: 160.w),
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E3A8A).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(color: const Color(0xFF1E3A8A).withValues(alpha: 0.25)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.account_balance, size: 14.r, color: const Color(0xFF1E3A8A)),
                        SizedBox(width: 5.w),
                        Flexible(
                          child: Text(
                            bankName.toUpperCase(),
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1E3A8A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Dashed Divider ──
            Row(
              children: List.generate(
                300 ~/ 5,
                (index) => Expanded(
                  child: Container(
                    color: index % 2 == 0 ? Colors.transparent : Colors.grey.shade300,
                    height: 1.2,
                  ),
                ),
              ),
            ),

            // ── Details Body ──
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Invoice row with View Invoice button
                  if (parsedInvoiceId != null) ...[
                    _buildInfoRow(
                      icon: Icons.receipt_long_outlined,
                      label: 'Invoice Number',
                      value: 'Invoice #$parsedInvoiceId',
                      trailing: InkWell(
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.invoiceDetailsScreen,
                            arguments: parsedInvoiceId,
                          );
                        },
                        borderRadius: BorderRadius.circular(6.r),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                          decoration: BoxDecoration(
                            color: AppColors.seedLight,
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'See Invoice',
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.seed,
                                ),
                              ),
                              SizedBox(width: 3.w),
                              Icon(Icons.arrow_forward_ios, size: 10.r, color: AppColors.seed),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                  ],

                  // Transfer Date & Ref Type
                  Row(
                    children: [
                      Expanded(
                        child: _buildInfoRow(
                          icon: Icons.calendar_today_outlined,
                          label: 'Transfer Date',
                          value: transferDateStr,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: _buildInfoRow(
                          icon: refType == 'flight' ? Icons.flight_takeoff_rounded : Icons.tour_outlined,
                          label: 'Reference Type',
                          value: refType.toUpperCase(),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),

                  // Customer Name
                  if (customerName.isNotEmpty) ...[
                    _buildInfoRow(
                      icon: Icons.person_outline_rounded,
                      label: 'Account / Customer',
                      value: customerName,
                      trailing: _isValid(transfer.username) && transfer.username.toString() != customerName
                          ? Text(
                              '@${transfer.username}',
                              style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade500),
                            )
                          : null,
                    ),
                    SizedBox(height: 12.h),
                  ],

                  // Action Buttons (Slip & Invoice)
                  Row(
                    children: [
                      if (parsedInvoiceId != null)
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.seed,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                              elevation: 0,
                            ),
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.invoiceDetailsScreen,
                                arguments: parsedInvoiceId,
                              );
                            },
                            icon: Icon(Icons.receipt_long_rounded, size: 16.r),
                            label: Text(
                              'See Invoice',
                              style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      if (parsedInvoiceId != null && slip.isNotEmpty) SizedBox(width: 10.w),
                      if (slip.isNotEmpty)
                        Expanded(
                          child: OutlinedButton.icon(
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
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // ── Bottom Footer (Submitted date & ID) ──
            if (createdAtStr.isNotEmpty || transferIdStr.isNotEmpty)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  border: Border(top: BorderSide(color: Colors.grey.shade200, width: 1)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (createdAtStr.isNotEmpty)
                      Row(
                        children: [
                          Icon(Icons.schedule_rounded, size: 13.r, color: Colors.grey.shade600),
                          SizedBox(width: 6.w),
                          Text(
                            createdAtStr,
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      )
                    else
                      const SizedBox.shrink(),
                    if (transferIdStr.isNotEmpty)
                      Text(
                        'Transfer $transferIdStr',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade500,
                        ),
                      ),
                  ],
                ),
              ),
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
          padding: EdgeInsets.all(7.r),
          decoration: BoxDecoration(
            color: AppColors.seed.withValues(alpha: 0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 15.r, color: AppColors.seed),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade500,
                  letterSpacing: 0.3,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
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

class _TransferCopyButton extends StatefulWidget {
  final String textToCopy;

  const _TransferCopyButton({required this.textToCopy});

  @override
  State<_TransferCopyButton> createState() => _TransferCopyButtonState();
}

class _TransferCopyButtonState extends State<_TransferCopyButton> {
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
                size: 14.r,
                color: isCopied ? Colors.greenAccent : Colors.white.withValues(alpha: 0.85),
              ),
            ),
          ),
        );
      },
    );
  }
}
