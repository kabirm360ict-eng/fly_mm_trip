import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/booking_countdown_service.dart';
import '../../../flight/presentation/widgets/flight_countdown_timer.dart';
import '../../domain/entities/list_of_tour_package_entities.dart';
import '../bloc/holiday_bloc.dart';
import '../widgets/holiday_filter_bottom_sheet.dart';
import '../widgets/holiday_package_card.dart';
import '../widgets/holiday_package_card_shimmer.dart';

class HolidaySearchListPage extends StatefulWidget {
  const HolidaySearchListPage({super.key});

  @override
  State<HolidaySearchListPage> createState() => _HolidaySearchListPageState();
}

class _HolidaySearchListPageState extends State<HolidaySearchListPage> {
  final ValueNotifier<Map<String, dynamic>?> _appliedFiltersNotifier = ValueNotifier(null);
  String? _destinationName;
  dynamic _destinationId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null) {
      if (args.containsKey('destinationName')) {
        _destinationName = args['destinationName'] as String?;
      }
      if (args.containsKey('destinationId')) {
        _destinationId = args['destinationId'];
      }
    }
  }

  @override
  void dispose() {
    _appliedFiltersNotifier.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    final Map<String, dynamic> queryParams = {};
    if (_destinationName != 'All Destinations' && _destinationId != null) {
      queryParams['country_id'] = _destinationId;
    }
    context.read<HolidayBloc>().add(GetTourPackageListEvent(queryParams: queryParams.isNotEmpty ? queryParams : null));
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
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.heroDarkStart, AppColors.heroDarkEnd, AppColors.scaffoldBg, AppColors.scaffoldBg],
              stops: [0.0, 0.16, 0.16, 1.0],
            ),
          ),
          child: SafeArea(
            bottom: true,
            child: BlocListener<HolidayBloc, HolidayState>(
            listener: (context, state) {
              if (state is TourPackageListSuccessState) {
                BookingCountdownService.instance.resetAndRestart(
                  minutes: 15,
                  onRefresh: () {
                    _onRefresh();
                  },
                );
              }
            },
            child: Column(
              children: [
                _buildAppBar(context),
                SizedBox(height: 12.h),

                // Filter Action Bar
                BlocBuilder<HolidayBloc, HolidayState>(
                  buildWhen: (previous, current) =>
                      current is TourPackageListSuccessState || current is TourPackageListLoadingState || current is TourPackageListFailureState,
                  builder: (context, state) {
                    if (state is TourPackageListSuccessState) {
                      final packages = state.tourPackageEntities.data ?? [];
                      if (packages.isNotEmpty) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: 12.h),
                          child: _buildFilterButton(context, List.from(packages)),
                        );
                      }
                    }
                    return const SizedBox.shrink();
                  },
                ),

                // Packages List with Shimmer & Filtering
                Expanded(
                  child: ValueListenableBuilder<Map<String, dynamic>?>(
                    valueListenable: _appliedFiltersNotifier,
                    builder: (context, appliedFilters, _) {
                      return BlocBuilder<HolidayBloc, HolidayState>(
                        buildWhen: (previous, current) =>
                            current is TourPackageListLoadingState ||
                            current is TourPackageListSuccessState ||
                            current is TourPackageListFailureState,
                        builder: (context, state) {
                          if (state is TourPackageListLoadingState) {
                            return ListView.builder(
                              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                              itemCount: 5,
                              itemBuilder: (context, index) {
                                return const HolidayPackageCardShimmer();
                              },
                            );
                          } else if (state is TourPackageListFailureState) {
                            return Center(
                              child: Padding(
                                padding: EdgeInsets.all(24.w),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.error_outline_rounded, color: Colors.red.shade400, size: 48.sp),
                                    SizedBox(height: 12.h),
                                    Text(
                                      state.message,
                                      style: TextStyle(color: Colors.black87, fontSize: 14.sp),
                                      textAlign: TextAlign.center,
                                    ),
                                    SizedBox(height: 16.h),
                                    ElevatedButton(
                                      onPressed: _onRefresh,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.seed,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                                      ),
                                      child: const Text("Retry"),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          } else if (state is TourPackageListSuccessState) {
                            List<ListOfTourPackageDataEntities> packageList = List.from(state.tourPackageEntities.data ?? []);

                            // Apply active filters
                            if (appliedFilters != null) {
                              final priceRange = appliedFilters['priceRange'] as RangeValues?;
                              final tourTypes = appliedFilters['tourTypes'] as Set<String>?;
                              final durations = appliedFilters['durations'] as Set<String>?;
                              final sort = appliedFilters['sort'] as String?;

                              if (priceRange != null) {
                                packageList = packageList.where((pkg) {
                                  final price = double.tryParse(pkg.b2CAdultPrice?.toString() ?? '0') ?? 0.0;
                                  return price >= priceRange.start && price <= priceRange.end;
                                }).toList();
                              }

                              if (tourTypes != null && tourTypes.isNotEmpty) {
                                packageList = packageList.where((pkg) {
                                  final type = pkg.tourType?.toString().trim() ?? pkg.type?.toString().trim() ?? '';
                                  return tourTypes.contains(type);
                                }).toList();
                              }

                              if (durations != null && durations.isNotEmpty) {
                                packageList = packageList.where((pkg) {
                                  final dur = pkg.duration?.toString().trim() ?? '';
                                  return durations.contains(dur);
                                }).toList();
                              }

                              if (sort == 'Price: Low to High') {
                                packageList.sort((a, b) {
                                  final pA = double.tryParse(a.b2CAdultPrice?.toString() ?? '0') ?? 0.0;
                                  final pB = double.tryParse(b.b2CAdultPrice?.toString() ?? '0') ?? 0.0;
                                  return pA.compareTo(pB);
                                });
                              } else if (sort == 'Price: High to Low') {
                                packageList.sort((a, b) {
                                  final pA = double.tryParse(a.b2CAdultPrice?.toString() ?? '0') ?? 0.0;
                                  final pB = double.tryParse(b.b2CAdultPrice?.toString() ?? '0') ?? 0.0;
                                  return pB.compareTo(pA);
                                });
                              }
                            }

                            if (packageList.isEmpty) {
                              return RefreshIndicator(
                                onRefresh: _onRefresh,
                                child: ListView(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  children: [
                                    SizedBox(height: 120.h),
                                    Center(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.travel_explore_rounded, color: Colors.grey.shade400, size: 56.sp),
                                          SizedBox(height: 12.h),
                                          Text(
                                            'No tour packages found.',
                                            style: TextStyle(color: Colors.grey.shade600, fontSize: 15.sp, fontWeight: FontWeight.w600),
                                          ),
                                          SizedBox(height: 6.h),
                                          Text(
                                            'Try adjusting your search or filters.',
                                            style: TextStyle(color: Colors.grey.shade500, fontSize: 12.sp),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            return RefreshIndicator(
                              onRefresh: _onRefresh,
                              color: AppColors.seed,
                              child: ListView.builder(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                                itemCount: packageList.length,
                                itemBuilder: (context, index) {
                                  final item = packageList[index];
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
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
                  child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20.sp),
                ),
              ),
              SizedBox(width: 14.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _destinationName != null && _destinationName != 'All Destinations' && _destinationName!.isNotEmpty
                        ? "$_destinationName Packages"
                        : "Holiday Packages",
                    style: TextStyle(color: Colors.white, fontSize: 18.sp, fontWeight: FontWeight.bold),
                  ),
                  BlocBuilder<HolidayBloc, HolidayState>(
                    buildWhen: (previous, current) =>
                        current is TourPackageListLoadingState || current is TourPackageListSuccessState || current is TourPackageListFailureState,
                    builder: (context, state) {
                      String subText = "Searching packages...";
                      if (state is TourPackageListSuccessState) {
                        final count = state.tourPackageEntities.data?.length ?? 0;
                        subText = "$count packages found";
                      } else if (state is TourPackageListFailureState) {
                        subText = "Search failed";
                      }
                      return Text(
                        subText,
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12.sp, fontWeight: FontWeight.w500),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          FlightCountdownTimer(
            onRefresh: () {
              _onRefresh();
            },
            isDarkTheme: true,
            autoStart: false,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(BuildContext context, List<ListOfTourPackageDataEntities> packages) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Align(
        alignment: Alignment.centerLeft,
        child: ElevatedButton.icon(
          onPressed: () async {
            final result = await showModalBottomSheet<Map<String, dynamic>>(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => HolidayFilterBottomSheet(packages: packages, initialFilters: _appliedFiltersNotifier.value),
            );

            if (result != null) {
              _appliedFiltersNotifier.value = result;
            }
          },
          icon: Icon(Icons.tune_rounded, color: AppColors.seed, size: 16.sp),
          label: Text(
            'Filters',
            style: TextStyle(color: AppColors.seed, fontWeight: FontWeight.bold, fontSize: 13.sp),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
            elevation: 0,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      ),
    );
  }
}
