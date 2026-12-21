import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
    Color borderColor;
    String displayStatus = upper.replaceAll('_', ' ');

    if (upper.contains('APPROV') ||
        upper.contains('SUCCESS') ||
        upper.contains('COMPLET') ||
        upper.contains('ISSUED') ||
        upper.contains('RECEIVED')) {
      bgColor = const Color(0xFFE8F8F0);
      textColor = const Color(0xFF00A86B);
      borderColor = const Color(0xFFB7EAD0);
      if (upper == 'APPROVED') displayStatus = 'Approved';
    } else if (upper.contains('PROCESS') ||
        upper.contains('REVIEW') ||
        upper.contains('EMBASSY') ||
        upper.contains('BOOKED')) {
      bgColor = const Color(0xFFEBF5FF);
      textColor = const Color(0xFF2684FF);
      borderColor = const Color(0xFFBBDCFF);
      if (upper == 'PROCESSING') displayStatus = 'Processing';
    } else if (upper.contains('CANCEL') ||
        upper.contains('REJECT') ||
        upper.contains('DECLIN') ||
        upper.contains('FAILED')) {
      bgColor = const Color(0xFFFEECEB);
      textColor = const Color(0xFFE52020);
      borderColor = const Color(0xFFF9B8B5);
      if (upper == 'REJECTED') displayStatus = 'Rejected';
      if (upper == 'CANCELLED') displayStatus = 'Cancelled';
    } else {
      // Default / Pending
      bgColor = const Color(0xFFFFF7EB);
      textColor = const Color(0xFFFA7B1E);
      borderColor = const Color(0xFFFFDAB3);
      if (upper == 'PENDING') displayStatus = 'Pending';
    }

    return Container(
      padding: padding ?? EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: borderColor, width: 1.0),
      ),
      child: Text(
        displayStatus,
        style: TextStyle(
          fontSize: fontSize ?? 11.sp,
          fontWeight: FontWeight.w700,
          color: textColor,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
