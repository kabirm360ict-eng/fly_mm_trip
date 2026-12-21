import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

class UmrahBookingListShimmer extends StatelessWidget {
  final int itemCount;

  const UmrahBookingListShimmer({super.key, this.itemCount = 4});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      itemCount: itemCount,
      separatorBuilder: (context, index) => SizedBox(height: 14.h),
      itemBuilder: (context, index) {
        return Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Shimmer.fromColors(
            baseColor: Colors.grey.shade200,
            highlightColor: Colors.grey.shade100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Shimmer
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36.w,
                          height: 36.w,
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10.r)),
                        ),
                        SizedBox(width: 10.w),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(width: 80.w, height: 12.h, color: Colors.white),
                            SizedBox(height: 6.h),
                            Container(width: 110.w, height: 14.h, color: Colors.white),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      width: 70.w,
                      height: 24.h,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12.r)),
                    ),
                  ],
                ),
                SizedBox(height: 14.h),
                Container(height: 1, color: Colors.white),
                SizedBox(height: 14.h),

                // Details Shimmer
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(width: 60.w, height: 10.h, color: Colors.white),
                          SizedBox(height: 6.h),
                          Container(width: 100.w, height: 13.h, color: Colors.white),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(width: 60.w, height: 10.h, color: Colors.white),
                          SizedBox(height: 6.h),
                          Container(width: 90.w, height: 13.h, color: Colors.white),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 14.h),
                Container(height: 1, color: Colors.white),
                SizedBox(height: 12.h),

                // Footer Shimmer
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(width: 70.w, height: 10.h, color: Colors.white),
                        SizedBox(height: 6.h),
                        Container(width: 110.w, height: 16.h, color: Colors.white),
                      ],
                    ),
                    Container(
                      width: 90.w,
                      height: 32.h,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8.r)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
