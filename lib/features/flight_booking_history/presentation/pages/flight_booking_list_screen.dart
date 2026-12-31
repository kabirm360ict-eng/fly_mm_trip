import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/widgets/navigation_service.dart';
import '../../../home/presentation/widgets/home_bottom_nav_bar.dart';
import '../../domain/entities/get_flight_booking_list_entities.dart';
import '../bloc/flight_booking_list_bloc.dart';
import '../utils/flight_booking_ui_helper.dart';
import '../widgets/booking_card.dart';

class FlightBookingListScreen extends StatefulWidget {
  final bool showBackButton;
  final bool fromBottomNav;
  const FlightBookingListScreen({super.key, this.showBackButton = true, this.fromBottomNav = false});

  @override
  State<FlightBookingListScreen> createState() => _FlightBookingListScreenState();
}

class _FlightBookingListScreenState extends State<FlightBookingListScreen> {
  Status? _selectedFilterStatus;

  @override
  void initState() {
    super.initState();
    context.read<FlightBookingListBloc>().add(const FetchFlightBookingListEvent());
  }

  @override
  void didUpdateWidget(covariant FlightBookingListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (AuthService.isLoggedIn) {
      context.read<FlightBookingListBloc>().add(const FetchFlightBookingListEvent());
    }
  }

  void _showStatusFilterBottomSheet() {
    HapticFeedback.selectionClick();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.58,
          maxChildSize: 0.88,
          minChildSize: 0.38,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                SizedBox(height: 10.h),
                Container(
                  width: 38.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
                SizedBox(height: 16.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Filter by Status',
                        style: GoogleFonts.montserrat(
                          fontSize: 16.5.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.2,
                        ),
                      ),
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(20.r),
                        child: Container(
                          width: 32.w,
                          height: 32.w,
                          decoration: const BoxDecoration(
                            color: AppColors.borderLight,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.close_rounded, color: AppColors.textSecondary, size: 18.sp),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 14.h),
                Divider(height: 1, thickness: 1, color: AppColors.borderLight),
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
                    itemCount: FlightBookingUiHelper.filterOptions.length,
                    separatorBuilder: (context, index) => SizedBox(height: 2.h),
                    itemBuilder: (context, index) {
                      final status = FlightBookingUiHelper.filterOptions[index];
                      final isSelected = _selectedFilterStatus == status;
                      final text = status == null ? 'All Bookings' : FlightBookingUiHelper.getStatusString(status);

                      return Material(
                        color: isSelected ? AppColors.seedLightest : Colors.transparent,
                        borderRadius: BorderRadius.circular(12.r),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12.r),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedFilterStatus = status);
                            Navigator.pop(context);
                            context.read<FlightBookingListBloc>().add(
                              FetchFlightBookingListEvent(status: status?.value, limit: 200),
                            );
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  text,
                                  style: GoogleFonts.montserrat(
                                    fontSize: 13.5.sp,
                                    color: isSelected ? AppColors.seed : AppColors.textPrimary,
                                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                  ),
                                ),
                                Icon(
                                  isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
                                  color: isSelected ? AppColors.seed : AppColors.border,
                                  size: 20.sp,
                                ),
                              ],
                            ),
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

  Widget _buildFilterBar(int count) {
    final hasFilter = _selectedFilterStatus != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 6.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$count ${count == 1 ? 'Booking' : 'Bookings'}',
            style: GoogleFonts.montserrat(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              letterSpacing: 0.3,
            ),
          ),
          Row(
            children: [
              if (hasFilter) ...[
                GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedFilterStatus = null);
                    context.read<FlightBookingListBloc>().add(const FetchFlightBookingListEvent());
                  },
                  child: Padding(
                    padding: EdgeInsets.only(right: 10.w),
                    child: Text(
                      'Clear',
                      style: GoogleFonts.montserrat(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.seed,
                      ),
                    ),
                  ),
                ),
              ],
              Material(
                color: hasFilter ? AppColors.seedLightest : AppColors.surface,
                borderRadius: BorderRadius.circular(20.r),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20.r),
                  onTap: _showStatusFilterBottomSheet,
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
                          size: 15.sp,
                          color: hasFilter ? AppColors.seed : AppColors.textPrimary,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          hasFilter ? FlightBookingUiHelper.getStatusString(_selectedFilterStatus!) : 'Filter',
                          style: GoogleFonts.montserrat(
                            fontSize: 12.sp,
                            color: hasFilter ? AppColors.seed : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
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

  List<GetFlightBookingListDataEntities> _filterBookings(List<GetFlightBookingListDataEntities> rawList) {
    if (_selectedFilterStatus == null) return rawList;
    return rawList.where((b) {
      if (_selectedFilterStatus == Status.CANCELLED || _selectedFilterStatus == Status.BOOKING_CANCELLED) {
        return b.status == Status.CANCELLED || b.status == Status.BOOKING_CANCELLED;
      }
      if (_selectedFilterStatus == Status.ON_HOLD || _selectedFilterStatus == Status.TICKET_HOLD) {
        return b.status == Status.ON_HOLD || b.status == Status.TICKET_HOLD;
      }
      return b.status == _selectedFilterStatus;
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
        appBar: CustomAppBar(title: 'Flight Bookings', showBackButton: widget.showBackButton),
        body: SafeArea(
          top: false,
          child: Stack(
            children: [
              Positioned.fill(
                child: BlocBuilder<FlightBookingListBloc, FlightBookingListState>(
                  builder: (context, state) {
                    Widget child;

                    if (state is FlightBookingListLoadingState ||
                        (state is! FlightBookingListSuccessState && state is! FlightBookingListFailureState)) {
                      child = KeyedSubtree(
                        key: const ValueKey('flight_list_loading'),
                        child: _buildLoadingState(),
                      );
                    } else if (state is FlightBookingListFailureState) {
                      child = KeyedSubtree(
                        key: const ValueKey('flight_list_error'),
                        child: _buildErrorState(state.message),
                      );
                    } else {
                      final dataList = _filterBookings((state as FlightBookingListSuccessState).flightBookingListEntities.data ?? []);

                      if (dataList.isEmpty && _selectedFilterStatus == null) {
                        child = KeyedSubtree(
                          key: const ValueKey('flight_list_empty'),
                          child: _buildEmptyState(false),
                        );
                      } else {
                        child = KeyedSubtree(
                          key: const ValueKey('flight_list_content'),
                          child: Column(
                            children: [
                              _buildFilterBar(dataList.length),
                              Expanded(
                                child: dataList.isEmpty
                                    ? _buildEmptyState(_selectedFilterStatus != null)
                                    : RefreshIndicator(
                                        color: AppColors.seed,
                                        onRefresh: () async {
                                          context.read<FlightBookingListBloc>().add(
                                            FetchFlightBookingListEvent(status: _selectedFilterStatus?.value, limit: 200),
                                          );
                                        },
                                        child: ListView.separated(
                                          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                                          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, widget.fromBottomNav ? 110.h : 24.h),
                                          itemCount: dataList.length,
                                          separatorBuilder: (context, index) => SizedBox(height: 12.h),
                                          itemBuilder: (context, index) => BookingCard(booking: dataList[index]),
                                        ),
                                      ),
                              ),
                            ],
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
              if (widget.fromBottomNav) const Positioned(left: 0, right: 0, bottom: 0, child: HomeBottomNavBar(currentIndex: 2)),
            ],
          ),
        ),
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
            'Loading bookings...',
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
              onPressed: () {
                context.read<FlightBookingListBloc>().add(
                  FetchFlightBookingListEvent(status: _selectedFilterStatus?.value),
                );
              },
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

  Widget _buildEmptyState(bool isFilterEmpty) {
    return RefreshIndicator(
      color: AppColors.seed,
      onRefresh: () async {
        context.read<FlightBookingListBloc>().add(
          FetchFlightBookingListEvent(status: _selectedFilterStatus?.value, limit: 200),
        );
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.58,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: 32.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72.w,
                height: 72.w,
                decoration: const BoxDecoration(color: AppColors.borderLight, shape: BoxShape.circle),
                child: Icon(Icons.flight_takeoff_rounded, size: 34.sp, color: AppColors.textSecondary),
              ),
              SizedBox(height: 16.h),
              Text(
                isFilterEmpty ? 'No matching bookings' : 'No flight bookings yet',
                style: GoogleFonts.montserrat(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                isFilterEmpty
                    ? 'Try clearing or switching the status filter.'
                    : 'Your booked flights and e-tickets will appear here.',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  fontSize: 13.sp,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
