import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/widgets/navigation_service.dart';
import '../../../home/presentation/widgets/home_bottom_nav_bar.dart';
import '../bloc/flight_booking_list_bloc.dart';
import '../../domain/entities/get_flight_booking_list_entities.dart';
import '../widgets/booking_card.dart';
import '../utils/flight_booking_ui_helper.dart';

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
    // if (!AuthService.isLoggedIn) {
    //   if (!widget.fromBottomNav) {
    //     WidgetsBinding.instance.addPostFrameCallback((_) {
    //       Navigator.pushReplacementNamed(
    //         context,
    //         AppRoutes.signIn,
    //         arguments: SignInPageArgs(targetRoute: AppRoutes.flightBookingListScreen),
    //       );
    //     });
    //   }
    //   return;
    // }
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
                      final isSelected = _selectedFilterStatus == status;
                      final text = status == null ? 'All Status' : FlightBookingUiHelper.getStatusString(status);

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedFilterStatus = status;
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

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          GestureDetector(
            onTap: _showStatusFilterBottomSheet,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  Icon(Icons.filter_list, size: 16, color: Colors.grey.shade700),
                  const SizedBox(width: 6),
                  Text(
                    _selectedFilterStatus == null ? 'Filter' : FlightBookingUiHelper.getStatusString(_selectedFilterStatus!),
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'Flight Bookings', showBackButton: widget.showBackButton),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: Column(
                children: [
                  _buildFilterBar(),
                  Expanded(
                    child: BlocBuilder<FlightBookingListBloc, FlightBookingListState>(
                      builder: (context, state) {
                        if (state is FlightBookingListLoadingState) {
                          return Center(child: AppLoader.showLoadingWidget(context));
                        } else if (state is FlightBookingListFailureState) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.error_outline, color: AppColors.seed, size: 60),
                                const SizedBox(height: 16),
                                Text(state.message, style: const TextStyle(fontSize: 16, color: Colors.black54)),
                                const SizedBox(height: 24),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.seed),
                                  onPressed: () {
                                    context.read<FlightBookingListBloc>().add(FetchFlightBookingListEvent(status: _selectedFilterStatus?.value));
                                  },
                                  child: const Text('Retry', style: TextStyle(color: Colors.white)),
                                ),
                              ],
                            ),
                          );
                        } else if (state is FlightBookingListSuccessState) {
                          final rawList = state.flightBookingListEntities.data ?? [];
                          final dataList = _selectedFilterStatus == null
                              ? rawList
                              : rawList.where((b) {
                                  if (_selectedFilterStatus == Status.CANCELLED || _selectedFilterStatus == Status.BOOKING_CANCELLED) {
                                    return b.status == Status.CANCELLED || b.status == Status.BOOKING_CANCELLED;
                                  }
                                  if (_selectedFilterStatus == Status.ON_HOLD || _selectedFilterStatus == Status.TICKET_HOLD) {
                                    return b.status == Status.ON_HOLD || b.status == Status.TICKET_HOLD;
                                  }
                                  return b.status == _selectedFilterStatus;
                                }).toList();

                          if (dataList.isEmpty) {
                            return _buildEmptyState(_selectedFilterStatus != null);
                          }

                          return RefreshIndicator(
                            color: AppColors.seed,
                            onRefresh: () async {
                              context.read<FlightBookingListBloc>().add(
                                FetchFlightBookingListEvent(status: _selectedFilterStatus?.value, limit: 200),
                              );
                            },
                            child: ListView.separated(
                              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, widget.fromBottomNav ? 110.h : 24.h),
                              itemCount: dataList.length,
                              separatorBuilder: (context, index) => const SizedBox(height: 16),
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
              ),
            ),
            if (widget.fromBottomNav) const Positioned(left: 0, right: 0, bottom: 16, child: HomeBottomNavBar(currentIndex: 1)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isFilterEmpty) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.6,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.flight_takeoff, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              isFilterEmpty ? 'No matching bookings' : 'No bookings found',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 8),
            Text(
              isFilterEmpty ? 'Try changing your status filter.' : 'Looks like you haven\'t booked any flights yet.',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}
