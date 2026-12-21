import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';

import '../../../../app/routes/app_routes.dart';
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
    final bool hasValidBookingRef = _isValid(rawBookingRef) && rawBookingRef != 'AT-T-00NaN';
    final bookingRefStr = hasValidBookingRef ? rawBookingRef : null;

    final rawBookingId = booking.bookingId?.toString().trim() ?? '';
    final bool hasValidBookingId = _isValid(rawBookingId);
    final bookingIdStr = hasValidBookingId ? rawBookingId : '';

    final displayRef = hasValidBookingRef
        ? bookingRefStr!
        : (hasValidBookingId ? '#$bookingIdStr' : '');

    final title = _isValid(booking.title) ? booking.title.toString().trim() : 'Holiday Tour Package';
    final tourType = _isValid(booking.tourType) ? booking.tourType.toString().trim() : '';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200, width: 1.0),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.035), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16.r),
          onTap:
              onTap ??
              () {
                final targetId = booking.bookingId?.toString() ?? booking.tourId?.toString() ?? '';
                if (targetId.isNotEmpty) {
                  Navigator.pushNamed(context, AppRoutes.tourPackageBookingDetailsPage, arguments: targetId);
                } else {
                  Navigator.pushNamed(context, AppRoutes.tourPackageBookingDetailsPage, arguments: booking);
                }
              },
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.all(10.w),
                      decoration: BoxDecoration(color: const Color(0xFFFA7B1E).withValues(alpha: 0.10), borderRadius: BorderRadius.circular(12.r)),
                      child: HugeIcon(icon: HugeIcons.strokeRoundedBeach02, color: const Color(0xFFFA7B1E), size: 22.sp),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: GoogleFonts.montserrat(
                              fontSize: 14.5.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1E293B),
                              height: 1.25,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 4.h),
                          Wrap(
                            spacing: 8.w,
                            runSpacing: 4.h,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (tourType.isNotEmpty)
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFA7B1E).withValues(alpha: 0.10),
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                  child: Text(
                                    tourType,
                                    style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.w600, color: const Color(0xFFFA7B1E)),
                                  ),
                                ),
                              if (_formatDate(booking.travelDate).isNotEmpty)
                                Text(
                                  'Travel: ${_formatDate(booking.travelDate)}',
                                  style: TextStyle(fontSize: 11.5.sp, color: const Color(0xFF64748B), fontWeight: FontWeight.w500),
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
                  child: Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
                ),

                // Details Grid: Reference & Date, Contact & Travelers
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Booking Ref',
                            style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade500),
                          ),
                          SizedBox(height: 3.h),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  displayRef,
                                  style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w700, color: Colors.black87),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (bookingRefStr != null && bookingRefStr.isNotEmpty) ...[SizedBox(width: 4.w), CopyButton(textToCopy: bookingRefStr)],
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
                            'Travelers',
                            style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade500),
                          ),
                          SizedBox(height: 3.h),
                          Text(
                            '$totalTravelers Person${totalTravelers > 1 ? 's' : ''} ($adults Adult${children > 0 ? ', $children Child' : ''})',
                            style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: Colors.black87),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 10.h),

                Builder(
                  builder: (context) {
                    final rawContact = booking.contactName?.toString().trim() ?? '';
                    final bool hasValidContact = rawContact.isNotEmpty &&
                        rawContact.toLowerCase() != 'null' &&
                        rawContact.toLowerCase() != 'undefined';
                    final String travelDateStr = _formatDate(booking.travelDate);
                    final bool hasValidTravelDate = travelDateStr.isNotEmpty;
                    final bool hasLeftCol = hasValidContact || hasValidTravelDate;

                    return Row(
                      children: [
                        if (hasLeftCol)
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  hasValidContact ? 'Contact Person' : 'Travel Date',
                                  style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade500),
                                ),
                                SizedBox(height: 3.h),
                                Text(
                                  hasValidContact ? rawContact : travelDateStr,
                                  style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w600, color: Colors.black87),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: hasLeftCol ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Total Price',
                                style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade500),
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                '৳ ${amountFormatter(finalTotal)}',
                                style: GoogleFonts.montserrat(fontSize: 14.sp, fontWeight: FontWeight.w700, color: const Color(0xFFFA7B1E)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),

                Padding(
                  padding: EdgeInsets.symmetric(vertical: 10.h),
                  child: Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
                ),

                // Footer action button
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'View Booking Details',
                      style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: const Color(0xFFFA7B1E)),
                    ),
                    SizedBox(width: 4.w),
                    Icon(Icons.arrow_forward_ios_rounded, size: 12.sp, color: const Color(0xFFFA7B1E)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
