import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

class HotelCardShimmer extends StatelessWidget {
  const HotelCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section Skeleton
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
                  child: Container(height: 180.h, width: double.infinity, color: Colors.white),
                ),
                Positioned(
                  top: 12.h,
                  right: 12.w,
                  child: Container(
                    width: 52.w,
                    height: 26.h,
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20.r)),
                  ),
                ),
              ],
            ),

            // Details Section Skeleton
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hotel Name & Refundable Badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 16.h,
                              width: double.infinity,
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
                            ),
                            SizedBox(height: 6.h),
                            Container(
                              height: 16.h,
                              width: 140.w,
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        width: 82.w,
                        height: 22.h,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),

                  // Location
                  Row(
                    children: [
                      Container(
                        width: 14.w,
                        height: 14.h,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(3.r)),
                      ),
                      SizedBox(width: 6.w),
                      Container(
                        height: 12.h,
                        width: 180.w,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),

                  // Meal Plan
                  Row(
                    children: [
                      Container(
                        width: 16.w,
                        height: 16.h,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(3.r)),
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        height: 12.h,
                        width: 60.w,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
                      ),
                      SizedBox(width: 6.w),
                      Container(
                        height: 20.h,
                        width: 75.w,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),

                  // Facilities Chips
                  Row(
                    children: [
                      Container(
                        height: 22.h,
                        width: 72.w,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12.r)),
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        height: 22.h,
                        width: 68.w,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12.r)),
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        height: 22.h,
                        width: 78.w,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12.r)),
                      ),
                    ],
                  ),

                  SizedBox(height: 16.h),
                  Container(height: 1, color: Colors.white),
                  SizedBox(height: 16.h),

                  // Bottom Price and Button Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Price Column
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 11.h,
                              width: 55.w,
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
                            ),
                            SizedBox(height: 6.h),
                            Container(
                              height: 20.h,
                              width: 130.w,
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
                            ),
                            SizedBox(height: 6.h),
                            Container(
                              height: 11.h,
                              width: 140.w,
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
                            ),
                            SizedBox(height: 4.h),
                            Container(
                              height: 10.h,
                              width: 95.w,
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(width: 12.w),
                      // View Details Button
                      Container(
                        width: 115.w,
                        height: 40.h,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12.r)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
