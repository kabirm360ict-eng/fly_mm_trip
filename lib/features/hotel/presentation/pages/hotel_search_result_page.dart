import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import '../../../../core/widgets/booking_countdown_service.dart';
import '../../../flight/presentation/widgets/flight_countdown_timer.dart';
import '../bloc/hotel_search/hotel_search_bloc.dart';
import '../widgets/hotel_card.dart';
import '../widgets/hotel_card_shimmer.dart';
import '../widgets/hotel_filter_bottom_sheet.dart';
import '../../domain/entities/hotel_search_response_entities.dart';
import 'hotel_details_page.dart';
import '../../../../app/routes/app_routes.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.seed, AppColors.seedLightest, Colors.grey.shade50, Colors.grey.shade50],
            stops: const [0.0, 0.25, 0.4, 1.0],
          ),
        ),
        child: SafeArea(
          bottom: true,
          child: BlocListener<HotelSearchBloc, HotelSearchState>(
            listener: (context, state) {
              if (state is HotelSearchSuccessState) {
                BookingCountdownService.instance.resetAndRestart(minutes: 15, onRefresh: _onTimerRefresh);
              }
            },
            child: Column(
              children: [
                _buildAppBar(context),
                SizedBox(height: 16.h),
                BlocBuilder<HotelSearchBloc, HotelSearchState>(
                  builder: (context, state) {
                    if (state is HotelSearchSuccessState) {
                      final hotels = state.response.data?.hotels ?? [];
                      if (hotels.isNotEmpty) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: 16.h),
                          child: _buildFilterButton(context, List.from(hotels)),
                        );
                      }
                    }
                    return const SizedBox();
                  },
                ),
                Expanded(
                  child: ValueListenableBuilder<Map<String, dynamic>?>(
                    valueListenable: _appliedFiltersNotifier,
                    builder: (context, appliedFilters, _) {
                      return BlocBuilder<HotelSearchBloc, HotelSearchState>(
                        builder: (context, state) {
                          if (state is HotelSearchLoadingState || state is HotelSearchInitialState) {
                            return ListView.builder(
                              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                              itemCount: 5,
                              itemBuilder: (context, index) {
                                return const HotelCardShimmer();
                              },
                            );
                          } else if (state is HotelSearchFailureState) {
                            return Center(
                              child: Padding(
                                padding: EdgeInsets.all(16.w),
                                child: Text(
                                  state.message.toString(),
                                  style: TextStyle(color: Colors.black87, fontSize: 14.sp),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            );
                          } else if (state is HotelSearchSuccessState) {
                            List<HotelResponseEntity> responseList = List.from(state.response.data?.hotels ?? []);

                            // Apply Filters
                            if (appliedFilters != null) {
                              final ratings = appliedFilters['ratings'] as Set<String>;
                              final refundability = appliedFilters['refundability'] as Set<String>;
                              final mealPlans = appliedFilters['mealPlans'] as Set<String>;
                              final roomTypes = appliedFilters['roomTypes'] as Set<String>;
                              final facilities = appliedFilters['facilities'] as Set<String>;
                              final sort = appliedFilters['sort'] as String?;
                              final priceRange = appliedFilters['priceRange'] as RangeValues;

                              responseList = responseList.where((h) {
                                // Price
                                double price = double.tryParse(h.priceDetails?.totalPrice?.toString() ?? '0') ?? 0.0;
                                if (price < priceRange.start || price > priceRange.end) {
                                  return false;
                                }

                                // Rating
                                if (ratings.isNotEmpty) {
                                  double ratingNum = double.tryParse(h.category?.toString() ?? '0') ?? 0.0;
                                  String ratingStr = ratingNum > 0 ? ratingNum.toInt().toString() : 'Unrated';
                                  if (!ratings.contains(ratingStr)) {
                                    return false;
                                  }
                                }

                                // Refundability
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
                                  String refStr = isRefundable ? 'Refundable' : 'Non-Refundable';
                                  if (!refundability.contains(refStr)) {
                                    return false;
                                  }
                                }

                                // Meal Plan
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
                                  if (!hasMatchingMealPlan && h.details?.boardingDetails != null && h.details!.boardingDetails!.isNotEmpty) {
                                    if (mealPlans.contains(h.details!.boardingDetails!.first.toString())) {
                                      hasMatchingMealPlan = true;
                                    }
                                  }
                                  if (!hasMatchingMealPlan) return false;
                                }

                                // Room Types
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

                                // Facilities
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

                            if (responseList.isEmpty) {
                              return Center(
                                child: Text(
                                  'No hotels found.',
                                  style: TextStyle(color: Colors.grey.shade600, fontSize: 14.sp),
                                ),
                              );
                            }

                            return ListView.builder(
                              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                              itemCount: responseList.length,
                              itemBuilder: (context, index) {
                                final hotel = responseList[index];
                                final noOfNights = int.tryParse(state.response.data?.noOfNights?.toString() ?? '1') ?? 1;

                                return HotelCard(
                                  hotel: hotel,
                                  noOfNights: noOfNights,
                                  onTap: () {
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.hotelDetailsPage,
                                      arguments: HotelDetailsPageArgs(hotel: hotel, noOfNights: noOfNights),
                                    );
                                  },
                                );
                              },
                            );
                          }
                          return const SizedBox();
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
              SizedBox(width: 16.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Search Results",
                    style: TextStyle(color: Colors.white, fontSize: 18.sp, fontWeight: FontWeight.bold),
                  ),
                  BlocBuilder<HotelSearchBloc, HotelSearchState>(
                    builder: (context, state) {
                      String subText = "Searching...";
                      if (state is HotelSearchSuccessState) {
                        final count = state.response.data?.hotels?.length ?? 0;
                        subText = "$count hotels found";
                      } else if (state is HotelSearchFailureState) {
                        subText = "Search failed";
                      }
                      return Text(
                        subText,
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12.sp, fontWeight: FontWeight.w500),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          FlightCountdownTimer(onRefresh: _onTimerRefresh, isDarkTheme: true, autoStart: false),
        ],
      ),
    );
  }

  Widget _buildFilterButton(BuildContext context, List<HotelResponseEntity> hotels) {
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
              builder: (context) => HotelFilterBottomSheet(hotels: hotels, initialFilters: _appliedFiltersNotifier.value),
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
