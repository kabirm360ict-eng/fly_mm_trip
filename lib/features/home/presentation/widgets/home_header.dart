import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constant/app_images.dart';
import 'home_service_tabs.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final double bannerHeight = 245.h;
    final double buttonBoxSize = 44.w;
    final double halfBox = buttonBoxSize / 2;

    return SizedBox(
      width: double.infinity,
      // Total height: banner + bottom half of button box + label height + padding
      height: bannerHeight + halfBox + 22.h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 1. Hero Background Image Banner
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: bannerHeight,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                image: DecorationImage(image: AssetImage(AppImages.headerBg), fit: BoxFit.cover, alignment: Alignment(0.0, -0.2)),
              ),
              child: Stack(
                children: [
                  // Soft white gradient fade at bottom edge of banner
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 38.h,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.white.withValues(alpha: 0.0), Colors.white.withValues(alpha: 0.65), Colors.white],
                          stops: const [0.0, 0.65, 1.0],
                        ),
                      ),
                    ),
                  ),

                  // Header Texts Overlay (Logo, Title, Subtitle, Red line)
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(18.w, 4.h, 18.w, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 4.h),

                          // Brand Logo
                          Image.asset(
                            AppImages.headerLogo,
                            height: 30.h,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) => Image.asset(AppImages.logo, height: 30.h, fit: BoxFit.contain),
                          ),

                          SizedBox(height: 26.h),

                          // Title: "Explore the World"
                          Text(
                            "Explore\nthe World",
                            style: GoogleFonts.montserrat(
                              color: const Color(0xFF0F172A),
                              fontSize: 22.sp,
                              fontWeight: FontWeight.w800,
                              height: 1.12,
                              letterSpacing: -0.4,
                            ),
                          ),

                          SizedBox(height: 4.h),

                          // Subtitle: "Your Trusted Travel Partner"
                          Text(
                            "Your Trusted Travel Partner",
                            style: GoogleFonts.montserrat(
                              color: const Color(0xFF1E293B),
                              fontSize: 10.5.sp,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.2,
                            ),
                          ),

                          SizedBox(height: 4.h),

                          // Red Accent Pill Line
                          // Container(
                          //   width: 30.w,
                          //   height: 3.h,
                          //   decoration: BoxDecoration(color: const Color(0xFFE52020), borderRadius: BorderRadius.circular(2.r)),
                          // ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. Service Tabs sitting EXACTLY HALFWAY across the boundary!
          // Top half on banner, bottom half + text on white page content
          Positioned(top: bannerHeight - halfBox, left: 18.w, right: 18.w, child: const HomeServiceTabs()),
        ],
      ),
    );
  }
}
