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
import '../../domain/entities/visa_application_list_response_entities.dart';
import 'visa_application_status_chip.dart';

class VisaApplicationCard extends StatelessWidget {
  final VisaApplicationListResponseDataEntities application;
  final VoidCallback? onTap;

  const VisaApplicationCard({super.key, required this.application, this.onTap});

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
    final country = application.countryName?.toString().trim();
    final countryDisplay = _isValid(country) ? country! : 'Visa Application';
    final visaType = _isValid(application.type) ? application.type.toString().trim() : 'Visa';
    final validity = _isValid(application.maxValidity) ? application.maxValidity.toString().trim() : '';
    final travelersCount = _isValid(application.traveler) ? application.traveler.toString().trim() : '1';
    final payable = double.tryParse(application.payable?.toString() ?? application.visaFee?.toString() ?? '0') ?? 0.0;
    final rawBookingRef = application.bookingRef?.toString().trim();
    final bool hasValidBookingRef = _isValid(rawBookingRef);
    final bookingRefStr = hasValidBookingRef ? rawBookingRef : null;

    final rawAppId = application.id?.toString().trim() ?? '';
    final bool hasValidAppId = _isValid(rawAppId);
    final appIdStr = hasValidAppId ? rawAppId : '';

    final displayRef = hasValidBookingRef ? bookingRefStr! : (hasValidAppId ? '#$appIdStr' : '');
    final appliedDateStr = _formatDate(application.applicationDate);
    final hasAppliedDate = appliedDateStr.isNotEmpty;
    final hasRef = displayRef.isNotEmpty;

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
                if (appIdStr.isNotEmpty) {
                  Navigator.pushNamed(context, AppRoutes.visaApplicationDetailsPage, arguments: appIdStr);
                }
              },
          child: Padding(
            padding: EdgeInsets.all(15.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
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
                          icon: HugeIcons.strokeRoundedPassport,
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
                            countryDisplay,
                            style: GoogleFonts.montserrat(
                              fontSize: 14.5.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            validity.isNotEmpty ? '$visaType • $validity' : visaType,
                            style: GoogleFonts.montserrat(
                              fontSize: 11.5.sp,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    const VisaApplicationStatusChip(status: 'Pending'),
                  ],
                ),

                Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: Divider(height: 1, thickness: 1, color: AppColors.borderLight),
                ),

                // 2. Meta Info Grid
                if (hasRef || hasAppliedDate) ...[
                  Row(
                    children: [
                      if (hasRef)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'APPLICATION REF',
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
                      if (hasAppliedDate)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: hasRef ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                            children: [
                              Text(
                                'APPLIED ON',
                                style: GoogleFonts.montserrat(
                                  fontSize: 9.5.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                appliedDateStr,
                                style: GoogleFonts.montserrat(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 11.h),
                ],

                // 3. Footer: Travelers & Payable Amount + Chevron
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
                      Row(
                        children: [
                          Icon(Icons.person_outline_rounded, size: 15.sp, color: AppColors.textSecondary),
                          SizedBox(width: 5.w),
                          Text(
                            '$travelersCount ${travelersCount == '1' ? 'Traveler' : 'Travelers'}',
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
                            '৳${amountFormatter(payable)}',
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
