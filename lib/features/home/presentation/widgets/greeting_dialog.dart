import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';

class GreetingDialog extends StatelessWidget {
  const GreetingDialog({super.key});

  /// Displays the greeting dialog with a smooth scale and fade transition
  static Future<void> show(BuildContext context) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'GreetingDialog',
      barrierColor: Colors.black.withValues(alpha: 0.55),
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (ctx, anim1, anim2) => const GreetingDialog(),
      transitionBuilder: (ctx, anim1, anim2, child) {
        final curve = CurvedAnimation(parent: anim1, curve: Curves.easeOutBack);
        return ScaleTransition(
          scale: Tween<double>(begin: 0.88, end: 1.0).animate(curve),
          child: FadeTransition(
            opacity: CurvedAnimation(parent: anim1, curve: Curves.easeOut),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 26.w, vertical: 24.h),
      elevation: 0,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.16),
              blurRadius: 28,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24.r),
          child: Stack(
            children: [
              // Scrollable dialog body to guarantee no overflow on any screen size
              SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Top Illustration with landmarks, airplane & world arc
                    _buildTopIllustration(context),

                    // Content below the illustration
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Brand Logo (slightly elevated into the cloud area)
                          Transform.translate(
                            offset: Offset(0, -6.h),
                            child: Image.asset(
                              AppImages.appLogo,
                              height: 35.h,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) => Image.asset(
                                AppImages.appLogo,
                                height: 35.h,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),

                          SizedBox(height: 5.h),

                          // Heading: "Welcome to" & "Fly MM Trip"
                          RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Welcome to\n',
                                  style: GoogleFonts.montserrat(
                                    color: const Color(0xFF0F172A),
                                    fontSize: 18.5.sp,
                                    fontWeight: FontWeight.w800,
                                    height: 1.15,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                TextSpan(
                                  text: 'Fly MM Trip',
                                  style: GoogleFonts.montserrat(
                                    color: AppColors.seed,
                                    fontSize: 18.5.sp,
                                    fontWeight: FontWeight.w800,
                                    height: 1.15,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 5.h),

                          // Subtitle description
                          Text(
                            'Plan flights, hotels, visas and tours\nwith confidence.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.montserrat(
                              color: const Color(0xFF64748B),
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.w500,
                              height: 1.28,
                              letterSpacing: -0.1,
                            ),
                          ),

                          SizedBox(height: 8.h),

                          // Elegant Divider with red center dot
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 28.w,
                                height: 1.h,
                                color: const Color(0xFFE2E8F0),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 6.w),
                                child: Container(
                                  width: 3.5.w,
                                  height: 3.5.w,
                                  decoration: const BoxDecoration(
                                    color: AppColors.seed,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              Container(
                                width: 28.w,
                                height: 1.h,
                                color: const Color(0xFFE2E8F0),
                              ),
                            ],
                          ),

                          SizedBox(height: 6.h),

                          // Friendly tagline
                          Text(
                            "We're happy to have you here.",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.montserrat(
                              color: const Color(0xFF64748B),
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w500,
                              letterSpacing: -0.1,
                            ),
                          ),

                          SizedBox(height: 12.h),

                          // 5 Quick Service Icons
                          _buildServiceCategories(context),

                          SizedBox(height: 14.h),

                          // Get Started Button
                          _buildGetStartedButton(context),

                          SizedBox(height: 14.h),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Close Button (Top-Right)
              Positioned(
                top: 10.h,
                right: 10.w,
                child: _buildCloseButton(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopIllustration(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 155.h,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Greeting Illustration
          Image.asset(
            AppImages.greetingImage,
            fit: BoxFit.cover,
            alignment: const Alignment(0.0, -0.12),
          ),

          // Bottom soft cloud/white gradient fade to blend seamlessly into dialog body
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 28.h,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.0),
                    Colors.white.withValues(alpha: 0.65),
                    Colors.white,
                  ],
                  stops: const [0.0, 0.60, 1.0],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCloseButton(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.of(context).pop(),
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          width: 28.w,
          height: 28.w,
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A).withValues(alpha: 0.08),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Icon(
              Icons.close_rounded,
              size: 16.sp,
              color: const Color(0xFF334155),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildServiceCategories(BuildContext context) {
    final services = [
      _GreetingServiceItem(
        label: 'Flights',
        hugeIcon: HugeIcons.strokeRoundedAirplane01,
        color: const Color(0xFFE52020),
        onTap: () {
          Navigator.of(context).pop();
          Navigator.pushNamed(context, AppRoutes.flightSearchFormPage);
        },
      ),
      _GreetingServiceItem(
        label: 'Hotels',
        hugeIcon: HugeIcons.strokeRoundedBuilding03,
        color: const Color(0xFF2684FF),
        onTap: () {
          Navigator.of(context).pop();
          Navigator.pushNamed(context, AppRoutes.hotelSearchFormPage);
        },
      ),
      _GreetingServiceItem(
        label: 'Visa',
        hugeIcon: HugeIcons.strokeRoundedIdentityCard,
        color: const Color(0xFF00A86B),
        onTap: () {
          Navigator.of(context).pop();
          Navigator.pushNamed(context, AppRoutes.visaSearchFormPage);
        },
      ),
      _GreetingServiceItem(
        label: 'Tour',
        hugeIcon: HugeIcons.strokeRoundedTreePalm,
        color: const Color(0xFFFA7B1E),
        onTap: () {
          Navigator.of(context).pop();
          Navigator.pushNamed(context, AppRoutes.holidaySearchFormPage);
        },
      ),
      // _GreetingServiceItem(
      //   label: 'Umrah',
      //   hugeIcon: HugeIcons.strokeRoundedMosque01,
      //   color: const Color(0xFF9D26FF),
      //   onTap: () {
      //     Navigator.of(context).pop();
      //     Navigator.pushNamed(context, AppRoutes.umrahPage);
      //   },
      // ),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: services.map((item) => _buildServiceIcon(item)).toList(),
    );
  }

  Widget _buildServiceIcon(_GreetingServiceItem item) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: item.onTap,
            borderRadius: BorderRadius.circular(11.r),
            child: Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: item.color,
                borderRadius: BorderRadius.circular(11.r),
                boxShadow: [
                  BoxShadow(
                    color: item.color.withValues(alpha: 0.32),
                    blurRadius: 7,
                    offset: const Offset(0, 2.5),
                  ),
                ],
              ),
              child: Center(
                child: HugeIcon(
                  icon: item.hugeIcon,
                  color: Colors.white,
                  size: 18.sp,
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          item.label,
          style: GoogleFonts.montserrat(
            color: const Color(0xFF0F172A),
            fontSize: 9.5.sp,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }

  Widget _buildGetStartedButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 42.h,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF334B), AppColors.seed],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(21.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.seed.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 3.5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.of(context).pop(),
          borderRadius: BorderRadius.circular(21.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Get Started',
                style: GoogleFonts.montserrat(
                  color: Colors.white,
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
              SizedBox(width: 7.w),
              Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 16.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GreetingServiceItem {
  final String label;
  final List<List<dynamic>> hugeIcon;
  final Color color;
  final VoidCallback onTap;

  _GreetingServiceItem({
    required this.label,
    required this.hugeIcon,
    required this.color,
    required this.onTap,
  });
}
