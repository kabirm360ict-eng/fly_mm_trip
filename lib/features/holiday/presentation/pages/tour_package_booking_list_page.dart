import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
      if (cleanFilter != 'ALL') {
        final status = (item.status?.toString() ?? '').toUpperCase();
        if (cleanFilter == 'CONFIRMED') {
          final isConfirmed = status.contains('CONFIRM') ||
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

      if (cleanQuery.isNotEmpty) {
        final title = item.title?.toString().toLowerCase() ?? '';
        final tourType = item.tourType?.toString().toLowerCase() ?? '';
        final bookingRef = item.bookingRef?.toString().toLowerCase() ?? '';
        final id = item.bookingId?.toString().toLowerCase() ?? '';
        final name = item.contactName?.toString().toLowerCase() ?? '';
        final email = item.contactEmail?.toString().toLowerCase() ?? '';

        return title.contains(cleanQuery) ||
            tourType.contains(cleanQuery) ||
            bookingRef.contains(cleanQuery) ||
            id.contains(cleanQuery) ||
            name.contains(cleanQuery) ||
            email.contains(cleanQuery);
      }

      return true;
    }).toList();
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
        appBar: const CustomAppBar(title: 'Tour Bookings'),
        body: SafeArea(
          top: false,
          child: BlocBuilder<HolidayBloc, HolidayState>(
            buildWhen: (previous, current) =>
                current is TourPackageBookingListLoadingState ||
                current is TourPackageBookingListSuccessState ||
                current is TourPackageBookingListFailureState,
            builder: (context, state) {
              Widget child;

              if (state is TourPackageBookingListLoadingState ||
                  (state is! TourPackageBookingListSuccessState && state is! TourPackageBookingListFailureState)) {
                child = KeyedSubtree(
                  key: const ValueKey('tour_list_loading'),
                  child: _buildLoadingState(),
                );
              } else if (state is TourPackageBookingListFailureState) {
                child = KeyedSubtree(
                  key: const ValueKey('tour_list_error'),
                  child: _buildErrorState(context, state.message),
                );
              } else {
                final rawBookings = (state as TourPackageBookingListSuccessState).response.data ?? [];
                final allBookings = _sortBookings(rawBookings);

                if (allBookings.isEmpty) {
                  child = KeyedSubtree(
                    key: const ValueKey('tour_list_empty'),
                    child: _buildEmptyState(context),
                  );
                } else {
                  child = KeyedSubtree(
                    key: const ValueKey('tour_list_content'),
                    child: ValueListenableBuilder<String>(
                      valueListenable: _searchQueryNotifier,
                      builder: (context, searchQuery, _) {
                        return ValueListenableBuilder<String>(
                          valueListenable: _selectedFilterNotifier,
                          builder: (context, selectedFilter, _) {
                            final filteredList = _filterBookings(allBookings, searchQuery, selectedFilter);

                            return Column(
                              children: [
                                _buildSearchAndFiltersHeader(
                                  enabled: true,
                                  totalCount: allBookings.length,
                                  filteredCount: filteredList.length,
                                ),
                                Expanded(
                                  child: RefreshIndicator(
                                    color: AppColors.seed,
                                    onRefresh: () async {
                                      context.read<HolidayBloc>().add(const GetTourPackageBookingListEvent());
                                    },
                                    child: CustomScrollView(
                                      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                                      slivers: [
                                        if (filteredList.isEmpty)
                                          SliverFillRemaining(hasScrollBody: false, child: _buildNoSearchResults(context))
                                        else
                                          SliverPadding(
                                            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 28.h),
                                            sliver: SliverList.separated(
                                              itemCount: filteredList.length,
                                              separatorBuilder: (context, index) => SizedBox(height: 12.h),
                                              itemBuilder: (context, index) =>
                                                  TourPackageBookingCard(booking: filteredList[index]),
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
                    ),
                  );
                }
              }

              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: child,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSearchAndFiltersHeader({required bool enabled, int? totalCount, int? filteredCount}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.7), width: 1)),
      ),
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 44.h,
            decoration: BoxDecoration(
              color: AppColors.scaffoldBg,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColors.border.withValues(alpha: 0.85), width: 1),
            ),
            child: TextField(
              controller: _searchController,
              enabled: enabled,
              onChanged: (val) => _searchQueryNotifier.value = val,
              style: GoogleFonts.montserrat(
                fontSize: 13.sp,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: 'Search by title, reference, contact...',
                hintStyle: GoogleFonts.montserrat(
                  fontSize: 12.5.sp,
                  color: AppColors.textSecondary.withValues(alpha: 0.7),
                ),
                prefixIcon: Icon(Icons.search_rounded, color: AppColors.textSecondary, size: 20.sp),
                suffixIcon: ValueListenableBuilder<String>(
                  valueListenable: _searchQueryNotifier,
                  builder: (context, query, _) {
                    if (query.isEmpty) return const SizedBox.shrink();
                    return IconButton(
                      icon: Icon(Icons.close_rounded, size: 18.sp, color: AppColors.textSecondary),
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

          // Brand-consistent filter chips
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
                                HapticFeedback.selectionClick();
                                _selectedFilterNotifier.value = filter;
                              }
                            : null,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.seed : AppColors.scaffoldBg,
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(
                              color: isSelected ? AppColors.seed : AppColors.border,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            filter,
                            style: GoogleFonts.montserrat(
                              fontSize: 11.sp,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                              color: isSelected ? AppColors.surface : AppColors.textSecondary,
                              letterSpacing: 0.3,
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
            Text(
              filteredCount != null && filteredCount != totalCount
                  ? '$filteredCount of $totalCount Bookings'
                  : '$totalCount ${totalCount == 1 ? 'Booking' : 'Bookings'}',
              style: GoogleFonts.montserrat(
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 28.w,
            height: 28.w,
            child: const CircularProgressIndicator(
              strokeWidth: 2.6,
              color: AppColors.seed,
            ),
          ),
          SizedBox(height: 14.h),
          Text(
            'Loading tour bookings...',
            style: GoogleFonts.montserrat(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 40.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 76.w,
              height: 76.w,
              decoration: const BoxDecoration(color: AppColors.seedLightest, shape: BoxShape.circle),
              child: Center(
                child: HugeIcon(icon: HugeIcons.strokeRoundedBeach02, color: AppColors.seed, size: 36.sp),
              ),
            ),
            SizedBox(height: 18.h),
            Text(
              'No tour bookings yet',
              style: GoogleFonts.montserrat(
                fontSize: 17.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 6.h),
            Text(
              'Discover curated holiday destinations and book your next trip with ease.',
              style: GoogleFonts.montserrat(
                fontSize: 13.sp,
                color: AppColors.textSecondary,
                height: 1.45,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton.icon(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.pushNamed(context, AppRoutes.holidaySearchFormPage);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.seed,
                  foregroundColor: AppColors.surface,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
                ),
                icon: Icon(Icons.travel_explore_rounded, size: 19.sp),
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

  Widget _buildNoSearchResults(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 30.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 68.w,
              height: 68.w,
              decoration: const BoxDecoration(color: AppColors.borderLight, shape: BoxShape.circle),
              child: Icon(Icons.search_off_rounded, size: 32.sp, color: AppColors.textSecondary),
            ),
            SizedBox(height: 14.h),
            Text(
              'No matching bookings',
              style: GoogleFonts.montserrat(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              'Try adjusting your keywords or clearing selected filters.',
              style: GoogleFonts.montserrat(fontSize: 12.5.sp, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            TextButton(
              onPressed: () {
                _searchController.clear();
                _searchQueryNotifier.value = '';
                _selectedFilterNotifier.value = 'ALL';
              },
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
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 24.h),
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
              'Unable to load bookings',
              style: GoogleFonts.montserrat(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              message,
              style: GoogleFonts.montserrat(fontSize: 13.sp, color: AppColors.textSecondary, height: 1.4),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 22.h),
            ElevatedButton(
              onPressed: () => context.read<HolidayBloc>().add(const GetTourPackageBookingListEvent()),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                foregroundColor: AppColors.surface,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 12.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
              ),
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
