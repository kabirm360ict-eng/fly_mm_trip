import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/widgets/app_html_view.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/entities/special_offer_entities.dart';
import '../bloc/special_offer/special_offer_bloc.dart';
import '../widgets/home_bottom_nav_bar.dart';

class OfferPage extends StatefulWidget {
  final bool fromBottomNav;
  const OfferPage({super.key, this.fromBottomNav = true});

  @override
  State<OfferPage> createState() => _OfferPageState();
}

class _OfferPageState extends State<OfferPage> {
  final ValueNotifier<String> _selectedFilterNotifier = ValueNotifier<String>('All');

  @override
  void initState() {
    super.initState();
    _fetchOffers();
  }

  @override
  void dispose() {
    _selectedFilterNotifier.dispose();
    super.dispose();
  }

  void _fetchOffers() {
    context.read<SpecialOfferBloc>().add(const GetSpecialOfferEvent());
  }

  String _resolveImageUrl(dynamic banner) {
    if (banner == null || banner.toString().trim().isEmpty) return '';
    var bannerStr = banner.toString().trim();
    if (bannerStr.toLowerCase() == 'null' || bannerStr.toLowerCase() == 'undefined') return '';
    if (bannerStr.startsWith('http')) return bannerStr;
    bannerStr = bannerStr.replaceFirst(RegExp(r'^/?public/'), '');
    final base = AppUrls.imageBaseUrl.endsWith('/')
        ? AppUrls.imageBaseUrl.substring(0, AppUrls.imageBaseUrl.length - 1)
        : AppUrls.imageBaseUrl;
    final path = bannerStr.startsWith('/') ? bannerStr : '/$bannerStr';
    return '$base$path';
  }

  @override
  Widget build(BuildContext context) {
    final navBarPadding = 110.h;

    return Scaffold(
      appBar: CustomAppBar(title: 'Offers', showBackButton: !widget.fromBottomNav),
      body: Stack(
        children: [
          // Main Scrollable Content
          Positioned.fill(
            child: RefreshIndicator(
              color: AppColors.seed,
              backgroundColor: Colors.white,
              onRefresh: () async {
                _fetchOffers();
              },
              child: BlocBuilder<SpecialOfferBloc, SpecialOfferState>(
                builder: (context, state) {
                  if (state is SpecialOfferLoadingState) {
                    return _buildLoadingShimmer(navBarPadding);
                  } else if (state is SpecialOfferFailureState) {
                    return _buildErrorState(state.message, navBarPadding);
                  } else if (state is SpecialOfferSuccessState) {
                    final allOffers = state.specialOfferEntities.data ?? [];
                    if (allOffers.isEmpty) {
                      return _buildEmptyState(navBarPadding);
                    }

                    // Extract distinct categories from offer type
                    final categories = <String>[];
                    for (final offer in allOffers) {
                      final t = offer.type?.toString().trim();
                      if (t != null && t.isNotEmpty && t.toLowerCase() != 'null' && !categories.contains(t)) {
                        categories.add(t);
                      }
                    }

                    return ValueListenableBuilder<String>(
                      valueListenable: _selectedFilterNotifier,
                      builder: (context, selectedFilter, _) {
                        // Apply category filter if needed
                        final filteredOffers = selectedFilter == 'All'
                            ? allOffers
                            : allOffers
                                  .where((offer) => offer.type?.toString().trim().toLowerCase() == selectedFilter.toLowerCase())
                                  .toList();

                        return CustomScrollView(
                          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                          slivers: [
                            if (categories.isNotEmpty)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 8.h),
                                  child: _buildFilterTabs(allOffers, categories, selectedFilter),
                                ),
                              ),
                            if (filteredOffers.isEmpty)
                              SliverFillRemaining(hasScrollBody: false, child: _buildNoFilteredResultsState(navBarPadding))
                            else
                              SliverPadding(
                                padding: EdgeInsets.fromLTRB(16.w, categories.isNotEmpty ? 8.h : 14.h, 16.w, 8.h),
                                sliver: SliverList(
                                  delegate: SliverChildBuilderDelegate((context, index) {
                                    final item = filteredOffers[index];
                                    return _buildOfferCard(item);
                                  }, childCount: filteredOffers.length),
                                ),
                              ),
                            // Buffer at the bottom so the last card scrolls completely above the floating bottom nav bar
                            SliverToBoxAdapter(child: SizedBox(height: navBarPadding)),
                          ],
                        );
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),

          // Bottom Navigation Bar when shown as standalone route
          if (!widget.fromBottomNav) const Positioned(left: 0, right: 0, bottom: 16, child: HomeBottomNavBar(currentIndex: 2)),
        ],
      ),
    );
  }

  // Filter Tabs
  Widget _buildFilterTabs(List<SpecialOfferDataEntities> allOffers, List<String> categories, String selectedFilter) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _buildFilterChip(
            label: "All Offers",
            count: allOffers.length,
            isSelected: selectedFilter == 'All',
            onTap: () => _selectedFilterNotifier.value = 'All',
          ),
          ...categories.map((cat) {
            final count = allOffers.where((e) => e.type?.toString().trim().toLowerCase() == cat.toLowerCase()).length;
            return Padding(
              padding: EdgeInsets.only(left: 8.w),
              child: _buildFilterChip(
                label: cat,
                count: count,
                isSelected: selectedFilter.toLowerCase() == cat.toLowerCase(),
                onTap: () => _selectedFilterNotifier.value = cat,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFilterChip({required String label, required int count, required bool isSelected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.seed : Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: isSelected ? AppColors.seed : const Color(0xFFE2E8F0), width: 1),
          boxShadow: isSelected
              ? [BoxShadow(color: AppColors.seed.withValues(alpha: 0.25), blurRadius: 6, offset: const Offset(0, 1))]
              : [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 4, offset: const Offset(0, 1))],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF475569),
                fontSize: 12.sp,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            SizedBox(width: 6.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withValues(alpha: 0.25) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Text(
                "$count",
                style: TextStyle(color: isSelected ? Colors.white : const Color(0xFF64748B), fontSize: 10.sp, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Offer Card
  Widget _buildOfferCard(SpecialOfferDataEntities item) {
    final imageUrl = _resolveImageUrl(item.photo);
    final typeText = item.type?.toString().trim();

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: const Color(0xFFEEF2F6), width: 1.2),
        boxShadow: [BoxShadow(color: const Color(0xFF0F172A).withValues(alpha: 0.05), blurRadius: 16, offset: const Offset(0, 5))],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(18.r),
          onTap: () => _showOfferDetailsModal(context, item),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Banner with Badge Overlays
              _buildBannerSection(imageUrl, typeText),

              // Content Details
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      item.title ?? "Exclusive Promotional Offer",
                      style: TextStyle(
                        color: const Color(0xFF0F172A),
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                        letterSpacing: -0.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    SizedBox(height: 8.h),

                    // Description
                    if (AppHtmlHelper.hasContent(item.description)) ...[
                      Text(
                        AppHtmlHelper.stripHtml(item.description),
                        style: TextStyle(color: const Color(0xFF64748B), fontSize: 13.sp, height: 1.45),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 14.h),
                    ],

                    _buildDashedLine(),

                    SizedBox(height: 14.h),

                    // Category Pill & Details Action Button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                          decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8.r)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.stars_rounded, size: 14.sp, color: AppColors.seed),
                              SizedBox(width: 4.w),
                              Text(
                                (typeText != null && typeText.isNotEmpty) ? typeText : "Special Offer",
                                style: TextStyle(color: const Color(0xFF334155), fontSize: 11.sp, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        _buildDetailsButton(item),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Banner image widget with error fallback and badges
  Widget _buildBannerSection(String imageUrl, String? typeText) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.vertical(top: Radius.circular(18.r)),
          child: AspectRatio(
            aspectRatio: 16 / 8.5,
            child: imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Shimmer.fromColors(
                      baseColor: Colors.grey.shade300,
                      highlightColor: Colors.grey.shade100,
                      child: Container(color: Colors.white),
                    ),
                    errorWidget: (context, url, error) => _buildDefaultBannerGraphic(),
                  )
                : _buildDefaultBannerGraphic(),
          ),
        ),

        // Gradient overlay at top for contrast
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 60.h,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(18.r)),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black.withValues(alpha: 0.45), Colors.transparent],
              ),
            ),
          ),
        ),

        // Top Left Status Badge
        Positioned(
          top: 12.h,
          left: 12.w,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: AppColors.seed,
              borderRadius: BorderRadius.circular(20.r),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 6, offset: const Offset(0, 2))],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.local_fire_department_rounded, color: Colors.white, size: 13.sp),
                SizedBox(width: 4.w),
                Text(
                  (typeText != null && typeText.isNotEmpty) ? typeText.toUpperCase() : "SPECIAL OFFER",
                  style: TextStyle(color: Colors.white, fontSize: 10.sp, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Fallback Graphic if Banner is missing
  Widget _buildDefaultBannerGraphic() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.seed.withValues(alpha: 0.85), const Color(0xFF880E4F)],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            HugeIcon(icon: HugeIcons.strokeRoundedDiscountTag02, size: 40.sp, color: Colors.white.withValues(alpha: 0.8)),
            SizedBox(height: 6.h),
            Text(
              "Fly MM Trip Offer",
              style: TextStyle(color: Colors.white, fontSize: 14.sp, fontWeight: FontWeight.bold, letterSpacing: 0.3),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsButton(SpecialOfferDataEntities item) {
    return TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.seed,
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      onPressed: () => _showOfferDetailsModal(context, item),
      icon: Text(
        "Details",
        style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700),
      ),
      label: Icon(Icons.arrow_forward_ios_rounded, size: 11.sp),
    );
  }

  // Dashed divider line for coupon card aesthetic
  Widget _buildDashedLine() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 5.0;
        const dashSpace = 3.0;
        final dashCount = (boxWidth / (dashWidth + dashSpace)).floor();
        return Flex(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          direction: Axis.horizontal,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: 1,
              child: DecoratedBox(decoration: BoxDecoration(color: Colors.grey.shade300)),
            );
          }),
        );
      },
    );
  }

  // Offer Details Page Navigation
  void _showOfferDetailsModal(BuildContext context, SpecialOfferDataEntities item) {
    Navigator.pushNamed(context, AppRoutes.exclusiveDealsDetails, arguments: item);
  }

  // Loading Shimmer List
  Widget _buildLoadingShimmer(double bottomPadding) {
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, bottomPadding),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      itemBuilder: (context, index) {
        return Container(
          margin: EdgeInsets.only(bottom: 16.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: const Color(0xFFEEF2F6)),
          ),
          child: Shimmer.fromColors(
            baseColor: Colors.grey.shade200,
            highlightColor: Colors.grey.shade50,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Banner shimmer
                Container(
                  height: 150.h,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(18.r)),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 16.h,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
                      ),
                      SizedBox(height: 8.h),
                      Container(
                        width: 200.w,
                        height: 14.h,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
                      ),
                      SizedBox(height: 14.h),
                      Container(
                        width: 120.w,
                        height: 12.h,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
                      ),
                      SizedBox(height: 14.h),
                      Container(
                        width: double.infinity,
                        height: 40.h,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10.r)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Error State
  Widget _buildErrorState(String message, double bottomPadding) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24.w, 32.h, 24.w, bottomPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(18.w),
              decoration: BoxDecoration(color: Colors.red.shade50, shape: BoxShape.circle),
              child: Icon(Icons.error_outline_rounded, size: 48.sp, color: Colors.red.shade400),
            ),
            SizedBox(height: 16.h),
            Text(
              "Unable to Load Offers",
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
            ),
            SizedBox(height: 8.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, color: const Color(0xFF64748B), height: 1.4),
            ),
            SizedBox(height: 20.h),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
              ),
              onPressed: _fetchOffers,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text("Try Again"),
            ),
          ],
        ),
      ),
    );
  }

  // Empty State (No offers at all)
  Widget _buildEmptyState(double bottomPadding) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(32.w, 32.h, 32.w, bottomPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(22.w),
              decoration: BoxDecoration(color: AppColors.seedLightest, shape: BoxShape.circle),
              child: HugeIcon(icon: HugeIcons.strokeRoundedDiscountTag02, size: 50.sp, color: AppColors.seed),
            ),
            SizedBox(height: 18.h),
            Text(
              "No Active Offers Right Now",
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
            ),
            SizedBox(height: 8.h),
            Text(
              "We are working on bringing you exclusive discounts and offers. Please check back soon!",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, color: const Color(0xFF64748B), height: 1.5),
            ),
            SizedBox(height: 24.h),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
              ),
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.flightSearchFormPage);
              },
              icon: const Icon(Icons.flight_takeoff_rounded),
              label: const Text("Explore Flights"),
            ),
          ],
        ),
      ),
    );
  }

  // No Filtered Results State
  Widget _buildNoFilteredResultsState(double bottomPadding) {
    return Center(
      child: Padding(
        padding: EdgeInsets.fromLTRB(32.w, 32.h, 32.w, bottomPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.filter_list_off_rounded, size: 40.sp, color: const Color(0xFF94A3B8)),
            SizedBox(height: 12.h),
            Text(
              "No offers in this category",
              style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600, color: const Color(0xFF334155)),
            ),
            SizedBox(height: 6.h),
            Text(
              "Try selecting 'All Offers' to see all available deals.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.sp, color: const Color(0xFF64748B)),
            ),
            SizedBox(height: 14.h),
            TextButton(onPressed: () => _selectedFilterNotifier.value = 'All', child: const Text("Show All Offers")),
          ],
        ),
      ),
    );
  }
}
