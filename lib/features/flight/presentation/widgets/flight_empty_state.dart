import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constant/app_colors.dart';

class FlightEmptyState extends StatelessWidget {
  final bool isFiltered;
  final String? routeText;
  final VoidCallback? onResetFilters;
  final VoidCallback? onRetry;
  final VoidCallback? onModifySearch;

  const FlightEmptyState({super.key, required this.isFiltered, this.routeText, this.onResetFilters, this.onRetry, this.onModifySearch});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Glowing Stacked Icon Container
            Container(
              width: 105.w,
              height: 105.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [AppColors.seed.withValues(alpha: 0.15), AppColors.seedLight.withValues(alpha: 0.5), Colors.white],
                  stops: const [0.2, 0.7, 1.0],
                ),
                boxShadow: [
                  BoxShadow(color: AppColors.seed.withValues(alpha: 0.08), blurRadius: 24, spreadRadius: 4, offset: const Offset(0, 8)),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    top: 20.h,
                    right: 20.w,
                    child: Container(
                      width: 10.w,
                      height: 10.w,
                      decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.3), shape: BoxShape.circle),
                    ),
                  ),
                  Positioned(
                    bottom: 22.h,
                    left: 18.w,
                    child: Container(
                      width: 7.w,
                      height: 7.w,
                      decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.4), shape: BoxShape.circle),
                    ),
                  ),
                  Container(
                    width: 68.w,
                    height: 68.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: Icon(
                      isFiltered ? Icons.filter_alt_off_rounded : Icons.flight_takeoff_rounded,
                      size: 34.sp,
                      color: AppColors.seed,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),

            // Route Badge (if search empty)
            // if (routeText != null && routeText!.isNotEmpty && !isFiltered) ...[
            //   Container(
            //     padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
            //     decoration: BoxDecoration(
            //       color: AppColors.seed.withValues(alpha: 0.08),
            //       borderRadius: BorderRadius.circular(20.r),
            //       border: Border.all(color: AppColors.seed.withValues(alpha: 0.2)),
            //     ),
            //     child: Row(
            //       mainAxisSize: MainAxisSize.min,
            //       children: [
            //         Icon(Icons.flight, size: 14.sp, color: AppColors.seed),
            //         SizedBox(width: 6.w),
            //         Text(
            //           routeText!,
            //           style: TextStyle(color: AppColors.seed, fontSize: 12.sp, fontWeight: FontWeight.w600, letterSpacing: 0.5),
            //         ),
            //       ],
            //     ),
            //   ),
            //   SizedBox(height: 12.h),
            // ],

            // Main Title
            Text(
              isFiltered ? 'No Flights Match Filters' : 'No Flights Found',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textPrimary, fontSize: 19.sp, fontWeight: FontWeight.bold, letterSpacing: -0.2),
            ),
            SizedBox(height: 8.h),

            // Subtitle Description
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                isFiltered
                    ? 'We couldn\'t find any flights matching your active filters. Try resetting or adjusting your filter criteria.'
                    : 'We couldn\'t find any available flights for your selected route and date. Please try searching with different dates or routes.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13.sp, height: 1.45, fontWeight: FontWeight.w400),
              ),
            ),
            SizedBox(height: 24.h),

            // Action Buttons
            if (isFiltered) ...[
              ElevatedButton.icon(
                onPressed: onResetFilters,
                icon: const Icon(Icons.tune_rounded, size: 18),
                label: const Text('Reset All Filters'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.seed,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                  textStyle: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
                ),
              ),
            ] else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (onRetry != null)
                    OutlinedButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Retry'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.seed,
                        side: const BorderSide(color: AppColors.seed, width: 1.2),
                        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 11.h),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                        textStyle: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w600),
                      ),
                    ),
                  if (onRetry != null && onModifySearch != null) SizedBox(width: 12.w),
                  if (onModifySearch != null)
                    ElevatedButton.icon(
                      onPressed: onModifySearch,
                      icon: const Icon(Icons.edit_calendar_outlined, size: 18),
                      label: const Text('Modify Search'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.seed,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 11.h),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                        textStyle: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w600),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
