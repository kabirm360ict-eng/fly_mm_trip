import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../app/routes/app_routes.dart';

class HomeOptionsList extends StatelessWidget {
  const HomeOptionsList({super.key});

  @override
  Widget build(BuildContext context) {
    final options = [
      {
        'icon': HugeIcons.strokeRoundedAirplane01,
        'label': 'Flights',
        'subtitle': 'Find best deals',
        'onTap': () => Navigator.pushNamed(context, AppRoutes.flightSearchFormPage),
      },
      {
        'icon': HugeIcons.strokeRoundedBuilding03,
        'label': 'Hotels',
        'subtitle': 'Book your stay',
        'onTap': () => Navigator.pushNamed(context, AppRoutes.hotelSearchFormPage),
      },
      {
        'icon': HugeIcons.strokeRoundedUmbrella,
        'label': 'Holidays',
        'subtitle': 'Plan your trip',
        'onTap': () => Navigator.pushNamed(context, AppRoutes.holidaySearchFormPage),
      },

      {
        'icon': HugeIcons.strokeRoundedPassport,
        'label': 'Visa',
        'subtitle': 'Apply for visa',
        'onTap': () => Navigator.pushNamed(context, AppRoutes.visaSearchFormPage),
      },
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        children: options.map((option) {
          return GestureDetector(
            onTap: option['onTap'] as void Function()?,
            child: Container(
              margin: EdgeInsets.only(bottom: 10.h),
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: AppColors.seedLight,
                borderRadius: BorderRadius.circular(40.r),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: Row(
                children: [
                  // Left Icon in White Circle
                  Container(
                    width: 45.w,
                    height: 45.w,
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: HugeIcon(icon: option['icon'] as List<List<dynamic>>, color: Colors.black87),
                  ),
                  SizedBox(width: 12.w),

                  // Titles
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          option['label'] as String,
                          style: TextStyle(color: Colors.black87, fontSize: 15.sp, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          option['subtitle'] as String,
                          style: TextStyle(color: Colors.black54, fontSize: 11.sp, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),

                  // Right Chevron in White Circle
                  Container(
                    width: 35.w,
                    height: 35.w,
                    margin: EdgeInsets.only(right: 4.w),
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: const HugeIcon(icon: HugeIcons.strokeRoundedArrowRight01, color: Colors.black87),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
