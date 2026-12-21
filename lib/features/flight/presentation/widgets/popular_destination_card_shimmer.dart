import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

class PopularDestinationCardShimmer extends StatelessWidget {
  final double? width;
  final double? height;

  const PopularDestinationCardShimmer({super.key, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, spreadRadius: 1, offset: const Offset(0, 4))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Stack(
            children: [
              // Background box
              Container(width: double.infinity, height: double.infinity, color: Colors.white),

              // Bottom card content placeholder
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Title shimmer line
                      Container(
                        width: 130.w,
                        height: 16.h,
                        decoration: BoxDecoration(color: Colors.grey.shade400, borderRadius: BorderRadius.circular(4.r)),
                      ),
                      SizedBox(height: 8.h),
                      // Details shimmer line
                      Container(
                        width: 90.w,
                        height: 11.h,
                        decoration: BoxDecoration(color: Colors.grey.shade400, borderRadius: BorderRadius.circular(4.r)),
                      ),
                      SizedBox(height: 14.h),
                      // "Starts from" label shimmer
                      Container(
                        width: 50.w,
                        height: 9.h,
                        decoration: BoxDecoration(color: Colors.grey.shade400, borderRadius: BorderRadius.circular(3.r)),
                      ),
                      SizedBox(height: 4.h),
                      // Price amount shimmer
                      Container(
                        width: 80.w,
                        height: 14.h,
                        decoration: BoxDecoration(color: Colors.grey.shade400, borderRadius: BorderRadius.circular(4.r)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
