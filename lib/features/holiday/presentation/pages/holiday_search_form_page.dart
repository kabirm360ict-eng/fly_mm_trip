import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../bloc/holiday_bloc.dart';
import '../widgets/holiday_country_bottom_sheet.dart';

class HolidaySearchFormPage extends StatefulWidget {
  const HolidaySearchFormPage({super.key});

  @override
  State<HolidaySearchFormPage> createState() => _HolidaySearchFormPageState();
}

class _HolidaySearchFormPageState extends State<HolidaySearchFormPage> {
  final ValueNotifier<String> destinationName = ValueNotifier("All Destinations");
  final ValueNotifier<dynamic> destinationId = ValueNotifier(null);

  @override
  void dispose() {
    destinationName.dispose();
    destinationId.dispose();
    super.dispose();
  }

  void _performSearch() {
    HapticFeedback.lightImpact();
    final Map<String, dynamic> queryParams = {};
    if (destinationName.value != "All Destinations" && destinationId.value != null) {
      queryParams['country_id'] = destinationId.value;
    }

    context.read<HolidayBloc>().add(
      GetTourPackageListEvent(queryParams: queryParams.isNotEmpty ? queryParams : null),
    );
    Navigator.pushNamed(
      context,
      AppRoutes.holidaySearchListPage,
      arguments: {
        'destinationName': destinationName.value,
        'destinationId': destinationId.value,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.only(bottom: 48.h),
          child: Stack(
            children: [
              // Unified Deep Navy Curved Hero Band (matches Search Flights & Visa Services)
              Container(
                width: double.infinity,
                height: 230.h,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.heroDarkStart, AppColors.heroDarkEnd],
                  ),
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(30.r)),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Opacity(
                        opacity: 0.11,
                        child: Image.asset(AppImages.bg, fit: BoxFit.cover),
                      ),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: const Alignment(0.95, -0.9),
                            radius: 1.1,
                            colors: [
                              AppColors.seed.withValues(alpha: 0.28),
                              AppColors.seed.withValues(alpha: 0.06),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.45, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Foreground Content
              SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTopBar(),
                    SizedBox(height: 18.h),
                    _buildSearchForm(),
                    SizedBox(height: 22.h),
                    _buildHighlightsSection(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    final canPop = Navigator.canPop(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
      child: Row(
        children: [
          if (canPop)
            Material(
              color: AppColors.surface.withValues(alpha: 0.14),
              shape: CircleBorder(
                side: BorderSide(color: AppColors.surface.withValues(alpha: 0.24), width: 1.0),
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.pop(context),
                child: SizedBox(
                  width: 38.w,
                  height: 38.w,
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: AppColors.surface,
                    size: 16.sp,
                  ),
                ),
              ),
            )
          else
            SizedBox(width: 38.w),
          Expanded(
            child: Text(
              'Tour Packages',
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.surface,
                letterSpacing: -0.2,
              ),
            ),
          ),
          SizedBox(width: 38.w),
        ],
      ),
    );
  }

  Widget _buildSearchForm() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.65), width: 1.0),
          boxShadow: [
            BoxShadow(
              color: AppColors.heroDarkStart.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildDestinationField(),
            SizedBox(height: 18.h),
            SizedBox(
              height: 50.h,
              child: ElevatedButton.icon(
                onPressed: _performSearch,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.seed,
                  foregroundColor: AppColors.surface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
                  elevation: 0,
                ),
                icon: Icon(Icons.search_rounded, size: 20.sp),
                label: Text(
                  'Search Packages',
                  style: GoogleFonts.montserrat(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDestinationField() {
    return Material(
      color: AppColors.scaffoldBg,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: () {
          HapticFeedback.selectionClick();
          HolidayCountryBottomSheet.show(
            context,
            onSelect: (countryName, countryId) {
              destinationName.value = countryName;
              destinationId.value = countryId;
            },
          );
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.85)),
          ),
          child: Row(
            children: [
              Container(
                width: 38.w,
                height: 38.w,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Center(
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedLocation01,
                    color: AppColors.seed,
                    size: 19.sp,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DESTINATION',
                      style: GoogleFonts.montserrat(
                        color: AppColors.textSecondary,
                        fontSize: 9.5.sp,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    ValueListenableBuilder<String>(
                      valueListenable: destinationName,
                      builder: (context, destination, _) {
                        return Text(
                          destination,
                          style: GoogleFonts.montserrat(
                            color: AppColors.textPrimary,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        );
                      },
                    ),
                  ],
                ),
              ),
              Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary, size: 22.sp),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHighlightsSection() {
    const items = [
      (Icons.workspace_premium_outlined, 'Curated Packages', 'Handpicked stays, transfers & sightseeing'),
      (Icons.local_offer_outlined, 'Best Price', 'Transparent pricing with no hidden fees'),
      (Icons.check_circle_outline_rounded, 'Hassle-Free Booking', 'Instant confirmation & dedicated support'),
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        children: [
          Text(
            'Explore Holiday Packages',
            style: GoogleFonts.montserrat(
              fontSize: 15.5.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: -0.2,
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            'Your journey, our promise',
            style: GoogleFonts.montserrat(
              fontSize: 12.sp,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 14.h),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(color: AppColors.border.withValues(alpha: 0.75)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.textPrimary.withValues(alpha: 0.025),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: List.generate(items.length, (index) {
                final item = items[index];
                final isLast = index == items.length - 1;
                return Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
                      child: Row(
                        children: [
                          Container(
                            width: 36.w,
                            height: 36.w,
                            decoration: BoxDecoration(
                              color: AppColors.seedLightest,
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: Icon(item.$1, color: AppColors.seed, size: 18.sp),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.$2,
                                  style: GoogleFonts.montserrat(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                SizedBox(height: 1.h),
                                Text(
                                  item.$3,
                                  style: GoogleFonts.montserrat(
                                    fontSize: 11.5.sp,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!isLast) Divider(height: 1, indent: 62.w, endIndent: 14.w, color: AppColors.borderLight),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
