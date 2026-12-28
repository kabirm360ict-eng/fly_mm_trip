import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:fly_mm_trip/core/utilities/amount_formatter.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../flight_booking_history/presentation/widgets/copy_button.dart';
import '../../domain/entities/invoice_list_response_entities.dart';

class InvoiceCard extends StatelessWidget {
  final InvoiceListResponseDataEntities invoice;
  final VoidCallback? onTap;

  const InvoiceCard({super.key, required this.invoice, this.onTap});

  bool _isValid(dynamic v) {
    if (v == null) return false;
    final s = v.toString().trim().toLowerCase();
    return s.isNotEmpty && s != 'null' && s != 'undefined' && s != '--' && s != 'n/a' && s != '#n/a';
  }

  @override
  Widget build(BuildContext context) {
    final bool isPaid = invoice.due == null ||
        invoice.due.toString().toLowerCase() == '--' ||
        (double.tryParse(invoice.due.toString()) ?? 0) <= 0;

    final String fullName = '${invoice.firstName ?? ''} ${invoice.lastName ?? ''}'.trim();
    final String displayName = _isValid(fullName)
        ? fullName
        : (_isValid(invoice.username) ? invoice.username.toString().trim() : 'Customer');

    final String rawInv = invoice.invoiceNumber?.toString().trim() ?? '';
    final bool hasValidInv = _isValid(rawInv);
    final String refType = invoice.refType?.toString().trim() ?? '';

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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(15.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header: Icon + Invoice Number + Status Pill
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
                      child: Icon(Icons.receipt_long_outlined, color: AppColors.seed, size: 19.sp),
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
                                  hasValidInv ? rawInv : 'Invoice Details',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                    letterSpacing: -0.1,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (hasValidInv) ...[
                                SizedBox(width: 6.w),
                                CopyButton(textToCopy: rawInv),
                              ],
                            ],
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'INVOICE',
                            style: GoogleFonts.montserrat(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    _buildStatusChip(isPaid),
                  ],
                ),
                SizedBox(height: 12.h),

                // 2. Amount Summary Strip
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: AppColors.scaffoldBg,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildAmountColumn(
                        'TOTAL AMOUNT',
                        '৳${amountFormatter(invoice.totalAmount)}',
                        AppColors.textPrimary,
                      ),
                      _buildAmountColumn(
                        'BALANCE DUE',
                        '৳${amountFormatter(invoice.due)}',
                        isPaid ? const Color(0xFF047857) : const Color(0xFFB45309),
                        crossAxisAlignment: CrossAxisAlignment.end,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12.h),

                // 3. Compact Meta Info
                if (_isValid(displayName))
                  _buildMetaRow(Icons.person_outline_rounded, displayName),
                if (_isValid(invoice.pnrCode)) ...[
                  SizedBox(height: 6.h),
                  _buildMetaRow(Icons.confirmation_num_outlined, 'PNR: ${invoice.pnrCode.toString().trim()}'),
                ],
                if (_isValid(invoice.email)) ...[
                  SizedBox(height: 6.h),
                  _buildMetaRow(Icons.email_outlined, invoice.email.toString().trim()),
                ],
                if (_isValid(invoice.phoneNumber)) ...[
                  SizedBox(height: 6.h),
                  _buildMetaRow(Icons.phone_outlined, invoice.phoneNumber.toString().trim()),
                ],

                Padding(
                  padding: EdgeInsets.symmetric(vertical: 11.h),
                  child: Divider(height: 1, thickness: 1, color: AppColors.borderLight),
                ),

                // 4. Footer: Date + Type Pill + Chevron
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (invoice.createdAt != null)
                      Row(
                        children: [
                          Icon(Icons.calendar_today_outlined, size: 13.sp, color: AppColors.textSecondary),
                          SizedBox(width: 6.w),
                          Text(
                            DateFormat('dd MMM yyyy, hh:mm a').format(invoice.createdAt!.toLocal()),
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
                    Row(
                      children: [
                        if (_isValid(refType))
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                            decoration: BoxDecoration(
                              color: AppColors.borderLight,
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              refType.toUpperCase(),
                              style: GoogleFonts.montserrat(
                                fontSize: 9.5.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        SizedBox(width: 4.w),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18.sp,
                          color: AppColors.textSecondary.withValues(alpha: 0.55),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(bool isPaid) {
    final bgColor = isPaid ? const Color(0xFFECFDF5) : const Color(0xFFFFFBEB);
    final textColor = isPaid ? const Color(0xFF047857) : const Color(0xFFB45309);
    final dotColor = isPaid ? const Color(0xFF10B981) : const Color(0xFFF59E0B);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6.r,
            height: 6.r,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          SizedBox(width: 5.w),
          Text(
            isPaid ? 'PAID' : 'UNPAID',
            style: GoogleFonts.montserrat(
              fontSize: 9.5.sp,
              fontWeight: FontWeight.w700,
              color: textColor,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountColumn(
    String label,
    String amount,
    Color amountColor, {
    CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.start,
  }) {
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Text(
          label,
          style: GoogleFonts.montserrat(
            fontSize: 9.5.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
            letterSpacing: 0.5,
          ),
        ),
        SizedBox(height: 3.h),
        Text(
          amount,
          style: GoogleFonts.montserrat(
            fontSize: 15.5.sp,
            fontWeight: FontWeight.w800,
            color: amountColor,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }

  Widget _buildMetaRow(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, size: 14.sp, color: AppColors.textSecondary),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.montserrat(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
