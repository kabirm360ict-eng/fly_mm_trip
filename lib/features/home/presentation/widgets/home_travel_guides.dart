import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';

class HomeTravelGuidesSection extends StatelessWidget {
  const HomeTravelGuidesSection({super.key});

  static final List<_TravelGuide> _guides = [
    _TravelGuide(title: 'China Visa Bangladesh:\nA Complete Guide', date: 'Mar 12, 2026', assetPath: AppImages.guideChina),
    _TravelGuide(title: 'ভারতের ভিসা: সম্পূর্ণ\nগাইড ও আবশ্যক প্রক্রিয়া', date: 'Mar 10, 2026', assetPath: AppImages.guideIndia),
    _TravelGuide(title: 'সুন্দরবন ভ্রমণ: যা যা\nদেখবেন', date: 'Mar 08, 2026', assetPath: AppImages.guideSundarban),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Row
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 18.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Latest Travel Guides & News",
                style: GoogleFonts.montserrat(color: const Color(0xFF0F172A), fontWeight: FontWeight.bold, letterSpacing: -0.3),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.blog);
                },
                behavior: HitTestBehavior.opaque,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "View All",
                      style: GoogleFonts.montserrat(color: const Color(0xFFE52020), fontSize: 10.sp, fontWeight: FontWeight.w800),
                    ),
                    SizedBox(width: 2.w),
                    Icon(Icons.chevron_right_rounded, color: const Color(0xFFE52020), size: 14.sp),
                  ],
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 10.h),

        // Horizontal Guide Cards List
        SizedBox(
          height: 130.h,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 18.w),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: _guides.length,
            separatorBuilder: (context, index) => SizedBox(width: 10.w),
            itemBuilder: (context, index) {
              final guide = _guides[index];
              return _buildGuideCard(context, guide);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildGuideCard(BuildContext context, _TravelGuide guide) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, AppRoutes.visaSearchFormPage);
      },
      child: Container(
        width: 140.w,
        height: 130.h,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 0.8),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Image
            SizedBox(
              height: 66.h,
              width: double.infinity,
              child: Image.asset(guide.assetPath, fit: BoxFit.cover),
            ),

            // Text Area
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(8.w, 5.h, 8.w, 5.h),
                child: Text(
                  guide.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.montserrat(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                    height: 1.2,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: EdgeInsets.only(right: 8.w, bottom: 6.h),
                child: Text(
                  "Read More →",
                  style: GoogleFonts.montserrat(fontSize: 9.sp, color: AppColors.seed, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TravelGuide {
  final String title;
  final String date;
  final String assetPath;

  _TravelGuide({required this.title, required this.date, required this.assetPath});
}
