import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';

class HotelDestination {
  final String title;
  final String subtitle;
  final String buttonText;
  final String assetPath;
  final String name;
  final String code;
  final String countryName;
  final String countryCode;
  final String type;

  const HotelDestination({
    required this.title,
    required this.subtitle,
    required this.buttonText,
    required this.assetPath,
    required this.name,
    required this.code,
    required this.countryName,
    required this.countryCode,
    this.type = 'City',
  });
}

class PopularHotelDestinationsSection extends StatefulWidget {
  final Function(HotelDestination destination) onSelectDestination;

  const PopularHotelDestinationsSection({super.key, required this.onSelectDestination});

  @override
  State<PopularHotelDestinationsSection> createState() => _PopularHotelDestinationsSectionState();
}

class _PopularHotelDestinationsSectionState extends State<PopularHotelDestinationsSection> {
  late PageController _pageController;
  Timer? _timer;
  int _currentPage = 2;
  bool _isDomestic = true;

  static const List<HotelDestination> _domesticDestinations = [
    HotelDestination(
      title: "Cox's Bazar",
      subtitle: "Sea View Resorts & Beachside Stays",
      buttonText: "Book Hotel",
      assetPath: AppImages.routeCoxsBazar,
      name: "Cox's Bazar",
      code: "156857",
      countryName: "Bangladesh",
      countryCode: "BD",
    ),
    HotelDestination(
      title: "Sylhet",
      subtitle: "Tea Garden Views & Eco Resorts",
      buttonText: "Book Hotel",
      assetPath: AppImages.routeSylhet,
      name: "Sylhet",
      code: "150378",
      countryName: "Bangladesh",
      countryCode: "BD",
    ),
    HotelDestination(
      title: "Chittagong",
      subtitle: "Port City Panoramas & Luxury Stays",
      buttonText: "Book Hotel",
      assetPath: AppImages.routeChittagong,
      name: "Chittagong",
      code: "150275",
      countryName: "Bangladesh",
      countryCode: "BD",
    ),
    HotelDestination(
      title: "Dhaka",
      subtitle: "5-Star Luxury Business Stays",
      buttonText: "Book Hotel",
      assetPath: AppImages.destDhaka,
      name: "Dhaka",
      code: "121096",
      countryName: "Bangladesh",
      countryCode: "BD",
    ),
  ];

  static const List<HotelDestination> _internationalDestinations = [
    HotelDestination(
      title: "Dubai",
      subtitle: "5-Star Luxury Stays & Skyline Views",
      buttonText: "Book Hotel",
      assetPath: AppImages.destDubai,
      name: "Dubai",
      code: "121449",
      countryName: "United Arab Emirates",
      countryCode: "AE",
    ),
    HotelDestination(
      title: "Bangkok",
      subtitle: "Riverside Resorts & City Stays",
      buttonText: "Book Hotel",
      assetPath: AppImages.routeBangkok,
      name: "Bangkok",
      code: "122861",
      countryName: "Thailand",
      countryCode: "TH",
    ),
    HotelDestination(
      title: "Singapore",
      subtitle: "Marina Bay Luxury & Garden Oasis",
      buttonText: "Book Hotel",
      assetPath: AppImages.destSingapore,
      name: "Singapore",
      code: "121673",
      countryName: "Singapore",
      countryCode: "SG",
    ),
    HotelDestination(
      title: "Bali",
      subtitle: "Tropical Private Pool Villas",
      buttonText: "Book Hotel",
      assetPath: AppImages.destBali,
      name: "Bali",
      code: "124781",
      countryName: "Indonesia",
      countryCode: "ID",
    ),
    HotelDestination(
      title: "Maldives",
      subtitle: "Luxury Overwater Coral Villas",
      buttonText: "Book Hotel",
      assetPath: AppImages.destMaldives,
      name: "Maldives Islands",
      code: "125048",
      countryName: "Maldives",
      countryCode: "MV",
    ),
  ];

  List<HotelDestination> get _currentList => _isDomestic ? _domesticDestinations : _internationalDestinations;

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

  void _toggleTab(bool isDomestic) {
    if (_isDomestic == isDomestic) return;
    final nextList = isDomestic ? _domesticDestinations : _internationalDestinations;
    final initialPage = nextList.isNotEmpty ? (nextList.length ~/ 2) : 0;
    setState(() {
      _isDomestic = isDomestic;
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

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Header with Title and Domestic/International Toggle
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                "Popular Hotel Stays",
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black87, letterSpacing: -0.3),
              ),
              SizedBox(height: 3.h),
              Text(
                "Handpicked luxury resorts & stays",
                style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
        // Domestic / International Toggle Switch
        Container(
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildToggleItem(label: "Domestic", isSelected: _isDomestic, onTap: () => _toggleTab(true)),
              SizedBox(width: 4.w),
              _buildToggleItem(label: "International", isSelected: !_isDomestic, onTap: () => _toggleTab(false)),
            ],
          ),
        ),

        SizedBox(height: 16.h),

        // 3D Coverflow Carousel
        AnimatedBuilder(
          animation: _pageController,
          builder: (context, child) {
            double page = _currentPage.toDouble();
            if (_pageController.hasClients && _pageController.position.haveDimensions && _pageController.page != null) {
              page = _pageController.page!;
            }
            return _buildCoverflow(context, page);
          },
        ),

        SizedBox(height: 14.h),

        // Pagination Dots Indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_currentList.length, (index) {
            final bool isActive = _currentPage == index;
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

  Widget _buildToggleItem({required String label, required bool isSelected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.seed : Colors.transparent,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: isSelected ? [BoxShadow(color: AppColors.seed.withValues(alpha: 0.25), blurRadius: 4, offset: const Offset(0, 1))] : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : Colors.grey.shade700,
          ),
        ),
      ),
    );
  }

  Widget _buildCoverflow(BuildContext context, double page) {
    final double cardWidth = 155.w;
    final double cardHeight = 195.h;
    final double cardSpacing = 88.w;

    final List<int> sortedIndices = List<int>.generate(_currentList.length, (i) => i);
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
          // Visual 3D Cards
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
                  _currentList[index],
                  cardWidth: cardWidth,
                  cardHeight: cardHeight,
                  contentOpacity: contentOpacity,
                  dimOpacity: dimOpacity,
                ),
              ),
            );
          }),

          // Gesture Handler PageView
          Positioned.fill(
            child: PageView.builder(
              controller: _pageController,
              physics: const BouncingScrollPhysics(),
              onPageChanged: (int p) {
                setState(() {
                  _currentPage = p;
                });
              },
              itemCount: _currentList.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (_currentPage != index) {
                      _pageController.animateToPage(index, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
                    } else {
                      widget.onSelectDestination(_currentList[index]);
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
    HotelDestination destination, {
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
            // Background Image
            Image.asset(destination.assetPath, fit: BoxFit.cover, width: cardWidth, height: cardHeight),

            // Depth Dimming Overlay
            if (dimOpacity > 0.01) Container(color: Colors.black.withValues(alpha: dimOpacity)),

            // Gradient Scrim
            if (contentOpacity > 0.01)
              Opacity(
                opacity: contentOpacity,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withValues(alpha: 0.25), Colors.black.withValues(alpha: 0.88)],
                      stops: const [0.40, 0.65, 1.0],
                    ),
                  ),
                ),
              ),

            // Card Content Area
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
                      // Destination Title
                      Text(
                        destination.title,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.montserrat(
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          height: 1.15,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                      SizedBox(height: 3.h),

                      // Destination Subtitle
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

                      // Golden Pill "Book Hotel" Button
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 5.5.h),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFF9C84E), Color(0xFFEAA615)],
                          ),
                          borderRadius: BorderRadius.circular(8.r),
                          boxShadow: [BoxShadow(color: const Color(0xFFEAA615).withValues(alpha: 0.45), blurRadius: 6, offset: const Offset(0, 2))],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.bed_rounded, color: Colors.white, size: 12.sp),
                            SizedBox(width: 4.w),
                            Text(
                              destination.buttonText,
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
