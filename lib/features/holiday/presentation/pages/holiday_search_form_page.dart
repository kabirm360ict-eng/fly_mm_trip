import 'package:fly_mm_trip/core/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/utilities/ticket_painter.dart';
import '../bloc/holiday_bloc.dart';
import '../widgets/holiday_country_bottom_sheet.dart';
import '../widgets/holiday_package_card.dart';
import '../widgets/holiday_package_card_shimmer.dart';

class HolidaySearchFormPage extends StatefulWidget {
  const HolidaySearchFormPage({super.key});

  @override
  State<HolidaySearchFormPage> createState() => _HolidaySearchFormPageState();
}

class _HolidaySearchFormPageState extends State<HolidaySearchFormPage> {
  final ValueNotifier<String> destinationName = ValueNotifier("All Destinations");
  final ValueNotifier<dynamic> destinationId = ValueNotifier(null);

  @override
  void initState() {
    super.initState();
    context.read<HolidayBloc>().add(const GetTourPackageListEvent());
  }

  @override
  void dispose() {
    destinationName.dispose();
    destinationId.dispose();
    super.dispose();
  }

  void _performSearch() {
    final Map<String, dynamic> queryParams = {};
    if (destinationName.value != "All Destinations" && destinationName.value.isNotEmpty) {
      queryParams['country_name'] = destinationName.value;
    }

    context.read<HolidayBloc>().add(GetTourPackageListEvent(queryParams: queryParams.isNotEmpty ? queryParams : null));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'Tour Packages', backgroundColor: AppColors.seed, isDarkTheme: true),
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
          child: SingleChildScrollView(
            padding: EdgeInsets.only(bottom: 100.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 12.h),

                // Search Form (Ticket Style)
                _buildSearchForm(),

                SizedBox(height: 20.h),

                // Highlights / Chips Section
                _buildChips(),

                SizedBox(height: 24.h),

                // Tour Packages List Section
                _buildTourPackageResults(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchForm() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: CustomPaint(
        painter: TicketPainter(),
        child: Container(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDestinationField(),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                child: Divider(color: Colors.grey.shade200, height: 1),
              ),
              ElevatedButton(
                onPressed: _performSearch,
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 44.h),
                  backgroundColor: AppColors.seed,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search_rounded, color: Colors.white, size: 18.sp),
                    SizedBox(width: 8.w),
                    Text(
                      "Search Packages",
                      style: TextStyle(color: Colors.white, fontSize: 15.sp, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDestinationField() {
    return GestureDetector(
      onTap: () {
        HolidayCountryBottomSheet.show(
          context,
          onSelect: (countryName, countryId) {
            destinationName.value = countryName;
            destinationId.value = countryId;
          },
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Destination",
            style: TextStyle(color: Colors.grey, fontSize: 12.sp),
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: HugeIcon(icon: HugeIcons.strokeRoundedLocation01, color: AppColors.seed, size: 20.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: ValueListenableBuilder<String>(
                  valueListenable: destinationName,
                  builder: (context, destination, _) {
                    return Text(
                      destination,
                      style: TextStyle(color: Colors.black87, fontSize: 16.sp, fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    );
                  },
                ),
              ),
              Icon(Icons.unfold_more_rounded, color: Colors.grey.shade500, size: 20.sp),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChips() {
    final chips = ["Curated packages", "Best price", "Hassle free booking"];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Wrap(
        spacing: 10.w,
        runSpacing: 10.h,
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
                SizedBox(width: 6.w),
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

  Widget _buildTourPackageResults() {
    return BlocBuilder<HolidayBloc, HolidayState>(
      buildWhen: (previous, current) =>
          current is TourPackageListLoadingState || current is TourPackageListSuccessState || current is TourPackageListFailureState,
      builder: (context, state) {
        if (state is TourPackageListLoadingState) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 3,
              itemBuilder: (context, index) => const HolidayPackageCardShimmer(),
            ),
          );
        } else if (state is TourPackageListFailureState) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
            child: Center(
              child: Column(
                children: [
                  Text(
                    state.message,
                    style: TextStyle(color: Colors.red, fontSize: 13.sp),
                  ),
                  SizedBox(height: 8.h),
                  ElevatedButton(
                    onPressed: _performSearch,
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.seed),
                    child: Text(
                      "Retry",
                      style: TextStyle(color: Colors.white, fontSize: 12.sp),
                    ),
                  ),
                ],
              ),
            ),
          );
        } else if (state is TourPackageListSuccessState) {
          final packages = state.tourPackageEntities.data ?? [];
          if (packages.isEmpty) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 40.h),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.travel_explore_rounded, color: Colors.grey.shade400, size: 52.sp),
                    SizedBox(height: 12.h),
                    Text(
                      'No tour packages found.',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 15.sp, fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'Try selecting another destination.',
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
                      "Available Tour Packages",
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
                SizedBox(height: 16.h),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: packages.length,
                  itemBuilder: (context, index) {
                    final item = packages[index];
                    return HolidayPackageCard(
                      package: item,
                      onTap: () {
                        if (item.id != null) {
                          Navigator.pushNamed(context, AppRoutes.singleTourPackagePage, arguments: item.id);
                        }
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
