import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';

class TravelerDatePicker extends StatelessWidget {
  final String label;
  final String hint;
  final DateTime? selectedDate;
  final bool isRequired;
  final VoidCallback onTap;

  const TravelerDatePicker({
    super.key,
    required this.label,
    required this.hint,
    this.selectedDate,
    this.isRequired = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.black87),
            children: [
              if (isRequired)
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: Colors.red, fontSize: 13.sp),
                ),
            ],
          ),
        ),
        SizedBox(height: 8.h),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedDate != null ? DateFormat('dd/MM/yyyy').format(selectedDate!) : hint,
                  style: TextStyle(fontSize: 14.sp, color: selectedDate != null ? Colors.black87 : Colors.grey.shade400),
                ),
                HugeIcon(icon: HugeIcons.strokeRoundedCalendar01, size: 18.sp, color: Colors.grey.shade500),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
