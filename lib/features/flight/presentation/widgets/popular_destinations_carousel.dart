import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/utilities/amount_formatter.dart';
import '../../domain/entities/dream_destination_entities.dart';

class PopularDestinationsCarousel extends StatefulWidget {
  final List<DreamDestinationDataEntities> destinations;

  const PopularDestinationsCarousel({super.key, required this.destinations});

  @override
  State<PopularDestinationsCarousel> createState() => _PopularDestinationsCarouselState();
}

class _PopularDestinationsCarouselState extends State<PopularDestinationsCarousel> {
  late PageController _pageController;
  Timer? _timer;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.52, initialPage: 0);
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 4), (Timer timer) {
      if (!mounted || widget.destinations.isEmpty) return;
      if (_currentPage < widget.destinations.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }

      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.destinations.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 275.h,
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
        SizedBox(height: 14.h),
        // Dots Indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.destinations.length, (index) {
            bool isActive = _currentPage == index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: EdgeInsets.symmetric(horizontal: 3.w),
              width: isActive ? 16.w : 5.w,
              height: 4.5.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3.r),
                color: isActive ? AppColors.seed : Colors.grey.shade300,
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildCoverflow(BuildContext context, double page) {
    final double cardWidth = 205.w;
    final double cardHeight = 265.h;
    final double cardSpacing = 115.w;

    final List<int> sortedIndices = List<int>.generate(widget.destinations.length, (i) => i);
    sortedIndices.sort((a, b) {
      final double distA = (a - page).abs();
      final double distB = (b - page).abs();
      return distB.compareTo(distA);
    });

    return SizedBox(
      width: double.infinity,
      height: 275.h,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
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
                  widget.destinations[index],
                  cardWidth: cardWidth,
                  cardHeight: cardHeight,
                  contentOpacity: contentOpacity,
                  dimOpacity: dimOpacity,
                ),
              ),
            );
          }),

          Positioned.fill(
            child: PageView.builder(
              controller: _pageController,
              physics: const BouncingScrollPhysics(),
              onPageChanged: (int page) {
                setState(() {
                  _currentPage = page;
                });
              },
              itemCount: widget.destinations.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (_currentPage != index) {
                      _pageController.animateToPage(
                        index,
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                      );
                    } else {
                      final destination = widget.destinations[index];
                      if (destination.id != null) {
                        Navigator.pushNamed(context, AppRoutes.tourDetailsPage, arguments: destination.id);
                      }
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
    DreamDestinationDataEntities destination, {
    required double cardWidth,
    required double cardHeight,
    required double contentOpacity,
    required double dimOpacity,
  }) {
    final imageUrl = destination.image != null && destination.image.toString().isNotEmpty
        ? (destination.image.toString().startsWith('http') ? destination.image.toString() : "${AppUrls.imageBaseUrl}/${destination.image}")
        : "https://picsum.photos/400/300";

    return Container(
      width: cardWidth,
      height: cardHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12 + (0.16 * contentOpacity)),
            blurRadius: 10 + (10 * contentOpacity),
            offset: Offset(0, 4 + (4 * contentOpacity)),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.cover,
              width: cardWidth,
              height: cardHeight,
              placeholder: (context, url) => Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                child: Container(width: cardWidth, height: cardHeight, color: Colors.white),
              ),
              errorWidget: (context, url, error) => Container(
                color: Colors.grey.shade200,
                child: const Icon(Icons.image_not_supported, color: Colors.grey),
              ),
            ),

            if (dimOpacity > 0.01)
              Container(
                color: Colors.black.withValues(alpha: dimOpacity),
              ),

            if (contentOpacity > 0.01)
              Opacity(
                opacity: contentOpacity,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.20),
                        Colors.black.withValues(alpha: 0.85),
                      ],
                      stops: const [0.45, 0.70, 1.0],
                    ),
                  ),
                ),
              ),

            if (contentOpacity > 0.01)
              Positioned(
                left: 12.w,
                right: 12.w,
                bottom: 18.h,
                child: Opacity(
                  opacity: contentOpacity,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        destination.title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.3,
                          height: 1.15,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (destination.details != null && destination.details.toString().isNotEmpty) ...[
                        SizedBox(height: 5.h),
                        Text(
                          destination.details,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontSize: 9.5.sp,
                            height: 1.25,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      SizedBox(height: 14.h),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFFF9C84E),
                              Color(0xFFEAA615),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(10.r),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFEAA615).withValues(alpha: 0.45),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Text(
                          destination.lowestPrice != null
                              ? "From BDT ${amountFormatter(destination.lowestPrice)}"
                              : "Explore Tours",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.2,
                          ),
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
