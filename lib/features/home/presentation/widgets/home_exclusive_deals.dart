import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_urls.dart';
import '../../domain/entities/special_offer_entities.dart';
import '../bloc/special_offer/special_offer_bloc.dart';

class HomeExclusiveDealsSection extends StatefulWidget {
  const HomeExclusiveDealsSection({super.key});

  @override
  State<HomeExclusiveDealsSection> createState() => _HomeExclusiveDealsSectionState();
}

class _HomeExclusiveDealsSectionState extends State<HomeExclusiveDealsSection> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bloc = context.read<SpecialOfferBloc>();
      if (bloc.state is! SpecialOfferSuccessState && bloc.state is! SpecialOfferLoadingState) {
        bloc.add(const GetSpecialOfferEvent());
      }
    });
  }

  String _resolveImageUrl(dynamic banner) {
    if (banner == null || banner.toString().trim().isEmpty) return '';
    var bannerStr = banner.toString().trim();
    if (bannerStr.toLowerCase() == 'null' || bannerStr.toLowerCase() == 'undefined') return '';
    if (bannerStr.startsWith('http')) return bannerStr;
    bannerStr = bannerStr.replaceFirst(RegExp(r'^/?public/'), '');
    final base = AppUrls.imageBaseUrl.endsWith('/') ? AppUrls.imageBaseUrl.substring(0, AppUrls.imageBaseUrl.length - 1) : AppUrls.imageBaseUrl;
    final path = bannerStr.startsWith('/') ? bannerStr : '/$bannerStr';
    return '$base$path';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SpecialOfferBloc, SpecialOfferState>(
      builder: (context, state) {
        if (state is SpecialOfferLoadingState || state is SpecialOfferInitial) {
          return _buildLoadingShimmer();
        }

        if (state is SpecialOfferSuccessState) {
          final deals = state.specialOfferEntities.data ?? [];
          if (deals.isEmpty) {
            return const SizedBox.shrink();
          }

          return Padding(
            padding: EdgeInsets.only(bottom: 18.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Section Header Row
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 18.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Exclusive Deals",
                        style: GoogleFonts.montserrat(
                          color: AppColors.textPrimary,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, AppRoutes.offerPage);
                        },
                        behavior: HitTestBehavior.opaque,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "View All",
                              style: GoogleFonts.montserrat(color: AppColors.seed, fontSize: 11.5.sp, fontWeight: FontWeight.w700),
                            ),
                            SizedBox(width: 2.w),
                            Icon(Icons.chevron_right_rounded, color: AppColors.seed, size: 16.sp),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 10.h),

                // Horizontal Deals Cards List
                SizedBox(
                  height: 124.h,
                  child: ListView.separated(
                    padding: EdgeInsets.symmetric(horizontal: 18.w),
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: deals.length,
                    separatorBuilder: (context, index) => SizedBox(width: 12.w),
                    itemBuilder: (context, index) {
                      final deal = deals[index];
                      return _buildDealCard(context, deal);
                    },
                  ),
                ),
              ],
            ),
          );
        }

        // On failure or other states
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildDealCard(BuildContext context, SpecialOfferDataEntities deal) {
    final imageUrl = _resolveImageUrl(deal.photo);
    final typeText = deal.type?.toString().trim();
    final titleText = deal.title?.toString().trim();

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, AppRoutes.exclusiveDealsDetails, arguments: deal);
      },
      child: Container(
        width: 235.w,
        height: 120.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.07), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Banner Image / Fallback Graphic
              if (imageUrl.isNotEmpty)
                CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.cover,
                  width: 235.w,
                  height: 120.h,
                  placeholder: (context, url) => Shimmer.fromColors(
                    baseColor: Colors.grey.shade200,
                    highlightColor: Colors.grey.shade50,
                    child: Container(color: Colors.white),
                  ),
                  errorWidget: (context, url, error) => _buildDefaultBannerGraphic(titleText),
                )
              else
                _buildDefaultBannerGraphic(titleText),

              // Top subtle gradient overlay for badge readability
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 45.h,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.black.withValues(alpha: 0.35), Colors.transparent],
                    ),
                  ),
                ),
              ),

              // Category/Type Badge
              if (typeText != null && typeText.isNotEmpty && typeText.toLowerCase() != 'null')
                Positioned(
                  top: 8.h,
                  left: 8.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                    decoration: BoxDecoration(
                      color: AppColors.seed,
                      borderRadius: BorderRadius.circular(12.r),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 4, offset: const Offset(0, 1))],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.local_fire_department_rounded, color: Colors.white, size: 11.sp),
                        SizedBox(width: 3.w),
                        Text(
                          typeText.toUpperCase(),
                          style: TextStyle(color: Colors.white, fontSize: 9.sp, fontWeight: FontWeight.w800, letterSpacing: 0.4),
                        ),
                      ],
                    ),
                  ),
                ),

              // Bottom gradient and title overlay
              if (titleText != null && titleText.isNotEmpty && titleText.toLowerCase() != 'null')
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.fromLTRB(10.w, 16.h, 10.w, 6.h),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withValues(alpha: 0.75)],
                      ),
                    ),
                    child: Text(
                      titleText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.montserrat(
                        color: Colors.white,
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w600,
                        shadows: [Shadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 3, offset: const Offset(0, 1))],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultBannerGraphic(String? title) {
    return Container(
      width: 235.w,
      height: 120.h,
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
            HugeIcon(icon: HugeIcons.strokeRoundedDiscountTag02, size: 28.sp, color: Colors.white.withValues(alpha: 0.9)),
            SizedBox(height: 4.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: Text(
                (title != null && title.isNotEmpty) ? title : "Fly MM Trip Offer",
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.white, fontSize: 11.sp, fontWeight: FontWeight.bold, letterSpacing: 0.2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingShimmer() {
    return Padding(
      padding: EdgeInsets.only(bottom: 18.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header Shimmer
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 18.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Shimmer.fromColors(
                  baseColor: Colors.grey.shade200,
                  highlightColor: Colors.grey.shade50,
                  child: Container(
                    width: 120.w,
                    height: 16.h,
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
                  ),
                ),
                Shimmer.fromColors(
                  baseColor: Colors.grey.shade200,
                  highlightColor: Colors.grey.shade50,
                  child: Container(
                    width: 50.w,
                    height: 12.h,
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 10.h),

          // Horizontal Shimmer Cards
          SizedBox(
            height: 124.h,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 3,
              separatorBuilder: (context, index) => SizedBox(width: 12.w),
              itemBuilder: (context, index) {
                return Shimmer.fromColors(
                  baseColor: Colors.grey.shade200,
                  highlightColor: Colors.grey.shade50,
                  child: Container(
                    width: 235.w,
                    height: 120.h,
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.r)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
