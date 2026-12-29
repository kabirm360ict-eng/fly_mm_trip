import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../../../../core/widgets/booking_countdown_service.dart';
import '../../../flight/presentation/widgets/flight_countdown_timer.dart';
import '../../domain/entities/hotel_search_response_entities.dart';
import '../bloc/hotel_search/hotel_search_bloc.dart';
import '../widgets/hotel_card.dart';
import '../widgets/hotel_card_shimmer.dart';
import '../widgets/hotel_filter_bottom_sheet.dart';
import 'hotel_details_page.dart';

class HotelSearchResultPage extends StatefulWidget {
  const HotelSearchResultPage({super.key});

  @override
  State<HotelSearchResultPage> createState() => _HotelSearchResultPageState();
}

class _HotelSearchResultPageState extends State<HotelSearchResultPage> {
  String _selectedFilter = 'Recommended';
  final ValueNotifier<Map<String, dynamic>?> _appliedFiltersNotifier = ValueNotifier(null);

  @override
  void dispose() {
    _appliedFiltersNotifier.dispose();
    super.dispose();
  }

  void _onTimerRefresh() {
    Navigator.pop(context, true);
  }

  List<HotelResponseEntity> _applyFiltersAndSort(
    List<HotelResponseEntity> hotels,
    Map<String, dynamic>? appliedFilters,
  ) {
    List<HotelResponseEntity> responseList = List.from(hotels);

    if (appliedFilters != null) {
      final ratings = appliedFilters['ratings'] as Set<String>;
      final refundability = appliedFilters['refundability'] as Set<String>;
      final mealPlans = appliedFilters['mealPlans'] as Set<String>;
      final roomTypes = appliedFilters['roomTypes'] as Set<String>;
      final facilities = appliedFilters['facilities'] as Set<String>;
      final sort = appliedFilters['sort'] as String?;
      final priceRange = appliedFilters['priceRange'] as RangeValues;

      responseList = responseList.where((h) {
        final double price = double.tryParse(h.priceDetails?.totalPrice?.toString() ?? '0') ?? 0.0;
        if (price < priceRange.start || price > priceRange.end) return false;

        if (ratings.isNotEmpty) {
          final double ratingNum = double.tryParse(h.category?.toString() ?? '0') ?? 0.0;
          final String ratingStr = ratingNum > 0 ? ratingNum.toInt().toString() : 'Unrated';
          if (!ratings.contains(ratingStr)) return false;
        }

        if (refundability.isNotEmpty) {
          bool isRefundable = h.refundable == true;
          final roomDetail = (h.roomDetails != null && h.roomDetails!.isNotEmpty) ? h.roomDetails!.first : null;
          if (roomDetail?.cancellationPolicy != null) {
            final policy = roomDetail!.cancellationPolicy.toString().toLowerCase();
            if (policy.contains('non-refundable')) {
              isRefundable = false;
            } else if (policy.contains('refundable')) {
              isRefundable = true;
            }
          }
          final String refStr = isRefundable ? 'Refundable' : 'Non-Refundable';
          if (!refundability.contains(refStr)) return false;
        }

        if (mealPlans.isNotEmpty) {
          bool hasMatchingMealPlan = false;
          if (h.roomDetails != null) {
            for (var room in h.roomDetails!) {
              if (room.boardingDetails != null && room.boardingDetails!.isNotEmpty) {
                if (mealPlans.contains(room.boardingDetails!.first.toString())) {
                  hasMatchingMealPlan = true;
                  break;
                }
              }
            }
          }
          if (!hasMatchingMealPlan &&
              h.details?.boardingDetails != null &&
              h.details!.boardingDetails!.isNotEmpty) {
            if (mealPlans.contains(h.details!.boardingDetails!.first.toString())) {
              hasMatchingMealPlan = true;
            }
          }
          if (!hasMatchingMealPlan) return false;
        }

        if (roomTypes.isNotEmpty) {
          bool hasMatchingRoomType = false;
          if (h.roomDetails != null) {
            for (var room in h.roomDetails!) {
              if (room.roomType != null && roomTypes.contains(room.roomType.toString())) {
                hasMatchingRoomType = true;
                break;
              }
            }
          }
          if (!hasMatchingRoomType) return false;
        }

        if (facilities.isNotEmpty) {
          bool hasMatchingFacility = false;
          final facStr = h.facilities?.toString() ?? '';
          if (facStr.isNotEmpty) {
            List<String> list = [];
            if (facStr.contains(';')) {
              list = facStr.split(';').map((e) => e.trim()).toList();
            } else if (facStr.contains(',')) {
              list = facStr.split(',').map((e) => e.trim()).toList();
            } else {
              list = [facStr.trim()];
            }
            for (var f in facilities) {
              if (list.contains(f)) {
                hasMatchingFacility = true;
                break;
              }
            }
          }
          if (!hasMatchingFacility) return false;
        }

        return true;
      }).toList();

      _selectedFilter = sort ?? 'Recommended';
    } else {
      _selectedFilter = 'Recommended';
    }

    if (_selectedFilter == 'Price: Low to High') {
      responseList.sort((a, b) {
        final pA = double.tryParse(a.priceDetails?.totalPrice?.toString() ?? '0') ?? 0.0;
        final pB = double.tryParse(b.priceDetails?.totalPrice?.toString() ?? '0') ?? 0.0;
        return pA.compareTo(pB);
      });
    } else if (_selectedFilter == 'Price: High to Low') {
      responseList.sort((a, b) {
        final pA = double.tryParse(a.priceDetails?.totalPrice?.toString() ?? '0') ?? 0.0;
        final pB = double.tryParse(b.priceDetails?.totalPrice?.toString() ?? '0') ?? 0.0;
        return pB.compareTo(pA);
      });
    } else if (_selectedFilter == 'Rating') {
      responseList.sort((a, b) {
        final rA = double.tryParse(a.category?.toString() ?? '0') ?? 0.0;
        final rB = double.tryParse(b.category?.toString() ?? '0') ?? 0.0;
        return rB.compareTo(rA);
      });
    }

    return responseList;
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
        body: BlocListener<HotelSearchBloc, HotelSearchState>(
          listener: (context, state) {
            if (state is HotelSearchSuccessState) {
              BookingCountdownService.instance.resetAndRestart(minutes: 15, onRefresh: _onTimerRefresh);
            }
          },
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: ValueListenableBuilder<Map<String, dynamic>?>(
                  valueListenable: _appliedFiltersNotifier,
                  builder: (context, appliedFilters, _) {
                    return BlocBuilder<HotelSearchBloc, HotelSearchState>(
                      builder: (context, state) {
                        if (state is HotelSearchLoadingState || state is HotelSearchInitialState) {
                          return ListView.builder(
                            padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 24.h),
                            itemCount: 5,
                            itemBuilder: (context, index) => const HotelCardShimmer(),
                          );
                        } else if (state is HotelSearchFailureState) {
                          return _buildErrorState(state.message.toString());
                        } else if (state is HotelSearchSuccessState) {
                          final rawHotels = state.response.data?.hotels ?? [];
                          final responseList = _applyFiltersAndSort(rawHotels, appliedFilters);
                          final noOfNights = int.tryParse(state.response.data?.noOfNights?.toString() ?? '1') ?? 1;

                          return Column(
                            children: [
                              if (rawHotels.isNotEmpty)
                                _buildToolbar(
                                  context,
                                  rawHotels,
                                  responseList.length,
                                  appliedFilters != null,
                                ),
                              Expanded(
                                child: responseList.isEmpty
                                    ? _buildEmptyState(appliedFilters != null)
                                    : ListView.separated(
                                        physics: const BouncingScrollPhysics(),
                                        padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 28.h),
                                        itemCount: responseList.length,
                                        separatorBuilder: (context, index) => SizedBox(height: 14.h),
                                        itemBuilder: (context, index) {
                                          final hotel = responseList[index];
                                          return HotelCard(
                                            hotel: hotel,
                                            noOfNights: noOfNights,
                                            onTap: () {
                                              HapticFeedback.selectionClick();
                                              Navigator.pushNamed(
                                                context,
                                                AppRoutes.hotelDetailsPage,
                                                arguments: HotelDetailsPageArgs(
                                                  hotel: hotel,
                                                  noOfNights: noOfNights,
                                                ),
                                              );
                                            },
                                          );
                                        },
                                      ),
                              ),
                            ],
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
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.heroDarkStart, AppColors.heroDarkEnd],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.10,
              child: Image.asset(AppImages.bg, fit: BoxFit.cover),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.95, -0.9),
                  radius: 1.15,
                  colors: [
                    AppColors.seed.withValues(alpha: 0.26),
                    AppColors.seed.withValues(alpha: 0.05),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.45, 1.0],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 14.h),
              child: Row(
                children: [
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
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hotel Results',
                          style: GoogleFonts.montserrat(
                            color: AppColors.surface,
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                        SizedBox(height: 1.h),
                        BlocBuilder<HotelSearchBloc, HotelSearchState>(
                          builder: (context, state) {
                            String subText = 'Searching hotels...';
                            if (state is HotelSearchSuccessState) {
                              final count = state.response.data?.hotels?.length ?? 0;
                              subText = '$count ${count == 1 ? 'property' : 'properties'} found';
                            } else if (state is HotelSearchFailureState) {
                              subText = 'Search failed';
                            }
                            return Text(
                              subText,
                              style: GoogleFonts.montserrat(
                                color: AppColors.surface.withValues(alpha: 0.78),
                                fontSize: 11.5.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  FlightCountdownTimer(onRefresh: _onTimerRefresh, isDarkTheme: true, autoStart: false),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbar(
    BuildContext context,
    List<HotelResponseEntity> hotels,
    int visibleCount,
    bool hasFilter,
  ) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 6.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$visibleCount ${visibleCount == 1 ? 'Hotel' : 'Hotels'}',
            style: GoogleFonts.montserrat(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              letterSpacing: 0.3,
            ),
          ),
          Row(
            children: [
              if (hasFilter)
                GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    _appliedFiltersNotifier.value = null;
                  },
                  child: Padding(
                    padding: EdgeInsets.only(right: 10.w),
                    child: Text(
                      'Reset',
                      style: GoogleFonts.montserrat(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.seed,
                      ),
                    ),
                  ),
                ),
              Material(
                color: hasFilter ? AppColors.seedLightest : AppColors.surface,
                borderRadius: BorderRadius.circular(20.r),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20.r),
                  onTap: () async {
                    HapticFeedback.selectionClick();
                    final result = await showModalBottomSheet<Map<String, dynamic>>(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => HotelFilterBottomSheet(
                        hotels: List.from(hotels),
                        initialFilters: _appliedFiltersNotifier.value,
                      ),
                    );
                    if (result != null) {
                      _appliedFiltersNotifier.value = result;
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: hasFilter ? AppColors.seed.withValues(alpha: 0.35) : AppColors.border,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          color: hasFilter ? AppColors.seed : AppColors.textPrimary,
                          size: 15.sp,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          hasFilter ? 'Filtered' : 'Filters & Sort',
                          style: GoogleFonts.montserrat(
                            color: hasFilter ? AppColors.seed : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isFiltered) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72.w,
              height: 72.w,
              decoration: const BoxDecoration(color: AppColors.borderLight, shape: BoxShape.circle),
              child: Icon(Icons.hotel_outlined, size: 34.sp, color: AppColors.textSecondary),
            ),
            SizedBox(height: 16.h),
            Text(
              isFiltered ? 'No matching hotels' : 'No hotels found',
              style: GoogleFonts.montserrat(
                fontSize: 17.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              isFiltered
                  ? 'Try adjusting or resetting your filters to see more options.'
                  : 'Try different dates or another destination.',
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(
                fontSize: 13.sp,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            if (isFiltered) ...[
              SizedBox(height: 16.h),
              TextButton(
                onPressed: () => _appliedFiltersNotifier.value = null,
                child: Text(
                  'Reset Filters',
                  style: GoogleFonts.montserrat(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.seed,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 28.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64.w,
              height: 64.w,
              decoration: const BoxDecoration(color: AppColors.seedLightest, shape: BoxShape.circle),
              child: Icon(Icons.error_outline_rounded, color: AppColors.seed, size: 32.sp),
            ),
            SizedBox(height: 16.h),
            Text(
              'Unable to load hotels',
              style: GoogleFonts.montserrat(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(
                fontSize: 13.sp,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            SizedBox(height: 22.h),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                foregroundColor: AppColors.surface,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 12.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
              ),
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                'Try Again',
                style: GoogleFonts.montserrat(fontSize: 13.5.sp, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
