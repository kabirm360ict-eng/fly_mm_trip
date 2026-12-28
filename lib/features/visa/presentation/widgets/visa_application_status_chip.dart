import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class VisaApplicationStatusChip extends StatelessWidget {
  final String? status;
  final double? fontSize;
  final EdgeInsetsGeometry? padding;

  const VisaApplicationStatusChip({
    super.key,
    required this.status,
    this.fontSize,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final rawStatus = (status ?? 'PENDING').trim();
    final upper = rawStatus.toUpperCase();

    Color bgColor;
    Color textColor;
    Color dotColor;
    String displayStatus = upper.replaceAll('_', ' ');

    if (upper.contains('APPROV') ||
        upper.contains('SUCCESS') ||
        upper.contains('COMPLET') ||
        upper.contains('ISSUED') ||
        upper.contains('RECEIVED')) {
      bgColor = const Color(0xFFECFDF5);
      textColor = const Color(0xFF047857);
      dotColor = const Color(0xFF10B981);
      if (upper == 'APPROVED') displayStatus = 'Approved';
    } else if (upper.contains('PROCESS') ||
        upper.contains('REVIEW') ||
        upper.contains('EMBASSY') ||
        upper.contains('BOOKED')) {
      bgColor = const Color(0xFFEFF6FF);
      textColor = const Color(0xFF1D4ED8);
      dotColor = const Color(0xFF3B82F6);
      if (upper == 'PROCESSING') displayStatus = 'Processing';
    } else if (upper.contains('CANCEL') ||
        upper.contains('REJECT') ||
        upper.contains('DECLIN') ||
        upper.contains('FAILED')) {
      bgColor = const Color(0xFFFEF2F2);
      textColor = const Color(0xFFB91C1C);
      dotColor = const Color(0xFFEF4444);
      if (upper == 'REJECTED') displayStatus = 'Rejected';
      if (upper == 'CANCELLED') displayStatus = 'Cancelled';
    } else {
      bgColor = const Color(0xFFFFFBEB);
      textColor = const Color(0xFFB45309);
      dotColor = const Color(0xFFF59E0B);
      if (upper == 'PENDING') displayStatus = 'Pending';
    }

    return Container(
      padding: padding ?? EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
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
            displayStatus.toUpperCase(),
            style: GoogleFonts.montserrat(
              fontSize: fontSize ?? 9.5.sp,
              fontWeight: FontWeight.w700,
              color: textColor,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
