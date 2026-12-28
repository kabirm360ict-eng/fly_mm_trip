import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../bloc/visa_bloc.dart';
import '../widgets/visa_country_bottom_sheet.dart';
import '../widgets/visa_travelers_bottom_sheet.dart';
import '../widgets/visa_type_bottom_sheet.dart';
import 'visa_list_page.dart';

class VisaSearchFormPage extends StatefulWidget {
  const VisaSearchFormPage({super.key});

  @override
  State<VisaSearchFormPage> createState() => _VisaSearchFormPageState();
}

class _VisaSearchFormPageState extends State<VisaSearchFormPage> {
  final ValueNotifier<String> destinationCountryName = ValueNotifier("All Country");
  final ValueNotifier<String?> destinationCountryId = ValueNotifier(null);
  final ValueNotifier<String> visaTypeName = ValueNotifier("");
  final ValueNotifier<String?> visaTypeId = ValueNotifier(null);
  final ValueNotifier<int> adultsCount = ValueNotifier(1);
  final ValueNotifier<int> childrenCount = ValueNotifier(0);
  final ValueNotifier<int> infantsCount = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    context.read<VisaBloc>().add(const GetVisaCountriesEvent(skip: 0, limit: 500));
  }

  @override
  void dispose() {
    destinationCountryName.dispose();
    destinationCountryId.dispose();
    visaTypeName.dispose();
    visaTypeId.dispose();
    adultsCount.dispose();
    childrenCount.dispose();
    infantsCount.dispose();
    super.dispose();
  }

  void _performSearch() {
    HapticFeedback.lightImpact();
    final String cId = (destinationCountryName.value == "All Country" || destinationCountryId.value == null)
        ? ''
        : (destinationCountryId.value ?? '');

    Navigator.pushNamed(
      context,
      AppRoutes.visaListPage,
      arguments: VisaListPageArgs(
        countryId: cId,
        visaType: visaTypeName.value,
        countryName: destinationCountryName.value.isEmpty ? "All Country" : destinationCountryName.value,
        adultsCount: adultsCount.value,
        childrenCount: childrenCount.value,
        infantsCount: infantsCount.value,
      ),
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
              // Unified Deep Navy Curved Hero Band (matches Search Flights)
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
                    _buildWhyChooseSection(),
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
              'Visa Services',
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
            _buildCountryField(),
            SizedBox(height: 12.h),
            _buildTypeField(),
            SizedBox(height: 12.h),
            _buildTravelersField(),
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
                  'Search Visa',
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

  Widget _buildCountryField() {
    return Material(
      color: AppColors.scaffoldBg,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: () {
          HapticFeedback.selectionClick();
          VisaCountryBottomSheet.show(
            context,
            onSelect: (name, id) {
              destinationCountryName.value = name;
              destinationCountryId.value = (name == "All Country" || id.isEmpty) ? null : id;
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
              ValueListenableBuilder<String>(
                valueListenable: destinationCountryName,
                builder: (context, name, _) {
                  final displayName = name.isEmpty ? "All Country" : name;
                  final isAllCountry = displayName == "All Country";
                  return Container(
                    width: 38.w,
                    height: 38.w,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Center(
                      child: HugeIcon(
                        icon: isAllCountry ? HugeIcons.strokeRoundedGlobe02 : HugeIcons.strokeRoundedLocation01,
                        color: AppColors.seed,
                        size: 19.sp,
                      ),
                    ),
                  );
                },
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DESTINATION COUNTRY',
                      style: GoogleFonts.montserrat(
                        color: AppColors.textSecondary,
                        fontSize: 9.5.sp,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    ValueListenableBuilder<String>(
                      valueListenable: destinationCountryName,
                      builder: (context, name, _) {
                        final displayName = name.isEmpty ? "All Country" : name;
                        return Text(
                          displayName,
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

  Widget _buildTypeField() {
    return Material(
      color: AppColors.scaffoldBg,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: () {
          HapticFeedback.selectionClick();
          VisaTypeBottomSheet.show(
            context,
            onSelect: (name, id) {
              visaTypeName.value = name;
              visaTypeId.value = id;
            },
          );
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border.withValues(alpha: 0.85)),
            borderRadius: BorderRadius.circular(14.r),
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
                  child: HugeIcon(icon: HugeIcons.strokeRoundedPassport, color: AppColors.seed, size: 19.sp),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'VISA TYPE',
                      style: GoogleFonts.montserrat(
                        color: AppColors.textSecondary,
                        fontSize: 9.5.sp,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    ValueListenableBuilder<String>(
                      valueListenable: visaTypeName,
                      builder: (context, type, _) {
                        return Text(
                          type.isEmpty ? "All Visa Types" : type,
                          style: GoogleFonts.montserrat(
                            color: type.isEmpty ? AppColors.textSecondary : AppColors.textPrimary,
                            fontSize: 14.sp,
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

  Widget _buildTravelersField() {
    return Material(
      color: AppColors.scaffoldBg,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: () {
          HapticFeedback.selectionClick();
          VisaTravelersBottomSheet.show(
            context,
            adultsCount: adultsCount,
            childrenCount: childrenCount,
            infantsCount: infantsCount,
          );
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border.withValues(alpha: 0.85)),
            borderRadius: BorderRadius.circular(14.r),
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
                  child: HugeIcon(icon: HugeIcons.strokeRoundedUserGroup, color: AppColors.seed, size: 19.sp),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TRAVELERS',
                      style: GoogleFonts.montserrat(
                        color: AppColors.textSecondary,
                        fontSize: 9.5.sp,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    AnimatedBuilder(
                      animation: Listenable.merge([adultsCount, childrenCount, infantsCount]),
                      builder: (context, _) {
                        final total = adultsCount.value + childrenCount.value + infantsCount.value;
                        return Text(
                          "$total ${total == 1 ? 'Traveler' : 'Travelers'}",
                          style: GoogleFonts.montserrat(
                            color: AppColors.textPrimary,
                            fontSize: 14.sp,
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

  Widget _buildWhyChooseSection() {
    const items = [
      (Icons.verified_rounded, 'Tourist & Business', 'All popular visa categories available'),
      (Icons.bolt_rounded, 'Fast Processing', 'Guided documentation & quick updates'),
      (Icons.shield_outlined, 'Secure Application', 'Your passport & personal data stay safe'),
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        children: [
          Text(
            'Simple Visa Processing',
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
