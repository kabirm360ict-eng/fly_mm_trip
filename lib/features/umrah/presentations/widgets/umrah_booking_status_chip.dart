import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class UmrahBookingStatusChip extends StatelessWidget {
  final dynamic status;

  const UmrahBookingStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    if (status == null) return const SizedBox.shrink();
    final statusStr = status.toString().trim();
    if (statusStr.isEmpty || statusStr.toLowerCase() == 'null') return const SizedBox.shrink();
    final normalized = statusStr.toUpperCase();

    Color bgColor;
    Color textColor;
    String displayLabel;

    switch (normalized) {
      case 'CONFIRMED':
      case 'APPROVED':
      case 'PAID':
      case 'ISSUED':
      case 'SUCCESS':
      case 'COMPLETED':
        bgColor = const Color(0xFFE8F5E9);
        textColor = const Color(0xFF2E7D32);
        displayLabel = normalized.replaceAll('_', ' ');
        break;

      case 'PENDING':
      case 'ON_HOLD':
      case 'HOLD':
      case 'WAITING':
        bgColor = const Color(0xFFFFF3E0);
        textColor = const Color(0xFFE65100);
        displayLabel = normalized.replaceAll('_', ' ');
        break;

      case 'PROCESSING':
      case 'IN_PROGRESS':
      case 'IN_PROCESS':
      case 'BOOKED':
        bgColor = const Color(0xFFE0F2F1);
        textColor = const Color(0xFF00695C);
        displayLabel = normalized.replaceAll('_', ' ');
        break;

      case 'CANCELLED':
      case 'CANCELED':
      case 'REJECTED':
      case 'FAILED':
      case 'VOIDED':
        bgColor = const Color(0xFFFFEBEE);
        textColor = const Color(0xFFC62828);
        displayLabel = normalized.replaceAll('_', ' ');
        break;

      case 'REFUNDED':
        bgColor = const Color(0xFFF3E5F5);
        textColor = const Color(0xFF6A1B9A);
        displayLabel = 'REFUNDED';
        break;

      default:
        bgColor = const Color(0xFFF5F5F5);
        textColor = const Color(0xFF616161);
        displayLabel = statusStr.replaceAll('_', ' ').toUpperCase();
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: textColor.withValues(alpha: 0.2), width: 0.8),
      ),
      child: Text(
        displayLabel,
        style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w700, color: textColor, letterSpacing: 0.4),
      ),
    );
  }
}
