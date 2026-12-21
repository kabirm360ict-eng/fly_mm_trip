import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constant/app_colors.dart';

class PolicyTab extends StatelessWidget {
  const PolicyTab({super.key});

  static const List<String> _policies = [
    "Cancellation & Date Change penalties are subject to airline policies at the time of request.",
    "Convenience fee and service charges are non-refundable.",
    "For partial cancellations or no-show requests, standard airline no-show charges will apply.",
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: cs.outline.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            color: cs.primary.withValues(alpha: 0.08),
            child: Row(
              children: [
                Icon(Icons.policy_outlined, size: 16.sp, color: cs.primary),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    'Refund & Cancellation Policy',
                    style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700, color: cs.primary),
                  ),
                ),
              ],
            ),
          ),

          // Policy List Content
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _policies.asMap().entries.map((entry) {
                final index = entry.key;
                final text = entry.value;

                return Padding(
                  padding: EdgeInsets.only(bottom: index == _policies.length - 1 ? 0 : 12.h),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: EdgeInsets.only(top: 6.h, right: 10.w),
                        width: 6.r,
                        height: 6.r,
                        decoration: BoxDecoration(color: AppColors.seed, shape: BoxShape.circle),
                      ),
                      Expanded(
                        child: SelectableText(
                          text,
                          style: TextStyle(fontSize: 13.sp, height: 1.45, color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
