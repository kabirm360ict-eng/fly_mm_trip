import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../core/constant/app_colors.dart';

class HomeWhyChooseUsSection extends StatelessWidget {
  const HomeWhyChooseUsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final features = [
      _WhyChooseItem(
        title: "24/7 Support",
        subtitle: "Help whenever you need it",
        icon: HugeIcons.strokeRoundedCustomerSupport,
        iconColor: AppColors.heroDarkEnd,
        iconBgColor: AppColors.scaffoldBg,
      ),
      _WhyChooseItem(
        title: "Best Price",
        subtitle: "Great value on every booking",
        icon: HugeIcons.strokeRoundedCoins01,
        iconColor: AppColors.seed,
        iconBgColor: AppColors.seedLight,
      ),
      _WhyChooseItem(
        title: "Secure Payment",
        subtitle: "Safe & protected transactions",
        icon: HugeIcons.strokeRoundedSecurityCheck,
        iconColor: AppColors.success,
        iconBgColor: AppColors.success.withValues(alpha: 0.10),
      ),
      _WhyChooseItem(
        title: "Trusted Agency",
        subtitle: "Travel with complete confidence",
        icon: HugeIcons.strokeRoundedCheckmarkBadge01,
        iconColor: AppColors.seed,
        iconBgColor: AppColors.seedLight,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header matching other home sections
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Why Choose Us",
                style: GoogleFonts.montserrat(
                  color: AppColors.textPrimary,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                "Everything you need for a worry-free journey",
                style: GoogleFonts.montserrat(color: AppColors.textSecondary, fontSize: 11.sp, fontWeight: FontWeight.w400),
              ),
            ],
          ),
        ),

        SizedBox(height: 14.h),

        // Main Feature Card
        Container(
          margin: EdgeInsets.symmetric(horizontal: 20.w),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Wide screen / desktop / tablet: 4 columns in 1 row with vertical dividers
              if (constraints.maxWidth > 560) {
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _buildFeatureCell(features[0], EdgeInsets.all(18.w))),
                      Container(width: 1, color: AppColors.borderLight),
                      Expanded(child: _buildFeatureCell(features[1], EdgeInsets.all(18.w))),
                      Container(width: 1, color: AppColors.borderLight),
                      Expanded(child: _buildFeatureCell(features[2], EdgeInsets.all(18.w))),
                      Container(width: 1, color: AppColors.borderLight),
                      Expanded(child: _buildFeatureCell(features[3], EdgeInsets.all(18.w))),
                    ],
                  ),
                );
              }

              // Mobile screens: clean, balanced 2x2 grid with quadrant dividers
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _buildFeatureCell(features[0], EdgeInsets.fromLTRB(16.w, 18.h, 14.w, 16.h))),
                        Container(width: 1, color: AppColors.borderLight),
                        Expanded(child: _buildFeatureCell(features[1], EdgeInsets.fromLTRB(14.w, 18.h, 16.w, 16.h))),
                      ],
                    ),
                  ),
                  Container(height: 1, color: AppColors.borderLight),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _buildFeatureCell(features[2], EdgeInsets.fromLTRB(16.w, 16.h, 14.w, 18.h))),
                        Container(width: 1, color: AppColors.borderLight),
                        Expanded(child: _buildFeatureCell(features[3], EdgeInsets.fromLTRB(14.w, 16.h, 16.w, 18.h))),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),

        SizedBox(height: 24.h),
      ],
    );
  }

  Widget _buildFeatureCell(_WhyChooseItem item, EdgeInsets padding) {
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Rounded icon container badge
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(color: item.iconBgColor, borderRadius: BorderRadius.circular(12.r)),
            alignment: Alignment.center,
            child: HugeIcon(icon: item.icon, color: item.iconColor, size: 20.sp),
          ),
          SizedBox(height: 12.h),
          // Title
          Text(
            item.title,
            style: GoogleFonts.montserrat(color: AppColors.textPrimary, fontSize: 13.sp, fontWeight: FontWeight.w700, letterSpacing: -0.2),
          ),
          SizedBox(height: 4.h),
          // Subtitle
          Text(
            item.subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.montserrat(color: AppColors.textSecondary, fontSize: 10.5.sp, fontWeight: FontWeight.w400, height: 1.35),
          ),
        ],
      ),
    );
  }
}

class _WhyChooseItem {
  final String title;
  final String subtitle;
  final List<List<dynamic>> icon;
  final Color iconColor;
  final Color iconBgColor;

  const _WhyChooseItem({required this.title, required this.subtitle, required this.icon, required this.iconColor, required this.iconBgColor});
}
