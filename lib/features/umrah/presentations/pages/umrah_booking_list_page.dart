import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/entities/umrah_booking_list_response_entities.dart';
import '../bloc/umrah_bloc.dart';
import '../widgets/umrah_booking_card.dart';
import '../widgets/umrah_booking_list_shimmer.dart';

class UmrahBookingListPage extends StatefulWidget {
  const UmrahBookingListPage({super.key});

  @override
  State<UmrahBookingListPage> createState() => _UmrahBookingListPageState();
}

class _UmrahBookingListPageState extends State<UmrahBookingListPage> {
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<String> _searchQueryNotifier = ValueNotifier<String>('');
  final ValueNotifier<String> _selectedFilterNotifier = ValueNotifier<String>('ALL');

  static const List<String> _filterTabs = ['ALL', 'CONFIRMED', 'PENDING', 'PROCESSING', 'CANCELLED'];

  @override
  void initState() {
    super.initState();
    context.read<UmrahBloc>().add(const GetUmrahBookingListEvent());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchQueryNotifier.dispose();
    _selectedFilterNotifier.dispose();
    super.dispose();
  }

  List<UmrahBookingListResponseDataEntities> _filterBookings(List<UmrahBookingListResponseDataEntities> bookings, String query, String filter) {
    final cleanQuery = query.toLowerCase().trim();
    final cleanFilter = filter.toUpperCase().trim();

    return bookings.where((item) {
      // Status filter
      if (cleanFilter != 'ALL') {
        final status = (item.status?.toString() ?? '').toUpperCase();
        if (cleanFilter == 'CONFIRMED') {
          final isConfirmed =
              status.contains('CONFIRMED') ||
              status.contains('APPROVED') ||
              status.contains('PAID') ||
              status.contains('SUCCESS') ||
              status.contains('COMPLETED');
          if (!isConfirmed) return false;
        } else if (cleanFilter == 'PENDING') {
          final isPending = status.contains('PENDING') || status.contains('HOLD') || status.contains('WAITING');
          if (!isPending) return false;
        } else if (cleanFilter == 'PROCESSING') {
          final isProcessing = status.contains('PROCESS') || status.contains('BOOKED');
          if (!isProcessing) return false;
        } else if (cleanFilter == 'CANCELLED') {
          final isCancelled = status.contains('CANCEL') || status.contains('REJECT') || status.contains('VOID');
          if (!isCancelled) return false;
        } else {
          if (!status.contains(cleanFilter)) return false;
        }
      }

      // Search query filter
      if (cleanQuery.isNotEmpty) {
        final pkg = item.packageName?.toString().toLowerCase() ?? '';
        final id = item.bookingId?.toString().toLowerCase() ?? '';
        final name = item.contactName?.toString().toLowerCase() ?? '';
        final email = item.contactEmail?.toString().toLowerCase() ?? '';

        final matches = pkg.contains(cleanQuery) || id.contains(cleanQuery) || name.contains(cleanQuery) || email.contains(cleanQuery);
        if (!matches) return false;
      }

      return true;
    }).toList();
  }

  List<UmrahBookingListResponseDataEntities> _sortBookings(List<UmrahBookingListResponseDataEntities> list) {
    // Reverse first as baseline so that newest inserted items (at the end of server list) come first
    final sorted = list.reversed.toList();
    sorted.sort((a, b) {
      // 1. Most recently updated first
      if (a.updatedAt != null && b.updatedAt != null) {
        final cmp = b.updatedAt!.compareTo(a.updatedAt!);
        if (cmp != 0) return cmp;
      } else if (b.updatedAt != null) {
        return 1;
      } else if (a.updatedAt != null) {
        return -1;
      }

      // 2. Most recently created first
      if (a.createdAt != null && b.createdAt != null) {
        final cmp = b.createdAt!.compareTo(a.createdAt!);
        if (cmp != 0) return cmp;
      } else if (b.createdAt != null) {
        return 1;
      } else if (a.createdAt != null) {
        return -1;
      }

      // 3. Higher numeric id first
      final aId = num.tryParse(a.id?.toString() ?? '');
      final bId = num.tryParse(b.id?.toString() ?? '');
      if (aId != null && bId != null && aId != bId) {
        return bId.compareTo(aId);
      }

      // 4. Higher numeric bookingId first
      final aBookingNum = num.tryParse(a.bookingId?.toString().replaceAll(RegExp(r'[^0-9]'), '') ?? '');
      final bBookingNum = num.tryParse(b.bookingId?.toString().replaceAll(RegExp(r'[^0-9]'), '') ?? '');
      if (aBookingNum != null && bBookingNum != null && aBookingNum != bBookingNum) {
        return bBookingNum.compareTo(aBookingNum);
      }

      // 5. BookingId as string descending
      final aBookingStr = a.bookingId?.toString() ?? '';
      final bBookingStr = b.bookingId?.toString() ?? '';
      if (aBookingStr.isNotEmpty && bBookingStr.isNotEmpty) {
        final cmp = bBookingStr.compareTo(aBookingStr);
        if (cmp != 0) return cmp;
      }

      return 0;
    });
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: const CustomAppBar(title: 'Umrah Bookings'),
      body: SafeArea(
        child: BlocBuilder<UmrahBloc, UmrahState>(
          builder: (context, state) {
            if (state is UmrahBookingListLoadingState) {
              return Column(
                children: [
                  _buildSearchAndFiltersHeader(enabled: false),
                  const Expanded(child: SingleChildScrollView(child: UmrahBookingListShimmer())),
                ],
              );
            } else if (state is UmrahBookingListFailureState) {
              return _buildErrorState(context, state.message);
            } else if (state is UmrahBookingListSuccessState) {
              final rawBookings = state.umrahBookingListEntities.data ?? [];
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
                              color: AppColors.seed,
                              onRefresh: () async {
                                context.read<UmrahBloc>().add(const GetUmrahBookingListEvent());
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
                                            child: UmrahBookingCard(booking: filteredList[index]),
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

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildSearchAndFiltersHeader({bool enabled = true, int? totalCount, int? filteredCount}) {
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
          // Search field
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
                contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                border: InputBorder.none,
                hintText: 'Search by package, booking ID, contact...',
                hintStyle: GoogleFonts.montserrat(fontSize: 12.5.sp, color: const Color(0xFF94A3B8), fontWeight: FontWeight.w400),
                prefixIcon: Icon(Icons.search_rounded, color: enabled ? AppColors.seed : const Color(0xFF94A3B8), size: 20.sp),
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
              ),
            ),
          ),
          SizedBox(height: 10.h),

          // Horizontal Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: ValueListenableBuilder<String>(
              valueListenable: _selectedFilterNotifier,
              builder: (context, activeFilter, _) {
                return Row(
                  children: _filterTabs.map((tab) {
                    final isSelected = activeFilter == tab;
                    final label = tab == 'ALL' ? 'All' : tab.toLowerCase().replaceFirst(tab[0].toLowerCase(), tab[0].toUpperCase());
                    return Padding(
                      padding: EdgeInsets.only(right: 8.w),
                      child: GestureDetector(
                        onTap: enabled
                            ? () {
                                _selectedFilterNotifier.value = tab;
                              }
                            : null,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.seed : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(color: isSelected ? AppColors.seed : const Color(0xFFE2E8F0), width: 1),
                            boxShadow: isSelected
                                ? [BoxShadow(color: AppColors.seed.withValues(alpha: 0.30), blurRadius: 6, offset: const Offset(0, 2))]
                                : null,
                          ),
                          child: Text(
                            label,
                            style: GoogleFonts.montserrat(
                              fontSize: 11.5.sp,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                              color: isSelected ? Colors.white : const Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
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
                    color: AppColors.seed.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: AppColors.seed.withValues(alpha: 0.20), width: 0.8),
                  ),
                  child: Text(
                    filteredCount != null && filteredCount != totalCount ? '$filteredCount of $totalCount found' : '$totalCount bookings',
                    style: GoogleFonts.montserrat(fontSize: 11.sp, fontWeight: FontWeight.w700, color: AppColors.seed),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: AppColors.seedLightest,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.seedLight, width: 2),
              ),
              child: Icon(Icons.mosque_outlined, size: 64.sp, color: AppColors.seed),
            ),
            SizedBox(height: 24.h),
            Text(
              'No Umrah Bookings Found',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              'You haven\'t made any Umrah bookings yet. Explore our verified packages and embark on your spiritual journey.',
              style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade600, height: 1.4),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                elevation: 0,
              ),
              icon: Icon(Icons.explore_outlined, color: Colors.white, size: 18.sp),
              label: Text(
                'Explore Umrah Packages',
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: Colors.white),
              ),
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.umrahPage);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoSearchResults(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 56.sp, color: Colors.grey.shade400),
            SizedBox(height: 14.h),
            Text(
              'No Matching Bookings',
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            SizedBox(height: 6.h),
            Text(
              'Try adjusting your search query or filter to find what you are looking for.',
              style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade600),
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
                'Clear Filters',
                style: TextStyle(color: AppColors.seed, fontWeight: FontWeight.w700, fontSize: 14.sp),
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
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, color: AppColors.seed, size: 56.sp),
            SizedBox(height: 16.h),
            Text(
              'Failed to Load Bookings',
              style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            SizedBox(height: 8.h),
            Text(
              message,
              style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
              ),
              onPressed: () {
                context.read<UmrahBloc>().add(const GetUmrahBookingListEvent());
              },
              child: Text(
                'Try Again',
                style: TextStyle(color: Colors.white, fontSize: 14.sp, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
