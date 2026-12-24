import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_urls.dart';
import '../../domain/entities/articles_response_entities.dart';
import '../bloc/article/article_bloc.dart';

class HomeLatestTravelGuidesSection extends StatefulWidget {
  const HomeLatestTravelGuidesSection({super.key});

  @override
  State<HomeLatestTravelGuidesSection> createState() => _HomeLatestTravelGuidesSectionState();
}

class _HomeLatestTravelGuidesSectionState extends State<HomeLatestTravelGuidesSection> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bloc = context.read<ArticleBloc>();
      if (bloc.state is! ArticleSuccess && bloc.state is! ArticleLoading) {
        bloc.add(const GetArticlesEvent());
      }
    });
  }

  String _resolveImageUrl(dynamic banner) {
    if (banner == null || banner.toString().trim().isEmpty) return '';
    var bannerStr = banner.toString().trim();
    if (bannerStr.toLowerCase() == 'null' || bannerStr.toLowerCase() == 'undefined') return '';
    if (bannerStr.startsWith('http')) return bannerStr;
    final base = AppUrls.imageBaseUrl.endsWith('/') ? AppUrls.imageBaseUrl.substring(0, AppUrls.imageBaseUrl.length - 1) : AppUrls.imageBaseUrl;
    final path = bannerStr.startsWith('/') ? bannerStr : '/$bannerStr';
    return '$base$path';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ArticleBloc, ArticleState>(
      builder: (context, state) {
        if (state is ArticleLoading || state is ArticleInitial) {
          return _buildLoadingShimmer();
        }

        if (state is ArticleSuccess) {
          final articles = state.articlesResponseEntities.data ?? [];
          if (articles.isEmpty) {
            return const SizedBox.shrink();
          }

          return Padding(
            padding: EdgeInsets.only(bottom: 18.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Section Header Title
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 18.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Latest Travel Guides',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.montserrat(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                            fontSize: 16.sp,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, AppRoutes.blog, arguments: articles);
                        },
                        behavior: HitTestBehavior.opaque,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'View All',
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

                // Horizontal Scrollable Cards List
                SizedBox(
                  height: 180.h,
                  child: ListView.separated(
                    padding: EdgeInsets.symmetric(horizontal: 18.w),
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: articles.length,
                    separatorBuilder: (context, index) => SizedBox(width: 10.w),
                    itemBuilder: (context, index) {
                      final article = articles[index];
                      return _buildArticleCard(context, article);
                    },
                  ),
                ),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildArticleCard(BuildContext context, ArticlesResponseDataEntities article) {
    final imageUrl = _resolveImageUrl(article.thumbnail);

    return Container(
      width: 160.w,
      height: 175.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 0.8),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.035), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(12.r),
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.articleDetails, arguments: article);
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Banner Image
              ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(11.r)),
                child: SizedBox(
                  height: 85.h,
                  width: double.infinity,
                  child: imageUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          memCacheWidth: 360,
                          memCacheHeight: 200,
                          fadeInDuration: const Duration(milliseconds: 200),
                          fadeOutDuration: const Duration(milliseconds: 100),
                          placeholder: (context, url) => Container(
                            color: const Color(0xFFF1F5F9),
                            child: const Center(
                              child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 1.5, color: AppColors.seed)),
                            ),
                          ),
                          errorWidget: (context, url, error) => _buildImageFallback(),
                        )
                      : _buildImageFallback(),
                ),
              ),

              // Content Area
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(9.w, 6.h, 9.w, 6.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title (2 lines max)
                      Text(
                        article.title ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.montserrat(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          height: 1.25,
                        ),
                      ),

                      SizedBox(height: 4.h),

                      // Snippet (2 lines max)
                      Expanded(
                        child: Text(
                          article.thumbnailDetails ?? article.categoryTitle ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.montserrat(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textSecondary,
                            height: 1.32,
                          ),
                        ),
                      ),

                      SizedBox(height: 3.h),

                      // Read More Link (Right Aligned)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            'Read More',
                            style: GoogleFonts.montserrat(fontSize: 10.5.sp, fontWeight: FontWeight.w700, color: AppColors.seed),
                          ),
                          SizedBox(width: 3.w),
                          Icon(Icons.arrow_forward_rounded, size: 12.sp, color: AppColors.seed),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageFallback() {
    return Container(
      color: const Color(0xFFF1F5F9),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_outlined, size: 20.sp, color: const Color(0xFF94A3B8)),
            SizedBox(height: 2.h),
            Text(
              "Travel Guide",
              style: TextStyle(fontSize: 8.5.sp, fontWeight: FontWeight.w600, color: const Color(0xFF94A3B8)),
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
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 18.w),
            child: Shimmer.fromColors(
              baseColor: Colors.grey.shade300,
              highlightColor: Colors.grey.shade100,
              child: Container(
                width: 160.w,
                height: 15.h,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
              ),
            ),
          ),
          SizedBox(height: 10.h),
          SizedBox(
            height: 175.h,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 3,
              separatorBuilder: (context, index) => SizedBox(width: 10.w),
              itemBuilder: (context, index) {
                return Shimmer.fromColors(
                  baseColor: Colors.grey.shade200,
                  highlightColor: Colors.grey.shade50,
                  child: Container(
                    width: 160.w,
                    height: 175.h,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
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
