import 'package:fly_mm_trip/core/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import '../../../../app/routes/app_routes.dart';
import '../bloc/umrah_bloc.dart';
import '../widgets/umrah_package_card.dart';
import '../widgets/umrah_package_card_shimmer.dart';

class UmrahPage extends StatefulWidget {
  const UmrahPage({super.key});

  @override
  State<UmrahPage> createState() => _UmrahPageState();
}

class _UmrahPageState extends State<UmrahPage> {
  @override
  void initState() {
    super.initState();
    context.read<UmrahBloc>().add(const SearchUmrahPackageEvent());
  }

  Future<void> _onRefresh() async {
    context.read<UmrahBloc>().add(const SearchUmrahPackageEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'Umrah Packages', isDarkTheme: true, backgroundColor: AppColors.seed),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.seed, AppColors.seedLightest, Colors.white],
            stops: const [0.0, 0.4, 0.7],
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _onRefresh,
            color: AppColors.seed,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(bottom: 100.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 12.h),

                  // Highlights / Chips Section
                  _buildChips(),

                  SizedBox(height: 20.h),

                  // Direct Umrah Packages Section (No search form/card)
                  _buildUmrahPackageResults(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChips() {
    final chips = ["Visa Included", "Makkah & Madinah Hotels", "Direct Flights", "Ziyarah Support"];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Wrap(
        spacing: 8.w,
        runSpacing: 8.h,
        children: chips.map((label) {
          return Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 4, offset: const Offset(0, 2))],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_rounded, color: AppColors.seed, size: 14.sp),
                SizedBox(width: 5.w),
                Text(
                  label,
                  style: TextStyle(color: Colors.grey.shade800, fontSize: 11.sp, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildUmrahPackageResults() {
    return BlocBuilder<UmrahBloc, UmrahState>(
      buildWhen: (previous, current) =>
          current is UmrahPackageLoadingState || current is UmrahPackageSuccessState || current is UmrahPackageFailureState,
      builder: (context, state) {
        if (state is UmrahPackageLoadingState) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 4,
              itemBuilder: (context, index) => const UmrahPackageCardShimmer(),
            ),
          );
        } else if (state is UmrahPackageFailureState) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 30.h),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.error_outline_rounded, color: Colors.red.shade400, size: 48.sp),
                  SizedBox(height: 10.h),
                  Text(
                    state.message,
                    style: TextStyle(color: Colors.red.shade700, fontSize: 13.sp),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12.h),
                  ElevatedButton(
                    onPressed: _onRefresh,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.seed,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                    ),
                    child: Text(
                      "Retry",
                      style: TextStyle(color: Colors.white, fontSize: 12.sp),
                    ),
                  ),
                ],
              ),
            ),
          );
        } else if (state is UmrahPackageSuccessState) {
          final packages = state.umrahPackageEntities.data ?? [];
          if (packages.isEmpty) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 50.h),
              child: Center(
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.1), shape: BoxShape.circle),
                      child: HugeIcon(icon: HugeIcons.strokeRoundedAlAqsaMosque, color: AppColors.seed, size: 48.sp),
                    ),
                    SizedBox(height: 14.h),
                    Text(
                      'No Umrah packages available at the moment.',
                      style: TextStyle(color: Colors.grey.shade700, fontSize: 15.sp, fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'Please check back later or contact support.',
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 12.sp),
                    ),
                  ],
                ),
              ),
            );
          }

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Available Umrah Packages",
                      style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black87, letterSpacing: -0.3),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12.r)),
                      child: Text(
                        "${packages.length} Package${packages.length > 1 ? 's' : ''}",
                        style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: AppColors.seed),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 14.h),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: packages.length,
                  itemBuilder: (context, index) {
                    final item = packages[index];
                    return UmrahPackageCard(
                      package: item,
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.umrahPackageDetailsPage, arguments: item.slug?.toString() ?? item.id?.toString());
                      },
                    );
                  },
                ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
