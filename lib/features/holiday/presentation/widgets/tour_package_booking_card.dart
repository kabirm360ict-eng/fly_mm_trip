import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/utilities/amount_formatter.dart';
import '../../../flight_booking_history/presentation/widgets/copy_button.dart';
import '../../domain/entities/tour_package_booking_list_response_entities.dart';
import 'tour_booking_status_chip.dart';

class TourPackageBookingCard extends StatelessWidget {
  final TourPackageBookingListResponseDataEntities booking;
  final VoidCallback? onTap;

  const TourPackageBookingCard({super.key, required this.booking, this.onTap});

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    try {
      return DateFormat('dd MMM yyyy').format(date.toLocal());
    } catch (_) {
      return date.toString().split(' ').first;
    }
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
    final double adultPrice = double.tryParse(booking.adultPrice?.toString() ?? '0') ?? 0.0;
    final double childPrice = double.tryParse(booking.childPrice?.toString() ?? '0') ?? 0.0;
    final int adults = int.tryParse(booking.travelerAdult?.toString() ?? '1') ?? 1;
    final int children = int.tryParse(booking.travelerChild?.toString() ?? '0') ?? 0;
    final int totalTravelers = (adults + children) > 0 ? (adults + children) : 1;

    final double discount = double.tryParse(booking.discount?.toString() ?? '0') ?? 0.0;
    final String discountType = (booking.discountType ?? '').toString().toUpperCase();

    final double subtotal = (adultPrice * adults) + (childPrice * children);
    double discountAmount = 0.0;
    if (discount > 0) {
      if (discountType == 'PERCENTAGE') {
        discountAmount = subtotal * discount / 100;
      } else {
        discountAmount = discount;
      }
    }

    double finalTotal = subtotal - discountAmount;
    if (finalTotal < 0) finalTotal = 0;

    final rawBookingRef = booking.bookingRef?.toString().trim();
    // Filter out malformed backend refs like 'AT-T-00NaN' / 'MM-T-00NaN'
    final bool hasValidBookingRef = _isValid(rawBookingRef) && !rawBookingRef!.toUpperCase().contains('NAN');
    final bookingRefStr = hasValidBookingRef ? rawBookingRef : null;

    final rawBookingId = booking.bookingId?.toString().trim() ?? '';
    final bool hasValidBookingId = _isValid(rawBookingId);
    final bookingIdStr = hasValidBookingId ? rawBookingId : '';

    final displayRef = hasValidBookingRef
        ? bookingRefStr!
        : (hasValidBookingId ? '#$bookingIdStr' : '');

    final title = _isValid(booking.title) ? booking.title.toString().trim() : 'Holiday Tour Package';
    final tourType = _isValid(booking.tourType) ? booking.tourType.toString().trim() : '';
    final travelDateStr = _formatDate(booking.travelDate);
    final rawContact = booking.contactName?.toString().trim() ?? '';
    final hasValidContact = _isValid(rawContact);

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
          onTap: onTap ??
              () {
                HapticFeedback.selectionClick();
                final targetId = booking.bookingId?.toString() ?? booking.tourId?.toString() ?? '';
                if (targetId.isNotEmpty) {
                  Navigator.pushNamed(context, AppRoutes.tourPackageBookingDetailsPage, arguments: targetId);
                } else {
                  Navigator.pushNamed(context, AppRoutes.tourPackageBookingDetailsPage, arguments: booking);
                }
              },
          child: Padding(
            padding: EdgeInsets.all(15.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40.w,
                      height: 40.w,
                      decoration: BoxDecoration(
                        color: AppColors.seedLightest,
                        borderRadius: BorderRadius.circular(11.r),
                      ),
                      child: Center(
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedBeach02,
                          color: AppColors.seed,
                          size: 20.sp,
                        ),
                      ),
                    ),
                    SizedBox(width: 11.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: GoogleFonts.montserrat(
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.2,
                              height: 1.25,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 5.h),
                          Wrap(
                            spacing: 6.w,
                            runSpacing: 4.h,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (tourType.isNotEmpty)
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.5.h),
                                  decoration: BoxDecoration(
                                    color: AppColors.borderLight,
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                  child: Text(
                                    tourType.toUpperCase(),
                                    style: GoogleFonts.montserrat(
                                      fontSize: 9.sp,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textSecondary,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ),
                              if (travelDateStr.isNotEmpty)
                                Text(
                                  'Travel: $travelDateStr',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 11.sp,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    TourBookingStatusChip(status: booking.status?.toString()),
                  ],
                ),

                Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: Divider(height: 1, thickness: 1, color: AppColors.borderLight),
                ),

                // 2. Meta Info Grid
                Row(
                  children: [
                    if (displayRef.isNotEmpty)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hasValidBookingRef ? 'BOOKING REF' : 'BOOKING ID',
                              style: GoogleFonts.montserrat(
                                fontSize: 9.5.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                                letterSpacing: 0.5,
                              ),
                            ),
                            SizedBox(height: 3.h),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    displayRef,
                                    style: GoogleFonts.montserrat(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (bookingRefStr != null && bookingRefStr.isNotEmpty) ...[
                                  SizedBox(width: 4.w),
                                  CopyButton(textToCopy: bookingRefStr),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TRAVELERS',
                            style: GoogleFonts.montserrat(
                              fontSize: 9.5.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.5,
                            ),
                          ),
                          SizedBox(height: 3.h),
                          Text(
                            '$totalTravelers ${totalTravelers > 1 ? 'Persons' : 'Person'} ($adults Adult${children > 0 ? ', $children Child' : ''})',
                            style: GoogleFonts.montserrat(
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),

                // 3. Footer Strip: Contact Person & Total Price + Chevron
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: AppColors.scaffoldBg,
                    borderRadius: BorderRadius.circular(11.r),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (hasValidContact)
                        Expanded(
                          child: Row(
                            children: [
                              Icon(Icons.person_outline_rounded, size: 15.sp, color: AppColors.textSecondary),
                              SizedBox(width: 5.w),
                              Flexible(
                                child: Text(
                                  rawContact,
                                  style: GoogleFonts.montserrat(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textSecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        const Spacer(),
                      SizedBox(width: 8.w),
                      Row(
                        children: [
                          Text(
                            '৳${amountFormatter(finalTotal)}',
                            style: GoogleFonts.montserrat(
                              fontSize: 15.5.sp,
                              fontWeight: FontWeight.w800,
                              color: AppColors.seed,
                              letterSpacing: -0.2,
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
