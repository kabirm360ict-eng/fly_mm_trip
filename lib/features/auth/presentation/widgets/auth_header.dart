import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';

/// Premium dark-navy hero banner used with a rounded-top white sheet
/// across the authentication flow (no wavy curves).
/// Uses [BoxConstraints.minHeight] instead of a fixed height so large
/// SafeArea insets (Dynamic Island/notch) or text scaling never overflow.
class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback? onBack;
  final bool showBackButton;
  final double height;

  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.onBack,
    this.showBackButton = true,
    this.height = 250,
  });

  @override
  Widget build(BuildContext context) {
    final canPop = showBackButton && Navigator.canPop(context);

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: height.h),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.heroDarkStart, AppColors.heroDarkEnd],
        ),
      ),
      child: Stack(
        children: [
          // Subtle world map atmospheric texture
          Positioned.fill(
            child: Opacity(
              opacity: 0.12,
              child: Image.asset(
                AppImages.bg,
                fit: BoxFit.cover,
              ),
            ),
          ),

          // Smooth ambient crimson glow (radial gradient, no hard circle edge)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.95, -0.9),
                  radius: 1.05,
                  colors: [
                    AppColors.seed.withValues(alpha: 0.28),
                    AppColors.seed.withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.45, 1.0],
                ),
              ),
            ),
          ),

          // Content sized naturally so it never overflows under large insets
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 42.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Top row with optional back button
                  SizedBox(
                    height: 36.w,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: canPop
                          ? Material(
                              color: AppColors.surface.withValues(alpha: 0.14),
                              shape: CircleBorder(
                                side: BorderSide(
                                  color: AppColors.surface.withValues(alpha: 0.24),
                                  width: 1.0,
                                ),
                              ),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: onBack ?? () => Navigator.pop(context),
                                child: SizedBox(
                                  width: 36.w,
                                  height: 36.w,
                                  child: Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    color: AppColors.surface,
                                    size: 15.sp,
                                  ),
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),

                  SizedBox(height: 10.h),

                  // Crisp Brand Logo Pill
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.96),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Image.asset(
                      AppImages.appLogo,
                      height: 22.h,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Image.asset(
                        AppImages.appLogo,
                        height: 22.h,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),

                  SizedBox(height: 12.h),

                  // Title
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.montserrat(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.surface,
                      letterSpacing: -0.4,
                      height: 1.15,
                    ),
                  ),

                  SizedBox(height: 6.h),

                  // Subtitle
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14.w),
                    child: Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.montserrat(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w400,
                        color: AppColors.surface.withValues(alpha: 0.80),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
