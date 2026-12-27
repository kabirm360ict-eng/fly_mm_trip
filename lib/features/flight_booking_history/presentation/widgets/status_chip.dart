import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../domain/entities/get_flight_booking_list_entities.dart';

class StatusChip extends StatelessWidget {
  final Status? status;

  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    Color dotColor;
    String text;

    switch (status) {
      case Status.BOOKED:
        bgColor = const Color(0xFFEFF6FF);
        textColor = const Color(0xFF1D4ED8);
        dotColor = const Color(0xFF3B82F6);
        text = 'Booked';
        break;
      case Status.BOOKING_IN_PROCESS:
      case Status.TICKET_IN_PROCESS:
        bgColor = const Color(0xFFF0FDFA);
        textColor = const Color(0xFF0F766E);
        dotColor = const Color(0xFF14B8A6);
        text = status == Status.BOOKING_IN_PROCESS ? 'Processing' : 'Ticketing';
        break;
      case Status.BOOKING_CANCELLED:
      case Status.CANCELLED:
      case Status.VOIDED:
        bgColor = const Color(0xFFFEF2F2);
        textColor = const Color(0xFFB91C1C);
        dotColor = const Color(0xFFEF4444);
        text = status == Status.VOIDED ? 'Voided' : 'Cancelled';
        break;
      case Status.PAID:
      case Status.ISSUED:
        bgColor = const Color(0xFFECFDF5);
        textColor = const Color(0xFF047857);
        dotColor = const Color(0xFF10B981);
        text = status == Status.PAID ? 'Paid' : 'Issued';
        break;
      case Status.PENDING:
      case Status.ON_HOLD:
      case Status.TICKET_HOLD:
        bgColor = const Color(0xFFFFFBEB);
        textColor = const Color(0xFFB45309);
        dotColor = const Color(0xFFF59E0B);
        text = status == Status.PENDING
            ? 'Pending'
            : (status == Status.ON_HOLD ? 'On Hold' : 'Ticket Hold');
        break;
      case Status.REFUNDED:
        bgColor = const Color(0xFFFAF5FF);
        textColor = const Color(0xFF7E22CE);
        dotColor = const Color(0xFFA855F7);
        text = 'Refunded';
        break;
      case Status.REISSUED:
        bgColor = const Color(0xFFEEF2FF);
        textColor = const Color(0xFF4338CA);
        dotColor = const Color(0xFF6366F1);
        text = 'Reissued';
        break;
      default:
        bgColor = const Color(0xFFF1F5F9);
        textColor = const Color(0xFF475569);
        dotColor = const Color(0xFF94A3B8);
        text = status?.toString().split('.').last ?? 'Unknown';
    }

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
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 5.w),
          Text(
            text.toUpperCase(),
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
}
