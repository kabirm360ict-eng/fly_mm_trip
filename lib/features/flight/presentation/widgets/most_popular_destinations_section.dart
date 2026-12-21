import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../../../../core/widgets/booking_countdown_service.dart';
import '../bloc/flight_search/flight_search_bloc.dart';

class PopularFlightRoutes extends StatefulWidget {
  final String title;
  final ValueNotifier<DateTime>? departureDateNotifier;
  final DateTime? defaultDepartureDate;
  final void Function(String fromCode, String toCode, String toCityName)? onRouteSelected;

  const PopularFlightRoutes({
    super.key,
    this.title = "Popular Flight Routes",
    this.departureDateNotifier,
    this.defaultDepartureDate,
    this.onRouteSelected,
  });

  @override
  State<PopularFlightRoutes> createState() => _PopularFlightRoutesState();
}

class _PopularFlightRoutesState extends State<PopularFlightRoutes> {
  int _selectedTab = 0; // 0: Domestic, 1: International
  late PageController _pageController;
  Timer? _timer;
  int _currentPage = 2;

  static final List<_PopularFlightDestination> _domesticRoutes = [
    _PopularFlightDestination(
      title: 'Chittagong',
      subtitle: 'DAC - CGP',
      tourCountText: 'Book Flight',
      assetPath: AppImages.routeChittagong,
      fromCode: 'DAC',
      airportCode: 'CGP',
      cityName: 'Chittagong',
    ),
    _PopularFlightDestination(
      title: 'Sylhet',
      subtitle: 'DAC - ZYL',
      tourCountText: 'Book Flight',
      assetPath: AppImages.routeSylhet,
      fromCode: 'DAC',
      airportCode: 'ZYL',
      cityName: 'Sylhet',
    ),
    _PopularFlightDestination(
      title: "Cox's Bazar",
      subtitle: 'DAC - CXB',
      tourCountText: 'Book Flight',
      assetPath: AppImages.routeCoxsBazar,
      fromCode: 'DAC',
      airportCode: 'CXB',
      cityName: "Cox's Bazar",
    ),
    _PopularFlightDestination(
      title: 'Saidpur',
      subtitle: 'DAC - SPD',
      tourCountText: 'Book Flight',
      assetPath: AppImages.routeSaidpur,
      fromCode: 'DAC',
      airportCode: 'SPD',
      cityName: 'Saidpur',
    ),
    _PopularFlightDestination(
      title: 'Barisal',
      subtitle: 'DAC - BZL',
      tourCountText: 'Book Flight',
      assetPath: AppImages.routeBarisal,
      fromCode: 'DAC',
      airportCode: 'BZL',
      cityName: 'Barisal',
    ),
  ];

  static final List<_PopularFlightDestination> _internationalRoutes = [
    _PopularFlightDestination(
      title: 'New York',
      subtitle: 'DAC - JFK',
      tourCountText: 'Book Flight',
      assetPath: AppImages.routeNewYork,
      fromCode: 'DAC',
      airportCode: 'JFK',
      cityName: 'New York',
    ),
    _PopularFlightDestination(
      title: 'Dubai',
      subtitle: 'DAC - DXB',
      tourCountText: 'Book Flight',
      assetPath: AppImages.routeDubai,
      fromCode: 'DAC',
      airportCode: 'DXB',
      cityName: 'Dubai',
    ),
    _PopularFlightDestination(
      title: 'Washington',
      subtitle: 'DAC - IAD',
      tourCountText: 'Book Flight',
      assetPath: AppImages.routeWashington,
      fromCode: 'DAC',
      airportCode: 'IAD',
      cityName: 'Washington',
    ),
    _PopularFlightDestination(
      title: 'London',
      subtitle: 'DAC - LHR',
      tourCountText: 'Book Flight',
      assetPath: AppImages.routeLondon,
      fromCode: 'DAC',
      airportCode: 'LHR',
      cityName: 'London',
    ),
    _PopularFlightDestination(
      title: 'Medina',
      subtitle: 'DAC - MED',
      tourCountText: 'Book Flight',
      assetPath: AppImages.routeMedina,
      fromCode: 'DAC',
      airportCode: 'MED',
      cityName: 'Medina',
    ),
    _PopularFlightDestination(
      title: 'Colombo',
      subtitle: 'DAC - CMB',
      tourCountText: 'Book Flight',
      assetPath: AppImages.routeColombo,
      fromCode: 'DAC',
      airportCode: 'CMB',
      cityName: 'Colombo',
    ),
    _PopularFlightDestination(
      title: 'Delhi',
      subtitle: 'DAC - DEL',
      tourCountText: 'Book Flight',
      assetPath: AppImages.routeDelhi,
      fromCode: 'DAC',
      airportCode: 'DEL',
      cityName: 'Delhi',
    ),
    _PopularFlightDestination(
      title: 'Bangkok',
      subtitle: 'DAC - BKK',
      tourCountText: 'Book Flight',
      assetPath: AppImages.routeBangkok,
      fromCode: 'DAC',
      airportCode: 'BKK',
      cityName: 'Bangkok',
    ),
  ];

  List<_PopularFlightDestination> get _currentList => _selectedTab == 0 ? _domesticRoutes : _internationalRoutes;

  @override
  void initState() {
    super.initState();
    _currentPage = _currentList.isNotEmpty ? (_currentList.length ~/ 2) : 0;
    _pageController = PageController(viewportFraction: 0.44, initialPage: _currentPage);
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 4), (Timer timer) {
      if (!mounted || _currentList.isEmpty) return;
      if (_currentPage < _currentList.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }

      if (_pageController.hasClients) {
        _pageController.animateToPage(_currentPage, duration: const Duration(milliseconds: 650), curve: Curves.easeInOutCubic);
      }
    });
  }

  void _onTabChanged(int tabIndex) {
    if (_selectedTab == tabIndex) return;
    final nextList = tabIndex == 0 ? _domesticRoutes : _internationalRoutes;
    final initialPage = nextList.isNotEmpty ? (nextList.length ~/ 2) : 0;
    setState(() {
      _selectedTab = tabIndex;
      _currentPage = initialPage;
    });

    _pageController.dispose();
    _pageController = PageController(viewportFraction: 0.44, initialPage: initialPage);
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _onDestinationTap(_PopularFlightDestination destination) {
    widget.onRouteSelected?.call(destination.fromCode, destination.airportCode, destination.cityName);

    final bloc = context.read<FlightSearchBloc>();
    final fromCode = destination.fromCode;
    final departureDate = widget.departureDateNotifier?.value ?? widget.defaultDepartureDate ?? DateTime.now().add(const Duration(days: 1));

    bloc.add(
      GetFlightSearchEvent(
        tripType: 0,
        fromCode: fromCode,
        toCode: destination.airportCode,
        departureDate: departureDate,
        returnDate: null,
        multiCityLegs: const [],
        adults: 1,
        children: 0,
        infants: 0,
        seatClass: "Economy",
        childAges: const [],
        fareType: "Regular Fare",
      ),
    );

    BookingCountdownService.instance.stop();
    Navigator.pushNamed(context, AppRoutes.flightSearchResultPage);
  }

  @override
  Widget build(BuildContext context) {
    final list = _currentList;
    if (list.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Section Header Row with Domestic / International Toggle
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 18.w),
          child: Column(
            children: [
              Text(
                widget.title,
                style: GoogleFonts.montserrat(color: const Color(0xFF0F172A), fontSize: 16.sp, fontWeight: FontWeight.bold, letterSpacing: -0.3),
              ),
              SizedBox(height: 3.h),
              Text(
                "Your journey our promise",
                style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
        SizedBox(height: 14.h),
        _buildToggleSwitch(),
        SizedBox(height: 14.h),

        // True 3D Overlapping Coverflow Carousel matching home_popular_destinations
        SizedBox(
          width: double.infinity,
          height: 205.h,
          child: AnimatedBuilder(
            animation: _pageController,
            builder: (context, _) {
              final double page = (_pageController.hasClients && _pageController.position.haveDimensions)
                  ? (_pageController.page ?? _currentPage.toDouble())
                  : _currentPage.toDouble();

              return _buildCoverflow(context, page, list);
            },
          ),
        ),

        SizedBox(height: 10.h),

        // Modern Pill Dots Indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(list.length, (index) {
            bool isActive = _currentPage == index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: EdgeInsets.symmetric(horizontal: 2.5.w),
              width: isActive ? 16.w : 5.w,
              height: 4.5.h,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(3.r), color: isActive ? AppColors.seed : Colors.grey.shade300),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildToggleSwitch() {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: Colors.grey.shade200, width: 1.2),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildToggleItem(title: "Domestic", icon: Icons.location_on_outlined, isSelected: _selectedTab == 0, onTap: () => _onTabChanged(0)),
          SizedBox(width: 2.w),
          _buildToggleItem(title: "International", icon: Icons.flight_takeoff_rounded, isSelected: _selectedTab == 1, onTap: () => _onTabChanged(1)),
        ],
      ),
    );
  }

  Widget _buildToggleItem({required String title, required IconData icon, required bool isSelected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
        decoration: BoxDecoration(color: isSelected ? AppColors.seed : Colors.transparent, borderRadius: BorderRadius.circular(18.r)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13.sp, color: isSelected ? Colors.white : const Color(0xFF64748B)),
            SizedBox(width: 4.w),
            Text(
              title,
              style: GoogleFonts.montserrat(
                color: isSelected ? Colors.white : const Color(0xFF64748B),
                fontSize: 10.5.sp,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoverflow(BuildContext context, double page, List<_PopularFlightDestination> list) {
    final double cardWidth = 155.w;
    final double cardHeight = 195.h;
    final double cardSpacing = 88.w;

    // Sort cards so furthest cards are rendered at the bottom of the Stack,
    // and the center card is rendered on the VERY TOP with natural overlap!
    final List<int> sortedIndices = List<int>.generate(list.length, (i) => i);
    sortedIndices.sort((a, b) {
      final double distA = (a - page).abs();
      final double distB = (b - page).abs();
      return distB.compareTo(distA);
    });

    return SizedBox(
      width: double.infinity,
      height: 205.h,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Layer 1: Visual Coverflow Cards with Sorted Z-Index
          ...sortedIndices.map((index) {
            final double offset = index - page;
            final double dist = offset.abs();

            final double scale = (1.0 - (dist * 0.20)).clamp(0.65, 1.0);
            final double xOffset = offset * cardSpacing;
            final double contentOpacity = (1.0 - (dist * 2.2)).clamp(0.0, 1.0);
            final double dimOpacity = (dist * 0.16).clamp(0.0, 0.28);

            return Transform.translate(
              offset: Offset(xOffset, 0),
              child: Transform.scale(
                scale: scale,
                alignment: Alignment.center,
                child: _buildCardItem(
                  context,
                  list[index],
                  cardWidth: cardWidth,
                  cardHeight: cardHeight,
                  contentOpacity: contentOpacity,
                  dimOpacity: dimOpacity,
                ),
              ),
            );
          }),

          // Layer 2: Gesture Layer (Transparent PageView for native scroll & touch gestures)
          Positioned.fill(
            child: PageView.builder(
              controller: _pageController,
              physics: const BouncingScrollPhysics(),
              onPageChanged: (int page) {
                setState(() {
                  _currentPage = page;
                });
              },
              itemCount: list.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (_currentPage != index) {
                      _pageController.animateToPage(index, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
                    } else {
                      _onDestinationTap(list[index]);
                    }
                  },
                  child: const SizedBox.expand(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardItem(
    BuildContext context,
    _PopularFlightDestination destination, {
    required double cardWidth,
    required double cardHeight,
    required double contentOpacity,
    required double dimOpacity,
  }) {
    return Container(
      width: cardWidth,
      height: cardHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10 + (0.14 * contentOpacity)),
            blurRadius: 8 + (8 * contentOpacity),
            offset: Offset(0, 3 + (3 * contentOpacity)),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Full-bleed Scenic Image
            Image.asset(destination.assetPath, fit: BoxFit.cover, width: cardWidth, height: cardHeight),

            // Depth Dimming Overlay for Background Cards
            if (dimOpacity > 0.01) Container(color: Colors.black.withValues(alpha: dimOpacity)),

            // Bottom Gradient Scrim for Center Card
            if (contentOpacity > 0.01)
              Opacity(
                opacity: contentOpacity,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withValues(alpha: 0.20), Colors.black.withValues(alpha: 0.85)],
                      stops: const [0.45, 0.70, 1.0],
                    ),
                  ),
                ),
              ),

            // Center Card Content Area (Title, Subtitle/Route, Golden Button)
            if (contentOpacity > 0.01)
              Positioned(
                left: 10.w,
                right: 10.w,
                bottom: 12.h,
                child: Opacity(
                  opacity: contentOpacity,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Centered Title
                      Text(
                        destination.title,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.montserrat(
                          color: Colors.white,
                          fontSize: 16.5.sp,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          height: 1.15,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                      SizedBox(height: 3.h),

                      // Route Subtitle (e.g., "DAC - JFK")
                      Text(
                        destination.subtitle,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.montserrat(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                          height: 1.25,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                      SizedBox(height: 9.h),

                      // Golden Pill Button with flight takeoff icon
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 5.5.h),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFF9C84E), Color(0xFFEAA615)],
                          ),
                          borderRadius: BorderRadius.circular(8.r),
                          boxShadow: [BoxShadow(color: const Color(0xFFEAA615).withValues(alpha: 0.40), blurRadius: 6, offset: const Offset(0, 2))],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.flight_takeoff_rounded, color: Colors.white, size: 11.5.sp),
                            SizedBox(width: 4.w),
                            Text(
                              destination.tourCountText,
                              style: GoogleFonts.montserrat(color: Colors.white, fontSize: 10.5.sp, fontWeight: FontWeight.w700, letterSpacing: 0.2),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PopularFlightDestination {
  final String title;
  final String subtitle;
  final String tourCountText;
  final String assetPath;
  final String fromCode;
  final String airportCode;
  final String cityName;

  _PopularFlightDestination({
    required this.title,
    required this.subtitle,
    required this.tourCountText,
    required this.assetPath,
    required this.fromCode,
    required this.airportCode,
    required this.cityName,
  });
}
