import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../../../../core/widgets/booking_countdown_service.dart';
import '../../../flight/presentation/bloc/flight_search/flight_search_bloc.dart';

class HomePopularDestinationsSection extends StatefulWidget {
  const HomePopularDestinationsSection({super.key});

  @override
  State<HomePopularDestinationsSection> createState() => _HomePopularDestinationsSectionState();
}

class _HomePopularDestinationsSectionState extends State<HomePopularDestinationsSection> {
  late PageController _pageController;
  Timer? _timer;
  int _currentPage = 3;

  static final List<_PopularDestination> _destinations = [
    _PopularDestination(
      title: 'Thailand',
      subtitle: 'Old Quarter charm and lakeside calm.',
      tourCountText: 'Book Flight',
      assetPath: AppImages.dealThailand,
      airportCode: 'BKK',
      cityName: 'Bangkok',
    ),
    _PopularDestination(
      title: 'Dubai',
      subtitle: 'Futuristic skyline and desert luxury.',
      tourCountText: 'Book Flight',
      assetPath: AppImages.destDubai,
      airportCode: 'DXB',
      cityName: 'Dubai',
    ),
    _PopularDestination(
      title: 'Maldives',
      subtitle: 'Luxury overwater coral villas.',
      tourCountText: 'Book Flight',
      assetPath: AppImages.destMaldives,
      airportCode: 'MLE',
      cityName: 'Male',
    ),
    _PopularDestination(
      title: 'Turkey',
      subtitle: 'Magical balloons and historic wonders.',
      tourCountText: 'Book Flight',
      assetPath: AppImages.destTurkey,
      airportCode: 'IST',
      cityName: 'Istanbul',
    ),
    _PopularDestination(
      title: 'Bali',
      subtitle: 'Serene temples and tropical paradise.',
      tourCountText: 'Book Flight',
      assetPath: AppImages.destBali,
      airportCode: 'DPS',
      cityName: 'Bali / Denpasar',
    ),
    _PopularDestination(
      title: 'Singapore',
      subtitle: 'Futuristic gardens and lakeside calm.',
      tourCountText: 'Book Flight',
      assetPath: AppImages.destSingapore,
      airportCode: 'SIN',
      cityName: 'Singapore',
    ),
    _PopularDestination(
      title: 'Malaysia',
      subtitle: 'Modern skylines and rainforest hills.',
      tourCountText: 'Book Flight',
      assetPath: AppImages.dealMalaysia,
      airportCode: 'KUL',
      cityName: 'Kuala Lumpur',
    ),
    _PopularDestination(
      title: 'Sri Lanka',
      subtitle: 'Scenic beaches and lush tea hills.',
      tourCountText: 'Book Flight',
      assetPath: AppImages.destSriLanka,
      airportCode: 'CMB',
      cityName: 'Colombo',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _currentPage = _destinations.length >= 4 ? 3 : (_destinations.length ~/ 2);
    _pageController = PageController(viewportFraction: 0.44, initialPage: _currentPage);
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 4), (Timer timer) {
      if (!mounted || _destinations.isEmpty) return;
      if (_currentPage < _destinations.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }

      if (_pageController.hasClients) {
        _pageController.animateToPage(_currentPage, duration: const Duration(milliseconds: 650), curve: Curves.easeInOutCubic);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _onDestinationTap(_PopularDestination destination) {
    final bloc = context.read<FlightSearchBloc>();
    final lastFrom = bloc.lastSearchEvent?.fromCode;
    final fromCode = (lastFrom != null && lastFrom.isNotEmpty && lastFrom != destination.airportCode) ? lastFrom : 'DAC';

    final departureDate = DateTime.now().add(const Duration(days: 3));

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
    if (_destinations.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header Row
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 18.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Popular Destinations",
                style: GoogleFonts.montserrat(color: AppColors.textPrimary, fontSize: 16.sp, fontWeight: FontWeight.w800, letterSpacing: -0.3),
              ),
            ],
          ),
        ),

        SizedBox(height: 12.h),

        // True 3D Overlapping Coverflow Carousel
        SizedBox(
          width: double.infinity,
          height: 205.h,
          child: AnimatedBuilder(
            animation: _pageController,
            builder: (context, _) {
              final double page = (_pageController.hasClients && _pageController.position.haveDimensions)
                  ? (_pageController.page ?? _currentPage.toDouble())
                  : _currentPage.toDouble();

              return _buildCoverflow(context, page);
            },
          ),
        ),

        SizedBox(height: 10.h),

        // Modern Pill Dots Indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_destinations.length, (index) {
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

  Widget _buildCoverflow(BuildContext context, double page) {
    final double cardWidth = 155.w;
    final double cardHeight = 195.h;
    final double cardSpacing = 88.w;

    // Sort cards so furthest cards are rendered at the bottom of the Stack,
    // and the center card is rendered on the VERY TOP with natural overlap!
    final List<int> sortedIndices = List<int>.generate(_destinations.length, (i) => i);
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

            // Scale: 1.0 at center, down to 0.78 for near side, 0.65 for far side
            final double scale = (1.0 - (dist * 0.20)).clamp(0.65, 1.0);

            // Horizontal offset from screen center
            final double xOffset = offset * cardSpacing;

            // Content opacity: title, subtitle, and golden button are only visible on active card
            final double contentOpacity = (1.0 - (dist * 2.2)).clamp(0.0, 1.0);

            // Depth dimming on background cards
            final double dimOpacity = (dist * 0.16).clamp(0.0, 0.28);

            return Transform.translate(
              offset: Offset(xOffset, 0),
              child: Transform.scale(
                scale: scale,
                alignment: Alignment.center,
                child: _buildCardItem(
                  context,
                  _destinations[index],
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
              itemCount: _destinations.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (_currentPage != index) {
                      _pageController.animateToPage(index, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
                    } else {
                      _onDestinationTap(_destinations[index]);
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
    _PopularDestination destination, {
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

            // Center Card Content Area (Title, Subtitle, Golden Button)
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

                      // Centered Subtitle
                      Text(
                        destination.subtitle,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.montserrat(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: 8.5.sp,
                          fontWeight: FontWeight.w400,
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
                            colors: [Color.fromARGB(255, 229, 203, 134), Color.fromARGB(255, 255, 176, 5)],
                          ),
                          borderRadius: BorderRadius.circular(8.r),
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

class _PopularDestination {
  final String title;
  final String subtitle;
  final String tourCountText;
  final String assetPath;
  final String airportCode;
  final String cityName;

  _PopularDestination({
    required this.title,
    required this.subtitle,
    required this.tourCountText,
    required this.assetPath,
    required this.airportCode,
    required this.cityName,
  });
}
