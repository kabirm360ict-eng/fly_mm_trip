import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/widgets/app_html_view.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/entities/article_details_response_entities.dart';
import '../../domain/entities/articles_response_entities.dart';
import '../bloc/article/article_bloc.dart';

class ArticleDetailsPage extends StatelessWidget {
  final dynamic slug;
  final ArticlesResponseDataEntities? initialData;

  const ArticleDetailsPage({super.key, this.slug, this.initialData});

  @override
  Widget build(BuildContext context) {
    final effectiveSlug = slug ?? initialData?.slug;

    return BlocProvider<ArticleBloc>(
      create: (_) {
        final bloc = getIt<ArticleBloc>();
        if (effectiveSlug != null && effectiveSlug.toString().trim().isNotEmpty) {
          bloc.add(GetArticleDetailsEvent(slug: effectiveSlug));
        }
        return bloc;
      },
      child: _ArticleDetailsView(slug: effectiveSlug, initialData: initialData),
    );
  }
}

class _ArticleDetailsView extends StatelessWidget {
  final dynamic slug;
  final ArticlesResponseDataEntities? initialData;

  const _ArticleDetailsView({this.slug, this.initialData});

  String _resolveImageUrl(dynamic banner) {
    if (banner == null || banner.toString().trim().isEmpty) return '';
    final bannerStr = banner.toString().trim();
    if (bannerStr.toLowerCase() == 'null' || bannerStr.toLowerCase() == 'undefined') return '';
    if (bannerStr.startsWith('http')) return bannerStr;
    final base = AppUrls.imageBaseUrl.endsWith('/')
        ? AppUrls.imageBaseUrl.substring(0, AppUrls.imageBaseUrl.length - 1)
        : AppUrls.imageBaseUrl;
    final path = bannerStr.startsWith('/') ? bannerStr : '/$bannerStr';
    return '$base$path';
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('dd MMM yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const CustomAppBar(title: 'Travel Guide'),
      body: BlocBuilder<ArticleBloc, ArticleState>(
        builder: (context, state) {
          if (state is ArticleDetailsLoading && initialData == null) {
            return _buildLoadingShimmer();
          }

          if (state is ArticleDetailsFailure && initialData == null) {
            return _buildErrorState(context, state.message);
          }

          ArticleDetailsResponseDataEntities? apiData;
          if (state is ArticleDetailsSuccess) {
            apiData = state.articleDetailsResponseEntities.data;
          }

          final displayTitle = (apiData?.title ?? initialData?.title ?? 'Travel Guide & News').toString();
          final displayCategory = (apiData?.categoryTitle ??
                  apiData?.category ??
                  initialData?.categoryTitle ??
                  initialData?.category ??
                  'Travel Guide')
              .toString();
          final displayThumbnail = apiData?.thumbnail ?? initialData?.thumbnail;
          final displaySummary = apiData?.thumbnailDetails ?? initialData?.thumbnailDetails;
          final displayDescription = apiData?.description;
          final displayCreatedAt = apiData?.createdAt ?? initialData?.createdAt;

          final imageUrl = _resolveImageUrl(displayThumbnail);
          final isLoading = state is ArticleDetailsLoading;

          return RefreshIndicator(
            color: AppColors.seed,
            onRefresh: () async {
              if (slug != null) {
                context.read<ArticleBloc>().add(GetArticleDetailsEvent(slug: slug));
              }
            },
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 32.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isLoading) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4.r),
                        child: LinearProgressIndicator(
                          backgroundColor: AppColors.seedLight,
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.seed),
                          minHeight: 3.h,
                        ),
                      ),
                      SizedBox(height: 10.h),
                    ],

                    // 1. Hero Banner
                    _buildHeroBanner(imageUrl, displayCategory),
                    SizedBox(height: 14.h),

                    // 2. Editorial Headline & Meta Card
                    _buildHeaderCard(
                      title: displayTitle,
                      category: displayCategory,
                      createdAt: displayCreatedAt,
                    ),

                    // 3. Summary Highlight Callout
                    if (displaySummary != null && displaySummary.toString().trim().isNotEmpty) ...[
                      SizedBox(height: 12.h),
                      _buildSummaryCard(displaySummary.toString().trim()),
                    ],

                    // 4. Full Article Body
                    SizedBox(height: 12.h),
                    _buildContentCard(displayDescription, displaySummary),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeroBanner(String imageUrl, String category) {
    return Container(
      width: double.infinity,
      height: 215.h,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl.isNotEmpty)
            CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.cover,
              memCacheWidth: 900,
              memCacheHeight: 600,
              fadeInDuration: const Duration(milliseconds: 200),
              placeholder: (_, __) => Container(
                color: AppColors.borderLight,
                child: const Center(
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.seed),
                ),
              ),
              errorWidget: (_, __, ___) => _buildFallbackBanner(),
            )
          else
            _buildFallbackBanner(),

          // Soft top scrim for badge contrast
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 64.h,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.heroDarkStart.withValues(alpha: 0.48),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Category Badge
          Positioned(
            top: 12.h,
            left: 12.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: AppColors.seed,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                category.toUpperCase(),
                style: GoogleFonts.montserrat(
                  color: AppColors.surface,
                  fontSize: 9.5.sp,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackBanner() {
    return Container(
      color: AppColors.borderLight,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.article_outlined, size: 44.sp, color: AppColors.textSecondary.withValues(alpha: 0.55)),
            SizedBox(height: 6.h),
            Text(
              'Fly MM Trip Guide',
              style: GoogleFonts.montserrat(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard({
    required String title,
    required String category,
    required DateTime? createdAt,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.montserrat(
              fontSize: 17.5.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              height: 1.32,
              letterSpacing: -0.3,
            ),
          ),
          SizedBox(height: 12.h),
          const Divider(height: 1, color: AppColors.borderLight),
          SizedBox(height: 10.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              _buildMetaChip(Icons.bookmark_outline_rounded, category, AppColors.seed),
              if (createdAt != null)
                _buildMetaChip(Icons.calendar_today_outlined, _formatDate(createdAt), AppColors.textSecondary),
              _buildMetaChip(Icons.verified_outlined, 'Fly MM Trip', AppColors.success),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetaChip(IconData icon, String label, Color iconColor) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.borderLight, width: 1.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.sp, color: iconColor),
          SizedBox(width: 5.w),
          Text(
            label,
            style: GoogleFonts.montserrat(
              fontSize: 10.5.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String summary) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.seedLightest,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.seed.withValues(alpha: 0.22), width: 1.0),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 3.w,
              decoration: BoxDecoration(
                color: AppColors.seed,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'HIGHLIGHTS',
                    style: GoogleFonts.montserrat(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.seed,
                      letterSpacing: 0.8,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    summary,
                    style: GoogleFonts.montserrat(
                      fontSize: 12.sp,
                      color: AppColors.textPrimary.withValues(alpha: 0.85),
                      height: 1.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContentCard(dynamic description, dynamic fallbackSummary) {
    final hasHtml = AppHtmlView.hasContent(description);

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasHtml)
            AppHtmlView(
              data: description,
              fontSize: 13.5.sp,
              textColor: AppColors.textPrimary.withValues(alpha: 0.88),
              lineHeight: 1.65,
            )
          else if (fallbackSummary != null && fallbackSummary.toString().trim().isNotEmpty)
            Text(
              fallbackSummary.toString().trim(),
              style: GoogleFonts.montserrat(
                fontSize: 13.sp,
                color: AppColors.textPrimary.withValues(alpha: 0.88),
                height: 1.6,
              ),
            )
          else
            Text(
              'No additional details available for this guide.',
              style: GoogleFonts.montserrat(
                fontSize: 12.5.sp,
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLoadingShimmer() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          Shimmer.fromColors(
            baseColor: AppColors.borderLight,
            highlightColor: AppColors.surface,
            child: Container(
              width: double.infinity,
              height: 215.h,
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18.r)),
            ),
          ),
          SizedBox(height: 14.h),
          Shimmer.fromColors(
            baseColor: AppColors.borderLight,
            highlightColor: AppColors.surface,
            child: Container(
              width: double.infinity,
              height: 100.h,
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18.r)),
            ),
          ),
          SizedBox(height: 12.h),
          Shimmer.fromColors(
            baseColor: AppColors.borderLight,
            highlightColor: AppColors.surface,
            child: Container(
              width: double.infinity,
              height: 220.h,
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18.r)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 28.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56.w,
              height: 56.w,
              decoration: const BoxDecoration(color: AppColors.seedLight, shape: BoxShape.circle),
              child: Icon(Icons.article_outlined, size: 26.sp, color: AppColors.seed),
            ),
            SizedBox(height: 14.h),
            Text(
              'Unable to load article',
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
              style: GoogleFonts.montserrat(fontSize: 12.5.sp, color: AppColors.textSecondary, height: 1.45),
            ),
            SizedBox(height: 18.h),
            ElevatedButton.icon(
              onPressed: () {
                if (slug != null) {
                  context.read<ArticleBloc>().add(GetArticleDetailsEvent(slug: slug));
                }
              },
              icon: Icon(Icons.refresh_rounded, size: 18.sp),
              label: Text(
                'Try Again',
                style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, fontSize: 13.5.sp),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                foregroundColor: AppColors.surface,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 11.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
