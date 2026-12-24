import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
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
  static final RegExp _publicPrefixRegex = RegExp(r'^/?public/');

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

  Future<void> _onRefresh() async {
    final bloc = context.read<SpecialOfferBloc>();
    bloc.add(const GetSpecialOfferEvent());
    try {
      await bloc.stream
          .firstWhere((state) => state is SpecialOfferSuccessState || state is SpecialOfferFailureState)
          .timeout(const Duration(seconds: 6));
    } catch (_) {
      // Ignore timeout safely so the refresh indicator always settles.
    }
  }

  String _resolveImageUrl(dynamic banner) {
    if (banner == null || banner.toString().trim().isEmpty) return '';
    var bannerStr = banner.toString().trim();
    if (bannerStr.toLowerCase() == 'null' || bannerStr.toLowerCase() == 'undefined') return '';
    if (bannerStr.startsWith('http')) return bannerStr;
    bannerStr = bannerStr.replaceFirst(_publicPrefixRegex, '');
    final base = AppUrls.imageBaseUrl.endsWith('/')
        ? AppUrls.imageBaseUrl.substring(0, AppUrls.imageBaseUrl.length - 1)
        : AppUrls.imageBaseUrl;
    final path = bannerStr.startsWith('/') ? bannerStr : '/$bannerStr';
    return '$base$path';
  }

  String? _formatDate(DateTime? date) {
    if (date == null) return null;
    return DateFormat('dd MMM yyyy').format(date);
  }

  String? _cleanType(dynamic type) {
    final text = type?.toString().trim();
    if (text == null || text.isEmpty) return null;
    final lower = text.toLowerCase();
    if (lower == 'null' || lower == 'undefined') return null;
    return text;
  }

  void _openOfferDetails(SpecialOfferDataEntities item) {
    Navigator.pushNamed(context, AppRoutes.exclusiveDealsDetails, arguments: item);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final navBarPadding = 96.h + (bottomInset > 0 ? bottomInset : 12.h);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: CustomAppBar(title: 'Offers', showBackButton: !widget.fromBottomNav),
      body: Stack(
        children: [
          Positioned.fill(
            child: RefreshIndicator(
              color: AppColors.seed,
              backgroundColor: AppColors.surface,
              onRefresh: _onRefresh,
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

                    // Extract distinct categories and counts
                    final categories = <String>[];
                    final categoryCounts = <String, int>{};
                    for (final offer in allOffers) {
                      final type = _cleanType(offer.type);
                      if (type != null) {
                        final key = type.toLowerCase();
                        categoryCounts[key] = (categoryCounts[key] ?? 0) + 1;
                        if (!categories.any((c) => c.toLowerCase() == key)) {
                          categories.add(type);
                        }
                      }
                    }

                    final showFilters = categories.length > 1;

                    return ValueListenableBuilder<String>(
                      valueListenable: _selectedFilterNotifier,
                      builder: (context, selectedFilter, _) {
                        // Fall back cleanly if the previously selected category is no longer present.
                        final effectiveFilter = (selectedFilter == 'All' ||
                                categories.any((c) => c.toLowerCase() == selectedFilter.toLowerCase()))
                            ? selectedFilter
                            : 'All';

                        final filteredOffers = effectiveFilter == 'All'
                            ? allOffers
                            : allOffers
                                .where((offer) => (_cleanType(offer.type)?.toLowerCase() ?? '') == effectiveFilter.toLowerCase())
                                .toList();

                        return CustomScrollView(
                          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                          slivers: [
                            if (showFilters)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: EdgeInsets.only(top: 14.h, bottom: 6.h),
                                  child: _buildFilterBar(allOffers.length, categories, categoryCounts, effectiveFilter),
                                ),
                              ),
                            if (filteredOffers.isEmpty)
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: _buildNoFilteredResultsState(navBarPadding),
                              )
                            else
                              SliverPadding(
                                padding: EdgeInsets.fromLTRB(16.w, showFilters ? 10.h : 14.h, 16.w, 8.h),
                                sliver: SliverList.separated(
                                  itemCount: filteredOffers.length,
                                  separatorBuilder: (_, _) => SizedBox(height: 14.h),
                                  itemBuilder: (context, index) => _buildOfferCard(filteredOffers[index]),
                                ),
                              ),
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

          if (!widget.fromBottomNav)
            const Positioned(left: 0, right: 0, bottom: 0, child: HomeBottomNavBar(currentIndex: 1)),
        ],
      ),
    );
  }

  Widget _buildFilterBar(
    int totalCount,
    List<String> categories,
    Map<String, int> categoryCounts,
    String selectedFilter,
  ) {
    return SizedBox(
      height: 36.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: categories.length + 1,
        separatorBuilder: (_, _) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _buildFilterChip(
              label: 'All',
              count: totalCount,
              isSelected: selectedFilter == 'All',
              onTap: () => _selectedFilterNotifier.value = 'All',
            );
          }
          final cat = categories[index - 1];
          return _buildFilterChip(
            label: cat,
            count: categoryCounts[cat.toLowerCase()] ?? 0,
            isSelected: selectedFilter.toLowerCase() == cat.toLowerCase(),
            onTap: () => _selectedFilterNotifier.value = cat,
          );
        },
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required int count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: EdgeInsets.symmetric(horizontal: 14.w),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.seed : AppColors.surface,
          borderRadius: BorderRadius.circular(100.r),
          border: Border.all(
            color: isSelected ? AppColors.seed : AppColors.border,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: GoogleFonts.montserrat(
                color: isSelected ? AppColors.surface : AppColors.textPrimary,
                fontSize: 12.sp,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                letterSpacing: -0.1,
              ),
            ),
            SizedBox(width: 5.w),
            Text(
              '$count',
              style: GoogleFonts.montserrat(
                color: isSelected
                    ? AppColors.surface.withValues(alpha: 0.8)
                    : AppColors.textSecondary.withValues(alpha: 0.75),
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOfferCard(SpecialOfferDataEntities item) {
    final imageUrl = _resolveImageUrl(item.photo);
    final typeText = _cleanType(item.type);
    final dateText = _formatDate(item.createdAt);
    final hasDescription = AppHtmlHelper.hasContent(item.description);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16.r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openOfferDetails(item),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 16:9 Editorial Banner
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: imageUrl.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: imageUrl,
                            fit: BoxFit.cover,
                            memCacheWidth: 900,
                            fadeInDuration: const Duration(milliseconds: 180),
                            fadeOutDuration: const Duration(milliseconds: 100),
                            placeholder: (_, _) => Container(color: AppColors.borderLight),
                            errorWidget: (_, _, _) => _buildFallbackBanner(),
                          )
                        : _buildFallbackBanner(),
                  ),
                  if (typeText != null)
                    Positioned(
                      top: 12.h,
                      left: 12.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                        decoration: BoxDecoration(
                          color: AppColors.surface.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(8.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          typeText.toUpperCase(),
                          style: GoogleFonts.montserrat(
                            color: AppColors.textPrimary,
                            fontSize: 9.5.sp,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              // Concise Card Body
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 14.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title?.toString().trim().isNotEmpty == true
                          ? item.title.toString().trim()
                          : 'Exclusive Offer',
                      style: GoogleFonts.montserrat(
                        color: AppColors.textPrimary,
                        fontSize: 15.5.sp,
                        fontWeight: FontWeight.w700,
                        height: 1.32,
                        letterSpacing: -0.25,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (hasDescription) ...[
                      SizedBox(height: 6.h),
                      Text(
                        AppHtmlHelper.stripHtml(item.description),
                        style: GoogleFonts.montserrat(
                          color: AppColors.textSecondary,
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w400,
                          height: 1.48,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    SizedBox(height: 12.h),
                    const Divider(height: 1, thickness: 1, color: AppColors.borderLight),
                    SizedBox(height: 10.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (dateText != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 12.5.sp,
                                color: AppColors.textSecondary.withValues(alpha: 0.8),
                              ),
                              SizedBox(width: 5.w),
                              Text(
                                dateText,
                                style: GoogleFonts.montserrat(
                                  color: AppColors.textSecondary,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          )
                        else
                          const SizedBox.shrink(),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'View offer',
                              style: GoogleFonts.montserrat(
                                color: AppColors.seed,
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.1,
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 14.5.sp,
                              color: AppColors.seed,
                            ),
                          ],
                        ),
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

  Widget _buildFallbackBanner() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.heroDarkStart, AppColors.heroDarkEnd],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HugeIcon(
              icon: HugeIcons.strokeRoundedDiscountTag02,
              size: 36.sp,
              color: AppColors.surface.withValues(alpha: 0.85),
            ),
            SizedBox(height: 6.h),
            Text(
              'Fly MM Trip',
              style: GoogleFonts.montserrat(
                color: AppColors.surface.withValues(alpha: 0.9),
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingShimmer(double bottomPadding) {
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, bottomPadding),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      separatorBuilder: (_, _) => SizedBox(height: 14.h),
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: Shimmer.fromColors(
            baseColor: AppColors.borderLight,
            highlightColor: AppColors.surface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Container(color: AppColors.surface),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 14.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 15.h,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Container(
                        width: 190.w,
                        height: 12.h,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                      SizedBox(height: 14.h),
                      Container(
                        width: double.infinity,
                        height: 1,
                        color: AppColors.surface,
                      ),
                      SizedBox(height: 10.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 82.w,
                            height: 11.h,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                          ),
                          Container(
                            width: 74.w,
                            height: 12.h,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                          ),
                        ],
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

  Widget _buildErrorState(String message, double bottomPadding) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(28.w, 32.h, 28.w, bottomPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56.w,
              height: 56.w,
              decoration: const BoxDecoration(
                color: AppColors.seedLight,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.error_outline_rounded, size: 26.sp, color: AppColors.seed),
            ),
            SizedBox(height: 16.h),
            Text(
              'Unable to load offers',
              style: GoogleFonts.montserrat(
                fontSize: 16.5.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(
                fontSize: 12.5.sp,
                color: AppColors.textSecondary,
                height: 1.48,
              ),
            ),
            SizedBox(height: 20.h),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                foregroundColor: AppColors.surface,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 11.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100.r)),
              ),
              onPressed: _fetchOffers,
              icon: Icon(Icons.refresh_rounded, size: 17.sp),
              label: Text(
                'Try again',
                style: GoogleFonts.montserrat(fontSize: 13.sp, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(double bottomPadding) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(32.w, 32.h, 32.w, bottomPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60.w,
              height: 60.w,
              decoration: const BoxDecoration(
                color: AppColors.seedLightest,
                shape: BoxShape.circle,
              ),
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedDiscountTag02,
                size: 28.sp,
                color: AppColors.seed,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              'No offers right now',
              style: GoogleFonts.montserrat(
                fontSize: 16.5.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              'Check back soon for new travel deals and exclusive fares.',
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(
                fontSize: 12.5.sp,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            SizedBox(height: 22.h),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                foregroundColor: AppColors.surface,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 11.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100.r)),
              ),
              onPressed: () => Navigator.pushNamed(context, AppRoutes.flightSearchFormPage),
              icon: Icon(Icons.flight_takeoff_rounded, size: 17.sp),
              label: Text(
                'Explore flights',
                style: GoogleFonts.montserrat(fontSize: 13.sp, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoFilteredResultsState(double bottomPadding) {
    return Center(
      child: Padding(
        padding: EdgeInsets.fromLTRB(32.w, 32.h, 32.w, bottomPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.filter_list_off_rounded, size: 34.sp, color: AppColors.textSecondary.withValues(alpha: 0.7)),
            SizedBox(height: 12.h),
            Text(
              'No offers in this category',
              style: GoogleFonts.montserrat(
                fontSize: 15.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 5.h),
            Text(
              'Select "All" to view every available offer.',
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(fontSize: 12.5.sp, color: AppColors.textSecondary),
            ),
            SizedBox(height: 14.h),
            TextButton(
              onPressed: () => _selectedFilterNotifier.value = 'All',
              style: TextButton.styleFrom(
                foregroundColor: AppColors.seed,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              ),
              child: Text(
                'Show all offers',
                style: GoogleFonts.montserrat(fontSize: 13.sp, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
