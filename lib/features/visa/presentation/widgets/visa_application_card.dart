import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';

import '../../../../app/routes/app_routes.dart';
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
                if (appIdStr.isNotEmpty) {
                  Navigator.pushNamed(context, AppRoutes.visaApplicationDetailsPage, arguments: appIdStr);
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
                      decoration: BoxDecoration(color: const Color(0xFF00A86B).withValues(alpha: 0.10), borderRadius: BorderRadius.circular(12.r)),
                      child: HugeIcon(icon: HugeIcons.strokeRoundedPassport, color: const Color(0xFF00A86B), size: 22.sp),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            countryDisplay,
                            style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B), height: 1.25),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 3.h),
                          Text(
                            validity.isNotEmpty ? '$visaType • $validity' : visaType,
                            style: TextStyle(fontSize: 12.sp, color: const Color(0xFF64748B), fontWeight: FontWeight.w500),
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
                  child: Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
                ),

                // Details Grid: Reference & Date, Travelers & Validity
                Builder(
                  builder: (context) {
                    final String appliedDateStr = _formatDate(application.applicationDate);
                    final bool hasAppliedDate = appliedDateStr.isNotEmpty;
                    final bool hasRef = displayRef.isNotEmpty;

                    if (!hasRef && !hasAppliedDate) return const SizedBox.shrink();

                    return Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: Row(
                        children: [
                          if (hasRef)
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Application Ref',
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
                                    'Applied On',
                                    style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade500),
                                  ),
                                  SizedBox(height: 3.h),
                                  Text(
                                    appliedDateStr,
                                    style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w600, color: Colors.black87),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),

                Row(
                  children: [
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
                            '$travelersCount Person(s)',
                            style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w600, color: Colors.black87),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Payable Amount',
                            style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade500),
                          ),
                          SizedBox(height: 3.h),
                          Text(
                            '৳ ${amountFormatter(payable)}',
                            style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w700, color: const Color(0xFF00A86B)),
                          ),
                        ],
                      ),
                    ),
                  ],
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
                      'View Application Details',
                      style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: const Color(0xFF00A86B)),
                    ),
                    SizedBox(width: 4.w),
                    Icon(Icons.arrow_forward_ios_rounded, size: 12.sp, color: const Color(0xFF00A86B)),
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
