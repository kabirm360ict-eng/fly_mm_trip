import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/entities/tour_package_booking_list_response_entities.dart';
import '../bloc/holiday_bloc.dart';
import '../widgets/tour_package_booking_card.dart';
import '../widgets/tour_package_booking_list_shimmer.dart';

class TourPackageBookingListPage extends StatefulWidget {
  const TourPackageBookingListPage({super.key});

  @override
  State<TourPackageBookingListPage> createState() => _TourPackageBookingListPageState();
}

class _TourPackageBookingListPageState extends State<TourPackageBookingListPage> {
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<String> _searchQueryNotifier = ValueNotifier<String>('');
  final ValueNotifier<String> _selectedFilterNotifier = ValueNotifier<String>('ALL');

  static const List<String> _filterTabs = ['ALL', 'CONFIRMED', 'PENDING', 'PROCESSING', 'CANCELLED'];

  @override
  void initState() {
    super.initState();
    context.read<HolidayBloc>().add(const GetTourPackageBookingListEvent());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchQueryNotifier.dispose();
    _selectedFilterNotifier.dispose();
    super.dispose();
  }

  List<TourPackageBookingListResponseDataEntities> _sortBookings(List<TourPackageBookingListResponseDataEntities> list) {
    final sorted = list.toList();
    sorted.sort((a, b) {
      if (a.travelDate != null && b.travelDate != null) {
        final cmp = b.travelDate!.compareTo(a.travelDate!);
        if (cmp != 0) return cmp;
      } else if (b.travelDate != null) {
        return 1;
      } else if (a.travelDate != null) {
        return -1;
      }

      final aId = num.tryParse(a.bookingId?.toString() ?? '');
      final bId = num.tryParse(b.bookingId?.toString() ?? '');
      if (aId != null && bId != null && aId != bId) {
        return bId.compareTo(aId);
      }

      return 0;
    });
    return sorted;
  }

  List<TourPackageBookingListResponseDataEntities> _filterBookings(
    List<TourPackageBookingListResponseDataEntities> bookings,
    String query,
    String filter,
  ) {
    final cleanQuery = query.toLowerCase().trim();
    final cleanFilter = filter.toUpperCase().trim();

    return bookings.where((item) {
      // 1. Status Filter
      if (cleanFilter != 'ALL') {
        final status = (item.status?.toString() ?? '').toUpperCase();
        if (cleanFilter == 'CONFIRMED') {
          final isConfirmed =
              status.contains('CONFIRM') ||
              status.contains('APPROV') ||
              status.contains('PAID') ||
              status.contains('SUCCESS') ||
              status.contains('COMPLET');
          if (!isConfirmed) return false;
        } else if (cleanFilter == 'PENDING') {
          final isPending = status.contains('PENDING') || status.contains('HOLD') || status.contains('WAIT');
          if (!isPending) return false;
        } else if (cleanFilter == 'PROCESSING') {
          final isProcessing = status.contains('PROCESS') || status.contains('BOOKED') || status.contains('REVIEW');
          if (!isProcessing) return false;
        } else if (cleanFilter == 'CANCELLED') {
          final isCancelled = status.contains('CANCEL') || status.contains('REJECT') || status.contains('DECLIN');
          if (!isCancelled) return false;
        } else {
          if (!status.contains(cleanFilter)) return false;
        }
      }

      // 2. Search Query Filter
      if (cleanQuery.isNotEmpty) {
        final title = item.title?.toString().toLowerCase() ?? '';
        final tourType = item.tourType?.toString().toLowerCase() ?? '';
        final bookingRef = item.bookingRef?.toString().toLowerCase() ?? '';
        final id = item.bookingId?.toString().toLowerCase() ?? '';
        final name = item.contactName?.toString().toLowerCase() ?? '';
        final email = item.contactEmail?.toString().toLowerCase() ?? '';

        final matches =
            title.contains(cleanQuery) ||
            tourType.contains(cleanQuery) ||
            bookingRef.contains(cleanQuery) ||
            id.contains(cleanQuery) ||
            name.contains(cleanQuery) ||
            email.contains(cleanQuery);

        if (!matches) return false;
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: const CustomAppBar(title: 'Tour Bookings'),
      body: SafeArea(
        child: BlocBuilder<HolidayBloc, HolidayState>(
          buildWhen: (previous, current) =>
              current is TourPackageBookingListLoadingState ||
              current is TourPackageBookingListSuccessState ||
              current is TourPackageBookingListFailureState,
          builder: (context, state) {
            if (state is TourPackageBookingListLoadingState) {
              return Column(
                children: [
                  _buildSearchAndFiltersHeader(enabled: false),
                  const Expanded(
                    child: SingleChildScrollView(physics: NeverScrollableScrollPhysics(), child: TourPackageBookingListShimmer()),
                  ),
                ],
              );
            } else if (state is TourPackageBookingListFailureState) {
              return _buildErrorState(context, state.message);
            } else if (state is TourPackageBookingListSuccessState) {
              final rawBookings = state.response.data ?? [];
              final allBookings = _sortBookings(rawBookings);

              if (allBookings.isEmpty) {
                return _buildEmptyState(context);
              }

              return ValueListenableBuilder<String>(
                valueListenable: _searchQueryNotifier,
                builder: (context, searchQuery, _) {
                  return ValueListenableBuilder<String>(
                    valueListenable: _selectedFilterNotifier,
                    builder: (context, selectedFilter, _) {
                      final filteredList = _filterBookings(allBookings, searchQuery, selectedFilter);

                      return Column(
                        children: [
                          _buildSearchAndFiltersHeader(enabled: true, totalCount: allBookings.length, filteredCount: filteredList.length),
                          Expanded(
                            child: RefreshIndicator(
                              color: const Color(0xFFFA7B1E),
                              onRefresh: () async {
                                context.read<HolidayBloc>().add(const GetTourPackageBookingListEvent());
                              },
                              child: CustomScrollView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                slivers: [
                                  if (filteredList.isEmpty)
                                    SliverFillRemaining(hasScrollBody: false, child: _buildNoSearchResults(context))
                                  else
                                    SliverPadding(
                                      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
                                      sliver: SliverList(
                                        delegate: SliverChildBuilderDelegate((context, index) {
                                          return Padding(
                                            padding: EdgeInsets.only(bottom: 14.h),
                                            child: TourPackageBookingCard(booking: filteredList[index]),
                                          );
                                        }, childCount: filteredList.length),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            }

            return Column(
              children: [
                _buildSearchAndFiltersHeader(enabled: false),
                const Expanded(
                  child: SingleChildScrollView(physics: NeverScrollableScrollPhysics(), child: TourPackageBookingListShimmer()),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // SEARCH & FILTER HEADER
  // -------------------------------------------------------------
  Widget _buildSearchAndFiltersHeader({required bool enabled, int? totalCount, int? filteredCount}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4))],
        border: Border(bottom: BorderSide(color: Colors.grey.shade200, width: 1)),
      ),
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Input
          Container(
            height: 44.h,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
            ),
            child: TextField(
              controller: _searchController,
              enabled: enabled,
              onChanged: (val) => _searchQueryNotifier.value = val,
              style: GoogleFonts.montserrat(fontSize: 13.sp, color: const Color(0xFF1E293B), fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                hintText: 'Search by title, reference, contact...',
                hintStyle: GoogleFonts.montserrat(fontSize: 12.5.sp, color: const Color(0xFF94A3B8), fontWeight: FontWeight.w400),
                prefixIcon: Icon(Icons.search_rounded, color: enabled ? const Color(0xFFFA7B1E) : const Color(0xFF94A3B8), size: 20.sp),
                suffixIcon: ValueListenableBuilder<String>(
                  valueListenable: _searchQueryNotifier,
                  builder: (context, query, _) {
                    if (query.isEmpty) return const SizedBox.shrink();
                    return IconButton(
                      icon: Icon(Icons.close_rounded, size: 18.sp, color: Colors.grey.shade600),
                      onPressed: () {
                        _searchController.clear();
                        _searchQueryNotifier.value = '';
                      },
                    );
                  },
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              ),
            ),
          ),

          SizedBox(height: 10.h),

          // Filter chips row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: _filterTabs.map((filter) {
                return ValueListenableBuilder<String>(
                  valueListenable: _selectedFilterNotifier,
                  builder: (context, currentFilter, _) {
                    final isSelected = currentFilter == filter;
                    return Padding(
                      padding: EdgeInsets.only(right: 8.w),
                      child: GestureDetector(
                        onTap: enabled
                            ? () {
                                _selectedFilterNotifier.value = filter;
                              }
                            : null,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFFFA7B1E) : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(color: isSelected ? const Color(0xFFFA7B1E) : const Color(0xFFE2E8F0), width: 1),
                            boxShadow: isSelected
                                ? [BoxShadow(color: const Color(0xFFFA7B1E).withValues(alpha: 0.30), blurRadius: 6, offset: const Offset(0, 2))]
                                : null,
                          ),
                          child: Text(
                            filter,
                            style: GoogleFonts.montserrat(
                              fontSize: 11.5.sp,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                              color: isSelected ? Colors.white : const Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              }).toList(),
            ),
          ),

          if (totalCount != null) ...[
            SizedBox(height: 10.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Bookings History',
                  style: GoogleFonts.montserrat(fontSize: 12.sp, fontWeight: FontWeight.w700, color: const Color(0xFF334155)),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFA7B1E).withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: const Color(0xFFFA7B1E).withValues(alpha: 0.20), width: 0.8),
                  ),
                  child: Text(
                    filteredCount != null && filteredCount != totalCount ? '$filteredCount of $totalCount found' : '$totalCount bookings',
                    style: GoogleFonts.montserrat(fontSize: 11.sp, fontWeight: FontWeight.w700, color: const Color(0xFFFA7B1E)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // EMPTY STATE
  // -------------------------------------------------------------
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 40.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(color: const Color(0xFFFA7B1E).withValues(alpha: 0.08), shape: BoxShape.circle),
              child: HugeIcon(icon: HugeIcons.strokeRoundedBeach02, color: const Color(0xFFFA7B1E), size: 64.sp),
            ),
            SizedBox(height: 20.h),
            Text(
              'No Tour Bookings Yet',
              style: GoogleFonts.montserrat(fontSize: 18.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              'You have not booked any tour packages yet. Discover tailor-made holiday destinations and unforgettable experiences!',
              style: TextStyle(fontSize: 13.sp, color: const Color(0xFF64748B), height: 1.45),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 28.h),
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.holidaySearchFormPage);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFA7B1E),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
                icon: const Icon(Icons.travel_explore_rounded, color: Colors.white),
                label: Text(
                  'Explore Tour Packages',
                  style: GoogleFonts.montserrat(fontSize: 14.sp, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // NO SEARCH RESULTS
  // -------------------------------------------------------------
  Widget _buildNoSearchResults(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 30.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 56.sp, color: Colors.grey.shade400),
            SizedBox(height: 12.h),
            Text(
              'No matching bookings',
              style: GoogleFonts.montserrat(fontSize: 16.sp, fontWeight: FontWeight.w600, color: const Color(0xFF334155)),
            ),
            SizedBox(height: 6.h),
            Text(
              'Try adjusting your keywords or clearing selected filters.',
              style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 18.h),
            OutlinedButton.icon(
              onPressed: () {
                _searchController.clear();
                _searchQueryNotifier.value = '';
                _selectedFilterNotifier.value = 'ALL';
              },
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Reset Filters'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFFA7B1E),
                side: const BorderSide(color: Color(0xFFFA7B1E)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // ERROR STATE
  // -------------------------------------------------------------
  Widget _buildErrorState(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 24.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.1), shape: BoxShape.circle),
              child: Icon(Icons.error_outline_rounded, color: AppColors.seed, size: 48.sp),
            ),
            SizedBox(height: 16.h),
            Text(
              'Failed to load bookings',
              style: GoogleFonts.montserrat(fontSize: 16.sp, fontWeight: FontWeight.w600, color: Colors.black87),
            ),
            SizedBox(height: 6.h),
            Text(
              message,
              style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),
            ElevatedButton.icon(
              onPressed: () {
                context.read<HolidayBloc>().add(const GetTourPackageBookingListEvent());
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFA7B1E),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
