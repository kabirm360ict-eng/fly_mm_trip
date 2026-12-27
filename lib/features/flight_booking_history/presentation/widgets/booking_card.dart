import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:fly_mm_trip/app/routes/app_routes.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:fly_mm_trip/core/utilities/amount_formatter.dart';
import '../../domain/entities/get_flight_booking_list_entities.dart';
import 'copy_button.dart';
import 'status_chip.dart';

class BookingCard extends StatelessWidget {
  final GetFlightBookingListDataEntities booking;

  const BookingCard({super.key, required this.booking});

  bool _isValid(dynamic v) {
    if (v == null) return false;
    final s = v.toString().trim().toLowerCase();
    return s.isNotEmpty && s != 'null' && s != 'undefined';
  }

  @override
  Widget build(BuildContext context) {
    final hasRoute = _isValid(booking.route);
    final hasDetails = hasRoute || booking.createdAt != null || booking.journeyType != null;
    final hasRefAndPnr = _isValid(booking.pnrCode) && _isValid(booking.bookingRef);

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
          onTap: () {
            HapticFeedback.selectionClick();
            Navigator.pushNamed(context, AppRoutes.singleFlightBookingScreen, arguments: booking.bookingId);
          },
          child: Padding(
            padding: EdgeInsets.all(15.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                if (hasDetails) ...[
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    child: Divider(height: 1, thickness: 1, color: AppColors.borderLight),
                  ),
                  _buildDetails(),
                ],
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: Divider(height: 1, thickness: 1, color: AppColors.borderLight),
                ),
                _buildFooter(),
                if (hasRefAndPnr) ...[
                  SizedBox(height: 10.h),
                  _buildBookingRefRow(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final pnrStr = booking.pnrCode?.toString().trim();
    final refStr = booking.bookingRef?.toString().trim();
    final idStr = booking.bookingId?.toString().trim();

    String displayCode = '';
    String displayLabel = '';
    String copyText = '';

    if (_isValid(pnrStr)) {
      displayCode = pnrStr!.toUpperCase();
      displayLabel = 'PNR CODE';
      copyText = pnrStr;
    } else if (_isValid(refStr)) {
      displayCode = refStr!.toUpperCase();
      displayLabel = 'BOOKING REF';
      copyText = refStr;
    } else if (_isValid(idStr)) {
      displayCode = '#$idStr';
      displayLabel = 'BOOKING ID';
      copyText = idStr!;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 38.w,
          height: 38.w,
          decoration: BoxDecoration(
            color: AppColors.seedLightest,
            borderRadius: BorderRadius.circular(11.r),
          ),
          child: Icon(Icons.flight_takeoff_rounded, color: AppColors.seed, size: 19.sp),
        ),
        if (displayCode.isNotEmpty) ...[
          SizedBox(width: 11.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        displayCode,
                        style: GoogleFonts.montserrat(
                          fontSize: 14.5.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          letterSpacing: 0.1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    CopyButton(textToCopy: copyText),
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  displayLabel,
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
        ] else
          const Spacer(),
        SizedBox(width: 8.w),
        StatusChip(status: booking.status),
      ],
    );
  }

  Widget _buildDetails() {
    final dateFormat = DateFormat('dd MMM yyyy');
    final String dateString = booking.createdAt != null ? dateFormat.format(booking.createdAt!) : '';

    String journeyStr = '';
    if (booking.journeyType == JourneyType.ONE_WAY) journeyStr = 'One Way';
    if (booking.journeyType == JourneyType.ROUND_TRIP) journeyStr = 'Round Trip';
    if (booking.journeyType == JourneyType.MULTI_CITY) journeyStr = 'Multi City';

    final route = booking.route?.toString().trim() ?? '';
    final hasRoute = _isValid(route);

    return Row(
      children: [
        if (hasRoute)
          Expanded(
            child: _buildMetaItem(icon: Icons.route_rounded, label: 'ROUTE', value: route),
          ),
        if (dateString.isNotEmpty)
          Expanded(
            child: _buildMetaItem(icon: Icons.calendar_today_outlined, label: 'DATE', value: dateString),
          ),
        if (journeyStr.isNotEmpty)
          Expanded(
            child: _buildMetaItem(icon: Icons.swap_horiz_rounded, label: 'TYPE', value: journeyStr),
          ),
      ],
    );
  }

  Widget _buildMetaItem({required IconData icon, required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12.sp, color: AppColors.textSecondary.withValues(alpha: 0.7)),
            SizedBox(width: 4.w),
            Text(
              label,
              style: GoogleFonts.montserrat(
                fontSize: 9.5.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        SizedBox(height: 3.h),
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
    );
  }

  Widget _buildFooter() {
    final pax = booking.totalPassenger ?? 0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(Icons.person_outline_rounded, size: 15.sp, color: AppColors.textSecondary),
            SizedBox(width: 5.w),
            Text(
              '$pax ${pax == 1 ? 'Passenger' : 'Passengers'}',
              style: GoogleFonts.montserrat(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Text(
              '৳${amountFormatter(booking.payableAmount ?? 0)}',
              style: GoogleFonts.montserrat(
                fontSize: 16.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.seed,
                letterSpacing: -0.2,
              ),
            ),
            SizedBox(width: 4.w),
            Icon(
              Icons.chevron_right_rounded,
              size: 18.sp,
              color: AppColors.textSecondary.withValues(alpha: 0.5),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBookingRefRow() {
    final ref = booking.bookingRef?.toString().trim();
    if (!_isValid(ref)) return const SizedBox.shrink();

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.65)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.confirmation_num_outlined, size: 14.sp, color: AppColors.textSecondary),
              SizedBox(width: 7.w),
              Text(
                'Ref: ${ref!.toUpperCase()}',
                style: GoogleFonts.montserrat(
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          CopyButton(textToCopy: ref, label: 'Copy'),
        ],
      ),
    );
  }
}
