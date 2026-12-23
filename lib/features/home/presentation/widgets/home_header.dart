import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constant/app_colors.dart';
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
          // 1. Hero Background Image Banner with subtle Deep Navy overlay
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: bannerHeight,
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.heroDarkStart,
                image: DecorationImage(
                  image: AssetImage(AppImages.headerBg),
                  fit: BoxFit.cover,
                  alignment: Alignment(0.0, -0.2),
                ),
              ),
              child: Stack(
                children: [
                  // Deep Navy directional overlay: keeps status bar & left text crisp
                  // while letting the airplane wing shine through on the right
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.heroDarkStart.withValues(alpha: 0.78),
                            AppColors.heroDarkEnd.withValues(alpha: 0.42),
                            AppColors.heroDarkStart.withValues(alpha: 0.12),
                          ],
                          stops: const [0.0, 0.5, 1.0],
                        ),
                      ),
                    ),
                  ),

                  // Subtle crimson ambient glow at top-right matching Splash/Auth
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: const Alignment(0.95, -0.95),
                          radius: 0.95,
                          colors: [
                            AppColors.seed.withValues(alpha: 0.22),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Soft fade at bottom edge into page scaffold background
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 44.h,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.scaffoldBg.withValues(alpha: 0.0),
                            AppColors.scaffoldBg.withValues(alpha: 0.70),
                            AppColors.scaffoldBg,
                          ],
                          stops: const [0.0, 0.65, 1.0],
                        ),
                      ),
                    ),
                  ),

                  // Header Texts Overlay (Logo Pill, Title, Subtitle, Crimson bar)
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(18.w, 6.h, 18.w, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Crisp white badge matching AuthHeader logo treatment
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                            decoration: BoxDecoration(
                              color: AppColors.surface.withValues(alpha: 0.95),
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: Image.asset(
                              AppImages.headerLogo,
                              height: 22.h,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) => Image.asset(
                                AppImages.logo,
                                height: 22.h,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),

                          SizedBox(height: 24.h),

                          // Title: "Explore the World"
                          Text(
                            'Explore\nthe World',
                            style: GoogleFonts.montserrat(
                              color: AppColors.surface,
                              fontSize: 23.sp,
                              fontWeight: FontWeight.w800,
                              height: 1.12,
                              letterSpacing: -0.4,
                            ),
                          ),

                          SizedBox(height: 5.h),

                          // Subtitle: "Your Trusted Travel Partner"
                          Text(
                            'Your Trusted Travel Partner',
                            style: GoogleFonts.montserrat(
                              color: AppColors.surface.withValues(alpha: 0.85),
                              fontSize: 10.5.sp,
                              fontWeight: FontWeight.w500,
                              letterSpacing: -0.1,
                            ),
                          ),

                          SizedBox(height: 8.h),

                          // Minimal crimson brand accent bar
                          Container(
                            width: 28.w,
                            height: 3.h,
                            decoration: BoxDecoration(
                              color: AppColors.seed,
                              borderRadius: BorderRadius.circular(2.r),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. Service Tabs sitting EXACTLY HALFWAY across the boundary
          Positioned(
            top: bannerHeight - halfBox,
            left: 18.w,
            right: 18.w,
            child: const HomeServiceTabs(),
          ),
        ],
      ),
    );
  }
}
