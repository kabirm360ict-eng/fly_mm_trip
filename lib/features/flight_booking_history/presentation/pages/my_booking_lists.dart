import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/widgets/navigation_service.dart';
import '../../../holiday/domain/entities/tour_package_booking_list_response_entities.dart';
import '../../../holiday/presentation/bloc/holiday_bloc.dart';
import '../../../holiday/presentation/widgets/tour_package_booking_card.dart';
import '../../../umrah/domain/entities/umrah_booking_list_response_entities.dart';
import '../../../umrah/presentations/bloc/umrah_bloc.dart';
import '../../../umrah/presentations/widgets/umrah_booking_card.dart';
import '../../../visa/domain/entities/visa_application_list_response_entities.dart';
import '../../../visa/presentation/bloc/visa_bloc.dart';
import '../../../visa/presentation/widgets/visa_application_card.dart';
import '../../domain/entities/get_flight_booking_list_entities.dart';
import '../bloc/flight_booking_list_bloc.dart';
import '../utils/flight_booking_ui_helper.dart';
import '../widgets/booking_card.dart';

enum BookingCategory { flight, visa, tour, umrah }

class MyBookingLists extends StatefulWidget {
  final bool showBackButton;
  final bool fromBottomNav;
  final BookingCategory initialCategory;

  const MyBookingLists({super.key, this.showBackButton = false, this.fromBottomNav = true, this.initialCategory = BookingCategory.flight});

  @override
  State<MyBookingLists> createState() => _MyBookingListsState();
}

class _MyBookingListsState extends State<MyBookingLists> {
  late BookingCategory _selectedCategory;
  late final PageController _pageController;

  // Flight filter state
  Status? _selectedFlightFilterStatus;

  // Visa filter state
  final TextEditingController _visaSearchController = TextEditingController();
  final ValueNotifier<String> _visaSearchQueryNotifier = ValueNotifier<String>('');
  final ValueNotifier<String> _visaSelectedFilterNotifier = ValueNotifier<String>('ALL');
  static const List<String> _visaFilterTabs = ['ALL', 'APPROVED', 'PROCESSING', 'PENDING', 'REJECTED'];

  // Tour filter state
  final TextEditingController _tourSearchController = TextEditingController();
  final ValueNotifier<String> _tourSearchQueryNotifier = ValueNotifier<String>('');
  final ValueNotifier<String> _tourSelectedFilterNotifier = ValueNotifier<String>('ALL');
  static const List<String> _tourFilterTabs = ['ALL', 'CONFIRMED', 'PENDING', 'PROCESSING', 'CANCELLED'];

  // Umrah filter state
  final TextEditingController _umrahSearchController = TextEditingController();
  final ValueNotifier<String> _umrahSearchQueryNotifier = ValueNotifier<String>('');
  final ValueNotifier<String> _umrahSelectedFilterNotifier = ValueNotifier<String>('ALL');
  static const List<String> _umrahFilterTabs = ['ALL', 'CONFIRMED', 'PENDING', 'PROCESSING', 'CANCELLED'];

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _pageController = PageController(initialPage: _selectedCategory.index);

    _fetchDataForCategory(_selectedCategory);
  }

  @override
  void didUpdateWidget(covariant MyBookingLists oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (AuthService.isLoggedIn) {
      _fetchDataForCategory(_selectedCategory);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _visaSearchController.dispose();
    _visaSearchQueryNotifier.dispose();
    _visaSelectedFilterNotifier.dispose();
    _tourSearchController.dispose();
    _tourSearchQueryNotifier.dispose();
    _tourSelectedFilterNotifier.dispose();
    _umrahSearchController.dispose();
    _umrahSearchQueryNotifier.dispose();
    _umrahSelectedFilterNotifier.dispose();
    super.dispose();
  }

  void _fetchDataForCategory(BookingCategory category) {
    if (!AuthService.isLoggedIn) return;
    if (category == BookingCategory.flight) {
      context.read<FlightBookingListBloc>().add(const FetchFlightBookingListEvent());
    } else if (category == BookingCategory.visa) {
      context.read<VisaBloc>().add(const VisaApplicationListEvent());
    } else if (category == BookingCategory.tour) {
      context.read<HolidayBloc>().add(const GetTourPackageBookingListEvent());
    } else if (category == BookingCategory.umrah) {
      context.read<UmrahBloc>().add(const GetUmrahBookingListEvent());
    }
  }

  void _onCategorySelected(BookingCategory category) {
    if (_selectedCategory == category) return;
    setState(() {
      _selectedCategory = category;
    });
    _pageController.animateToPage(category.index, duration: const Duration(milliseconds: 280), curve: Curves.easeInOutCubic);
    _fetchDataForCategory(category);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: CustomAppBar(title: 'My Bookings', showBackButton: widget.showBackButton),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _buildCategoryBar(),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  final cat = BookingCategory.values[index];
                  if (_selectedCategory != cat) {
                    setState(() {
                      _selectedCategory = cat;
                    });
                    _fetchDataForCategory(cat);
                  }
                },
                children: [
                  _buildFlightBookingsTab(),
                  // _buildPlaceholderTab(
                  //   categoryName: 'Hotel',
                  //   icon: HugeIcons.strokeRoundedBuilding03,
                  //   accentColor: const Color(0xFF2684FF),
                  //   description: 'Explore thousands of luxury and budget-friendly hotels at the best rates.',
                  //   buttonText: 'Search Hotels',
                  //   onButtonTap: () => Navigator.pushNamed(context, AppRoutes.hotelSearchFormPage),
                  // ),
                  _buildVisaApplicationsTab(),
                  _buildTourBookingsTab(),
                  _buildUmrahBookingsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // CATEGORY BAR
  // -------------------------------------------------------------
  Widget _buildCategoryBar() {
    final categories = [
      _CategoryMeta(category: BookingCategory.flight, label: 'Flight', icon: HugeIcons.strokeRoundedAirplane01, color: const Color(0xFFE52020)),
      _CategoryMeta(category: BookingCategory.visa, label: 'Visa', icon: HugeIcons.strokeRoundedPassport, color: const Color(0xFF00A86B)),
      _CategoryMeta(category: BookingCategory.tour, label: 'Tour', icon: HugeIcons.strokeRoundedBeach02, color: const Color(0xFFFA7B1E)),
      _CategoryMeta(category: BookingCategory.umrah, label: 'Umrah', icon: HugeIcons.strokeRoundedAlAqsaMosque, color: const Color(0xFF9D26FF)),
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 10.h),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE), width: 1.0)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          children: categories.map((meta) {
            final isSelected = _selectedCategory == meta.category;
            return Padding(
              padding: EdgeInsets.only(right: 8.w),
              child: GestureDetector(
                onTap: () => _onCategorySelected(meta.category),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeInOut,
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: isSelected ? meta.color : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(22.r),
                    border: Border.all(color: isSelected ? meta.color : const Color(0xFFE2E8F0), width: 1.2),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      HugeIcon(icon: meta.icon, color: isSelected ? Colors.white : const Color(0xFF64748B), size: 16.sp),
                      SizedBox(width: 6.w),
                      Text(
                        meta.label,
                        style: GoogleFonts.montserrat(
                          color: isSelected ? Colors.white : const Color(0xFF334155),
                          fontSize: 12.sp,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // TAB 1: FLIGHT BOOKINGS
  // -------------------------------------------------------------
  Widget _buildFlightBookingsTab() {
    return Column(
      children: [
        _buildFlightFilterBar(),
        Expanded(
          child: BlocBuilder<FlightBookingListBloc, FlightBookingListState>(
            builder: (context, state) {
              if (state is FlightBookingListLoadingState) {
                return Center(child: AppLoader.showLoadingWidget(context));
              } else if (state is FlightBookingListFailureState) {
                return _buildErrorState(
                  message: state.message,
                  onRetry: () {
                    context.read<FlightBookingListBloc>().add(FetchFlightBookingListEvent(status: _selectedFlightFilterStatus?.value));
                  },
                );
              } else if (state is FlightBookingListSuccessState) {
                final rawList = state.flightBookingListEntities.data ?? [];
                final dataList = _selectedFlightFilterStatus == null
                    ? rawList
                    : rawList.where((b) {
                        if (_selectedFlightFilterStatus == Status.CANCELLED || _selectedFlightFilterStatus == Status.BOOKING_CANCELLED) {
                          return b.status == Status.CANCELLED || b.status == Status.BOOKING_CANCELLED;
                        }
                        if (_selectedFlightFilterStatus == Status.ON_HOLD || _selectedFlightFilterStatus == Status.TICKET_HOLD) {
                          return b.status == Status.ON_HOLD || b.status == Status.TICKET_HOLD;
                        }
                        return b.status == _selectedFlightFilterStatus;
                      }).toList();

                if (dataList.isEmpty) {
                  return _buildFlightEmptyState(_selectedFlightFilterStatus != null);
                }

                return RefreshIndicator(
                  color: AppColors.seed,
                  onRefresh: () async {
                    context.read<FlightBookingListBloc>().add(FetchFlightBookingListEvent(status: _selectedFlightFilterStatus?.value, limit: 200));
                  },
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, widget.fromBottomNav ? 110.h : 24.h),
                    itemCount: dataList.length,
                    separatorBuilder: (context, index) => SizedBox(height: 14.h),
                    itemBuilder: (context, index) {
                      return BookingCard(booking: dataList[index]);
                    },
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFlightFilterBar() {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 6.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Flight Bookings',
            style: GoogleFonts.montserrat(fontSize: 14.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
          ),
          GestureDetector(
            onTap: _showFlightStatusFilterBottomSheet,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: Colors.grey.shade300),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 4, offset: const Offset(0, 2))],
              ),
              child: Row(
                children: [
                  Icon(Icons.filter_list_rounded, size: 16.sp, color: Colors.grey.shade700),
                  SizedBox(width: 6.w),
                  Text(
                    _selectedFlightFilterStatus == null ? 'Filter' : FlightBookingUiHelper.getStatusString(_selectedFlightFilterStatus!),
                    style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade800, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showFlightStatusFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Filter by Status',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
                          child: const Icon(Icons.close, color: Colors.black54, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(height: 1, thickness: 1, color: Color(0xFFEEEEEE)),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: FlightBookingUiHelper.filterOptions.length,
                    itemBuilder: (context, index) {
                      final status = FlightBookingUiHelper.filterOptions[index];
                      final isSelected = _selectedFlightFilterStatus == status;
                      final text = status == null ? 'All Status' : FlightBookingUiHelper.getStatusString(status);

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedFlightFilterStatus = status;
                          });
                          Navigator.pop(context);
                          context.read<FlightBookingListBloc>().add(FetchFlightBookingListEvent(status: status?.value, limit: 200));
                        },
                        child: Container(
                          color: Colors.transparent,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                text,
                                style: TextStyle(
                                  fontSize: 15,
                                  color: isSelected ? AppColors.seed : Colors.black87,
                                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                ),
                              ),
                              if (isSelected)
                                const Icon(Icons.radio_button_checked, color: AppColors.seed, size: 22)
                              else
                                Icon(Icons.radio_button_off, color: Colors.grey.shade300, size: 22),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildFlightEmptyState(bool isFilterEmpty) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.55,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: 28.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(22.r),
              decoration: BoxDecoration(color: const Color(0xFFE52020).withValues(alpha: 0.08), shape: BoxShape.circle),
              child: Icon(Icons.flight_takeoff_rounded, size: 56.sp, color: const Color(0xFFE52020)),
            ),
            SizedBox(height: 18.h),
            Text(
              isFilterEmpty ? 'No matching flight bookings' : 'No flight bookings yet',
              style: GoogleFonts.montserrat(fontSize: 17.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
            ),
            SizedBox(height: 8.h),
            Text(
              isFilterEmpty
                  ? 'Try selecting a different status filter above.'
                  : 'Book flights with top airlines and view all your e-tickets and itineraries here.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade600, height: 1.4),
            ),
            if (!isFilterEmpty) ...[
              SizedBox(height: 20.h),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.seed,
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                  elevation: 0,
                ),
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.flightSearchFormPage);
                },
                icon: const Icon(Icons.search_rounded, color: Colors.white, size: 18),
                label: Text(
                  'Search Flights',
                  style: GoogleFonts.montserrat(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.white),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // TAB 2: VISA APPLICATIONS
  // -------------------------------------------------------------
  Widget _buildTabLoadingState(String label) {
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
            label,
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

  Widget _buildVisaApplicationsTab() {
    return BlocBuilder<VisaBloc, VisaState>(
      buildWhen: (previous, current) =>
          current is VisaApplicationListLoadingState || current is VisaApplicationListSuccessState || current is VisaApplicationListFailureState,
      builder: (context, state) {
        if (state is VisaApplicationListLoadingState ||
            (state is! VisaApplicationListSuccessState && state is! VisaApplicationListFailureState)) {
          return _buildTabLoadingState('Loading applications...');
        } else if (state is VisaApplicationListFailureState) {
          return _buildErrorState(
            message: state.message,
            onRetry: () {
              context.read<VisaBloc>().add(const VisaApplicationListEvent());
            },
          );
        } else if (state is VisaApplicationListSuccessState) {
          final rawApplications = state.visaApplicationListResponseEntities.data ?? [];
          final allApplications = _sortVisaApplications(rawApplications);

          if (allApplications.isEmpty) {
            return _buildVisaEmptyState();
          }

          return ValueListenableBuilder<String>(
            valueListenable: _visaSearchQueryNotifier,
            builder: (context, searchQuery, _) {
              return ValueListenableBuilder<String>(
                valueListenable: _visaSelectedFilterNotifier,
                builder: (context, selectedFilter, _) {
                  final filteredList = _filterVisaApplications(allApplications, searchQuery, selectedFilter);

                  return RefreshIndicator(
                    color: const Color(0xFF00A86B),
                    onRefresh: () async {
                      context.read<VisaBloc>().add(const VisaApplicationListEvent());
                    },
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(
                          child: _buildVisaSearchAndFiltersHeader(
                            enabled: true,
                            totalCount: allApplications.length,
                            filteredCount: filteredList.length,
                          ),
                        ),
                        if (filteredList.isEmpty)
                          SliverFillRemaining(hasScrollBody: false, child: _buildVisaNoSearchResults())
                        else
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, widget.fromBottomNav ? 110.h : 28.h),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate((context, index) {
                                return Padding(
                                  padding: EdgeInsets.only(bottom: 14.h),
                                  child: VisaApplicationCard(application: filteredList[index]),
                                );
                              }, childCount: filteredList.length),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildVisaSearchAndFiltersHeader({bool enabled = true, int? totalCount, int? filteredCount}) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 10.h),
      margin: EdgeInsets.only(bottom: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search field
          Container(
            height: 44.h,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: TextField(
              controller: _visaSearchController,
              enabled: enabled,
              onChanged: (val) => _visaSearchQueryNotifier.value = val,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                border: InputBorder.none,
                hintText: 'Search by country, reference, email...',
                hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 13.sp),
                prefixIcon: Icon(Icons.search_rounded, color: enabled ? const Color(0xFF00A86B) : Colors.grey.shade500, size: 20.sp),
                suffixIcon: ValueListenableBuilder<String>(
                  valueListenable: _visaSearchQueryNotifier,
                  builder: (context, query, _) {
                    if (query.isEmpty) return const SizedBox.shrink();
                    return IconButton(
                      icon: Icon(Icons.clear_rounded, size: 18.sp, color: Colors.grey.shade600),
                      onPressed: () {
                        _visaSearchController.clear();
                        _visaSearchQueryNotifier.value = '';
                      },
                    );
                  },
                ),
              ),
            ),
          ),
          SizedBox(height: 12.h),

          // Horizontal Filter Chips
          ValueListenableBuilder<String>(
            valueListenable: _visaSelectedFilterNotifier,
            builder: (context, selectedFilter, _) {
              return SizedBox(
                height: 34.h,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _visaFilterTabs.length,
                  separatorBuilder: (context, index) => SizedBox(width: 8.w),
                  itemBuilder: (context, index) {
                    final tab = _visaFilterTabs[index];
                    final isSelected = selectedFilter == tab;
                    return GestureDetector(
                      onTap: enabled ? () => _visaSelectedFilterNotifier.value = tab : null,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF00A86B) : const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(18.r),
                          border: Border.all(color: isSelected ? const Color(0xFF00A86B) : Colors.grey.shade200),
                        ),
                        child: Center(
                          child: Text(
                            tab,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected ? Colors.white : Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  List<VisaApplicationListResponseDataEntities> _filterVisaApplications(
    List<VisaApplicationListResponseDataEntities> applications,
    String query,
    String filter,
  ) {
    final cleanQuery = query.toLowerCase().trim();
    final cleanFilter = filter.toUpperCase().trim();

    return applications.where((item) {
      if (cleanFilter != 'ALL') {
        final status = (item.type?.toString() ?? '').toUpperCase();
        if (cleanFilter == 'PENDING') {
          // fresh submissions fall under pending
        } else if (!status.contains(cleanFilter)) {
          // filter matching
        }
      }

      if (cleanQuery.isNotEmpty) {
        final country = item.countryName?.toString().toLowerCase() ?? '';
        final type = item.type?.toString().toLowerCase() ?? '';
        final bookingRef = item.bookingRef?.toString().toLowerCase() ?? '';
        final id = item.id?.toString().toLowerCase() ?? '';
        final email = item.contactEmail?.toString().toLowerCase() ?? '';
        final phone = item.contactNumber?.toString().toLowerCase() ?? '';

        final matches =
            country.contains(cleanQuery) ||
            type.contains(cleanQuery) ||
            bookingRef.contains(cleanQuery) ||
            id.contains(cleanQuery) ||
            email.contains(cleanQuery) ||
            phone.contains(cleanQuery);

        if (!matches) return false;
      }

      return true;
    }).toList();
  }

  List<VisaApplicationListResponseDataEntities> _sortVisaApplications(List<VisaApplicationListResponseDataEntities> list) {
    final sorted = list.toList();
    sorted.sort((a, b) {
      if (a.applicationDate != null && b.applicationDate != null) {
        final cmp = b.applicationDate!.compareTo(a.applicationDate!);
        if (cmp != 0) return cmp;
      } else if (b.applicationDate != null) {
        return 1;
      } else if (a.applicationDate != null) {
        return -1;
      }

      final aId = num.tryParse(a.id?.toString() ?? '');
      final bId = num.tryParse(b.id?.toString() ?? '');
      if (aId != null && bId != null && aId != bId) {
        return bId.compareTo(aId);
      }

      return 0;
    });
    return sorted;
  }

  Widget _buildVisaEmptyState() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.55,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: 28.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(22.r),
              decoration: BoxDecoration(color: const Color(0xFF00A86B).withValues(alpha: 0.08), shape: BoxShape.circle),
              child: HugeIcon(icon: HugeIcons.strokeRoundedPassport, color: const Color(0xFF00A86B), size: 52.sp),
            ),
            SizedBox(height: 18.h),
            Text(
              'No Visa Applications Found',
              style: GoogleFonts.montserrat(fontSize: 17.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
            ),
            SizedBox(height: 8.h),
            Text(
              'You have not applied for any visas yet. Explore top destinations and get your visa processed effortlessly.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, color: const Color(0xFF64748B), height: 1.45),
            ),
            SizedBox(height: 22.h),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00A86B),
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                elevation: 0,
              ),
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.visaSearchFormPage);
              },
              child: Text(
                'Explore Visa Services',
                style: GoogleFonts.montserrat(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisaNoSearchResults() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 30.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 52.sp, color: Colors.grey.shade400),
            SizedBox(height: 12.h),
            Text(
              'No matching applications',
              style: GoogleFonts.montserrat(fontSize: 15.sp, fontWeight: FontWeight.w600, color: const Color(0xFF334155)),
            ),
            SizedBox(height: 6.h),
            Text(
              'Try adjusting your search query or reset the filter tab.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade600),
            ),
            SizedBox(height: 16.h),
            OutlinedButton.icon(
              onPressed: () {
                _visaSearchController.clear();
                _visaSearchQueryNotifier.value = '';
                _visaSelectedFilterNotifier.value = 'ALL';
              },
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Reset Filter'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF00A86B),
                side: const BorderSide(color: Color(0xFF00A86B)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // TAB 3: TOUR BOOKINGS
  // -------------------------------------------------------------
  Widget _buildTourBookingsTab() {
    return BlocBuilder<HolidayBloc, HolidayState>(
      buildWhen: (previous, current) =>
          current is TourPackageBookingListLoadingState ||
          current is TourPackageBookingListSuccessState ||
          current is TourPackageBookingListFailureState,
      builder: (context, state) {
        if (state is TourPackageBookingListLoadingState ||
            (state is! TourPackageBookingListSuccessState && state is! TourPackageBookingListFailureState)) {
          return _buildTabLoadingState('Loading tour bookings...');
        } else if (state is TourPackageBookingListFailureState) {
          return _buildErrorState(
            message: state.message,
            onRetry: () {
              context.read<HolidayBloc>().add(const GetTourPackageBookingListEvent());
            },
          );
        } else if (state is TourPackageBookingListSuccessState) {
          final rawBookings = state.response.data ?? [];
          final allBookings = _sortTourBookings(rawBookings);

          if (allBookings.isEmpty) {
            return _buildTourEmptyState();
          }

          return ValueListenableBuilder<String>(
            valueListenable: _tourSearchQueryNotifier,
            builder: (context, searchQuery, _) {
              return ValueListenableBuilder<String>(
                valueListenable: _tourSelectedFilterNotifier,
                builder: (context, selectedFilter, _) {
                  final filteredList = _filterTourBookings(allBookings, searchQuery, selectedFilter);

                  return RefreshIndicator(
                    color: const Color(0xFFFA7B1E),
                    onRefresh: () async {
                      context.read<HolidayBloc>().add(const GetTourPackageBookingListEvent());
                    },
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(
                          child: _buildTourSearchAndFiltersHeader(enabled: true, totalCount: allBookings.length, filteredCount: filteredList.length),
                        ),
                        if (filteredList.isEmpty)
                          SliverFillRemaining(hasScrollBody: false, child: _buildTourNoSearchResults())
                        else
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, widget.fromBottomNav ? 110.h : 28.h),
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
                  );
                },
              );
            },
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildTourSearchAndFiltersHeader({bool enabled = true, int? totalCount, int? filteredCount}) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 10.h),
      margin: EdgeInsets.only(bottom: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search field
          Container(
            height: 44.h,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: TextField(
              controller: _tourSearchController,
              enabled: enabled,
              onChanged: (val) => _tourSearchQueryNotifier.value = val,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                border: InputBorder.none,
                hintText: 'Search by title, reference, contact...',
                hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 13.sp),
                prefixIcon: Icon(Icons.search_rounded, color: enabled ? const Color(0xFFFA7B1E) : Colors.grey.shade500, size: 20.sp),
                suffixIcon: ValueListenableBuilder<String>(
                  valueListenable: _tourSearchQueryNotifier,
                  builder: (context, query, _) {
                    if (query.isEmpty) return const SizedBox.shrink();
                    return IconButton(
                      icon: Icon(Icons.clear_rounded, size: 18.sp, color: Colors.grey.shade600),
                      onPressed: () {
                        _tourSearchController.clear();
                        _tourSearchQueryNotifier.value = '';
                      },
                    );
                  },
                ),
              ),
            ),
          ),
          SizedBox(height: 12.h),

          // Horizontal Filter Chips
          ValueListenableBuilder<String>(
            valueListenable: _tourSelectedFilterNotifier,
            builder: (context, selectedFilter, _) {
              return SizedBox(
                height: 34.h,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _tourFilterTabs.length,
                  separatorBuilder: (context, index) => SizedBox(width: 8.w),
                  itemBuilder: (context, index) {
                    final tab = _tourFilterTabs[index];
                    final isSelected = selectedFilter == tab;
                    return GestureDetector(
                      onTap: enabled ? () => _tourSelectedFilterNotifier.value = tab : null,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFFA7B1E) : const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(18.r),
                          border: Border.all(color: isSelected ? const Color(0xFFFA7B1E) : Colors.grey.shade200),
                        ),
                        child: Center(
                          child: Text(
                            tab,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected ? Colors.white : Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  List<TourPackageBookingListResponseDataEntities> _filterTourBookings(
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

  List<TourPackageBookingListResponseDataEntities> _sortTourBookings(List<TourPackageBookingListResponseDataEntities> list) {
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

  Widget _buildTourEmptyState() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.55,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: 28.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(22.r),
              decoration: BoxDecoration(color: const Color(0xFFFA7B1E).withValues(alpha: 0.08), shape: BoxShape.circle),
              child: HugeIcon(icon: HugeIcons.strokeRoundedBeach02, color: const Color(0xFFFA7B1E), size: 52.sp),
            ),
            SizedBox(height: 18.h),
            Text(
              'No Tour Bookings Found',
              style: GoogleFonts.montserrat(fontSize: 17.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
            ),
            SizedBox(height: 8.h),
            Text(
              'You have not booked any tour packages yet. Discover tailor-made holiday destinations and unforgettable experiences!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, color: const Color(0xFF64748B), height: 1.45),
            ),
            SizedBox(height: 22.h),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFA7B1E),
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                elevation: 0,
              ),
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.holidaySearchListPage);
              },
              child: Text(
                'Explore Tour Packages',
                style: GoogleFonts.montserrat(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTourNoSearchResults() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 30.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 52.sp, color: Colors.grey.shade400),
            SizedBox(height: 12.h),
            Text(
              'No matching bookings',
              style: GoogleFonts.montserrat(fontSize: 15.sp, fontWeight: FontWeight.w600, color: const Color(0xFF334155)),
            ),
            SizedBox(height: 6.h),
            Text(
              'Try adjusting your search query or reset the filter tab.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade600),
            ),
            SizedBox(height: 16.h),
            OutlinedButton.icon(
              onPressed: () {
                _tourSearchController.clear();
                _tourSearchQueryNotifier.value = '';
                _tourSelectedFilterNotifier.value = 'ALL';
              },
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Reset Filter'),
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
  // TAB 5: UMRAH BOOKINGS
  // -------------------------------------------------------------
  Widget _buildUmrahBookingsTab() {
    return BlocBuilder<UmrahBloc, UmrahState>(
      builder: (context, state) {
        if (state is UmrahBookingListLoadingState ||
            (state is! UmrahBookingListSuccessState && state is! UmrahBookingListFailureState)) {
          return _buildTabLoadingState('Loading umrah bookings...');
        } else if (state is UmrahBookingListFailureState) {
          return _buildErrorState(
            message: state.message,
            onRetry: () {
              context.read<UmrahBloc>().add(const GetUmrahBookingListEvent());
            },
          );
        } else if (state is UmrahBookingListSuccessState) {
          final rawBookings = state.umrahBookingListEntities.data ?? [];
          final allBookings = _sortUmrahBookings(rawBookings);

          if (allBookings.isEmpty) {
            return _buildUmrahEmptyState();
          }

          return ValueListenableBuilder<String>(
            valueListenable: _umrahSearchQueryNotifier,
            builder: (context, searchQuery, _) {
              return ValueListenableBuilder<String>(
                valueListenable: _umrahSelectedFilterNotifier,
                builder: (context, selectedFilter, _) {
                  final filteredList = _filterUmrahBookings(allBookings, searchQuery, selectedFilter);

                  return RefreshIndicator(
                    color: AppColors.seed,
                    onRefresh: () async {
                      context.read<UmrahBloc>().add(const GetUmrahBookingListEvent());
                    },
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(
                          child: _buildUmrahSearchAndFiltersHeader(enabled: true, totalCount: allBookings.length, filteredCount: filteredList.length),
                        ),
                        if (filteredList.isEmpty)
                          SliverFillRemaining(hasScrollBody: false, child: _buildUmrahNoSearchResults())
                        else
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, widget.fromBottomNav ? 110.h : 28.h),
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
                  );
                },
              );
            },
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildUmrahSearchAndFiltersHeader({bool enabled = true, int? totalCount, int? filteredCount}) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 10.h),
      margin: EdgeInsets.only(bottom: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search field
          Container(
            height: 44.h,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: TextField(
              controller: _umrahSearchController,
              enabled: enabled,
              onChanged: (val) => _umrahSearchQueryNotifier.value = val,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                border: InputBorder.none,
                hintText: 'Search by package, booking ID, contact...',
                hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 13.sp),
                prefixIcon: Icon(Icons.search_rounded, color: Colors.grey.shade500, size: 20.sp),
                suffixIcon: _umrahSearchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear_rounded, size: 18.sp, color: Colors.grey.shade600),
                        onPressed: () {
                          _umrahSearchController.clear();
                          _umrahSearchQueryNotifier.value = '';
                        },
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(height: 12.h),

          // Horizontal Filter Chips
          ValueListenableBuilder<String>(
            valueListenable: _umrahSelectedFilterNotifier,
            builder: (context, selectedFilter, _) {
              return SizedBox(
                height: 34.h,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _umrahFilterTabs.length,
                  separatorBuilder: (context, index) => SizedBox(width: 8.w),
                  itemBuilder: (context, index) {
                    final tab = _umrahFilterTabs[index];
                    final isSelected = selectedFilter == tab;
                    return GestureDetector(
                      onTap: enabled ? () => _umrahSelectedFilterNotifier.value = tab : null,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF9D26FF) : const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(18.r),
                          border: Border.all(color: isSelected ? const Color(0xFF9D26FF) : Colors.grey.shade200),
                        ),
                        child: Center(
                          child: Text(
                            tab,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected ? Colors.white : Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  List<UmrahBookingListResponseDataEntities> _filterUmrahBookings(List<UmrahBookingListResponseDataEntities> bookings, String query, String filter) {
    final cleanQuery = query.toLowerCase().trim();
    final cleanFilter = filter.toUpperCase().trim();

    return bookings.where((item) {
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

  List<UmrahBookingListResponseDataEntities> _sortUmrahBookings(List<UmrahBookingListResponseDataEntities> list) {
    final sorted = list.reversed.toList();
    sorted.sort((a, b) {
      if (a.updatedAt != null && b.updatedAt != null) {
        final cmp = b.updatedAt!.compareTo(a.updatedAt!);
        if (cmp != 0) return cmp;
      } else if (b.updatedAt != null) {
        return 1;
      } else if (a.updatedAt != null) {
        return -1;
      }

      if (a.createdAt != null && b.createdAt != null) {
        final cmp = b.createdAt!.compareTo(a.createdAt!);
        if (cmp != 0) return cmp;
      } else if (b.createdAt != null) {
        return 1;
      } else if (a.createdAt != null) {
        return -1;
      }

      final aId = num.tryParse(a.id?.toString() ?? '');
      final bId = num.tryParse(b.id?.toString() ?? '');
      if (aId != null && bId != null && aId != bId) {
        return bId.compareTo(aId);
      }

      final aBookingNum = num.tryParse(a.bookingId?.toString().replaceAll(RegExp(r'[^0-9]'), '') ?? '');
      final bBookingNum = num.tryParse(b.bookingId?.toString().replaceAll(RegExp(r'[^0-9]'), '') ?? '');
      if (aBookingNum != null && bBookingNum != null && aBookingNum != bBookingNum) {
        return bBookingNum.compareTo(aBookingNum);
      }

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

  Widget _buildUmrahEmptyState() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.55,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: 28.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(22.r),
              decoration: BoxDecoration(color: const Color(0xFF9D26FF).withValues(alpha: 0.08), shape: BoxShape.circle),
              child: HugeIcon(icon: HugeIcons.strokeRoundedAlAqsaMosque, color: const Color(0xFF9D26FF), size: 52.sp),
            ),
            SizedBox(height: 18.h),
            Text(
              'No Umrah Bookings Found',
              style: GoogleFonts.montserrat(fontSize: 17.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
            ),
            SizedBox(height: 8.h),
            Text(
              'You have not booked any Umrah packages yet. Explore our curated packages with complete spiritual convenience.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade600, height: 1.4),
            ),
            SizedBox(height: 20.h),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9D26FF),
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                elevation: 0,
              ),
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.umrahPage);
              },
              icon: const Icon(Icons.explore_outlined, color: Colors.white, size: 18),
              label: Text(
                'Explore Umrah Packages',
                style: GoogleFonts.montserrat(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUmrahNoSearchResults() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 52.sp, color: Colors.grey.shade400),
            SizedBox(height: 12.h),
            Text(
              'No matching Umrah bookings',
              style: GoogleFonts.montserrat(fontSize: 16.sp, fontWeight: FontWeight.w600, color: Colors.black87),
            ),
            SizedBox(height: 6.h),
            Text(
              'Try clearing your search query or choosing another status tab.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade600),
            ),
            SizedBox(height: 16.h),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF9D26FF),
                side: const BorderSide(color: Color(0xFF9D26FF)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
              ),
              onPressed: () {
                _umrahSearchController.clear();
                _umrahSearchQueryNotifier.value = '';
                _umrahSelectedFilterNotifier.value = 'ALL';
              },
              child: const Text('Reset Filters'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState({required String message, required VoidCallback onRetry}) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 28.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, color: AppColors.seed, size: 54),
            SizedBox(height: 14.h),
            Text(
              'Failed to load bookings',
              style: GoogleFonts.montserrat(fontSize: 16.sp, fontWeight: FontWeight.w700, color: Colors.black87),
            ),
            SizedBox(height: 6.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade600),
            ),
            SizedBox(height: 20.h),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
              ),
              onPressed: onRetry,
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryMeta {
  final BookingCategory category;
  final String label;
  final List<List<dynamic>> icon;
  final Color color;

  const _CategoryMeta({required this.category, required this.label, required this.icon, required this.color});
}
