import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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

class _ArticleDetailsView extends StatefulWidget {
  final dynamic slug;
  final ArticlesResponseDataEntities? initialData;

  const _ArticleDetailsView({this.slug, this.initialData});

  @override
  State<_ArticleDetailsView> createState() => _ArticleDetailsViewState();
}

class _ArticleDetailsViewState extends State<_ArticleDetailsView> {
  String _resolveImageUrl(dynamic banner) {
    if (banner == null || banner.toString().trim().isEmpty) return '';
    var bannerStr = banner.toString().trim();
    if (bannerStr.toLowerCase() == 'null' || bannerStr.toLowerCase() == 'undefined') return '';
    if (bannerStr.startsWith('http')) return bannerStr;
    final base = AppUrls.imageBaseUrl.endsWith('/') ? AppUrls.imageBaseUrl.substring(0, AppUrls.imageBaseUrl.length - 1) : AppUrls.imageBaseUrl;
    final path = bannerStr.startsWith('/') ? bannerStr : '/$bannerStr';
    return '$base$path';
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('dd MMMM yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: CustomAppBar(title: 'Travel Guide Details'),
      body: BlocBuilder<ArticleBloc, ArticleState>(
        builder: (context, state) {
          if (state is ArticleDetailsLoading && widget.initialData == null) {
            return _buildLoadingShimmer();
          }

          if (state is ArticleDetailsFailure && widget.initialData == null) {
            return _buildErrorState(state.message);
          }

          // If we have API data
          ArticleDetailsResponseDataEntities? apiData;
          if (state is ArticleDetailsSuccess) {
            apiData = state.articleDetailsResponseEntities.data;
          }

          // Fallback or blend with initialData
          final displayTitle = apiData?.title ?? widget.initialData?.title ?? 'Travel Guide & News';
          final displaySlug = apiData?.slug ?? widget.initialData?.slug ?? widget.slug;
          final displayCategoryTitle =
              apiData?.categoryTitle ?? apiData?.category ?? widget.initialData?.categoryTitle ?? widget.initialData?.category ?? 'Travel Guide';
          final displayCategorySlug = apiData?.categorySlug ?? widget.initialData?.categorySlug;
          final displayThumbnail = apiData?.thumbnail ?? widget.initialData?.thumbnail;
          final displayThumbnailDetails = apiData?.thumbnailDetails ?? widget.initialData?.thumbnailDetails;
          final displayDescription = apiData?.description;
          final displayCreatedAt = apiData?.createdAt ?? widget.initialData?.createdAt;
          final displayStatus = apiData?.status ?? widget.initialData?.status ?? true;

          final imageUrl = _resolveImageUrl(displayThumbnail);
          final bool isLoading = state is ArticleDetailsLoading;

          return RefreshIndicator(
            color: AppColors.seed,
            onRefresh: () async {
              if (widget.slug != null) {
                context.read<ArticleBloc>().add(GetArticleDetailsEvent(slug: widget.slug));
              }
            },
            child: SafeArea(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 36.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Linear progress bar if refreshing in background with initialData
                    if (isLoading) ...[
                      LinearProgressIndicator(
                        backgroundColor: AppColors.seed.withValues(alpha: 0.1),
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.seed),
                        minHeight: 3.h,
                      ),
                      SizedBox(height: 10.h),
                    ],

                    // 1. Hero Banner Image
                    _buildHeroBanner(imageUrl, displayCategoryTitle, displayStatus),

                    SizedBox(height: 16.h),

                    // 2. Title & Metadata Card
                    _buildHeaderCard(
                      title: displayTitle.toString(),
                      category: displayCategoryTitle.toString(),
                      createdAt: displayCreatedAt,
                      status: displayStatus,
                    ),

                    // 3. Highlight / Summary Callout Box (if available)
                    if (displayThumbnailDetails != null && displayThumbnailDetails.toString().trim().isNotEmpty) ...[
                      SizedBox(height: 16.h),
                      _buildSummaryCard(displayThumbnailDetails.toString().trim()),
                    ],

                    // 4. Full Article Content (HTML / Text)
                    SizedBox(height: 16.h),
                    _buildContentCard(displayDescription, displayThumbnailDetails),

                    // 5. Article Specifications Card
                    SizedBox(height: 16.h),
                    _buildSpecificationsCard(
                      title: displayTitle.toString(),
                      slug: displaySlug?.toString(),
                      category: displayCategoryTitle.toString(),
                      categorySlug: displayCategorySlug?.toString(),
                      createdAt: displayCreatedAt,
                      status: displayStatus,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // 1. Hero Banner Widget
  Widget _buildHeroBanner(String imageUrl, String category, bool status) {
    return Container(
      width: double.infinity,
      height: 210.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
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
                fadeOutDuration: const Duration(milliseconds: 100),
                placeholder: (context, url) => Container(
                  color: const Color(0xFFF1F5F9),
                  child: const Center(child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.seed)),
                ),
                errorWidget: (context, url, error) => _buildFallbackBanner(),
              )
            else
              _buildFallbackBanner(),

            // Top Gradient Overlay for readability
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 70.h,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black.withValues(alpha: 0.45), Colors.transparent],
                  ),
                ),
              ),
            ),

            // Top Badges (Category & Status)
            Positioned(
              top: 12.h,
              left: 12.w,
              right: 12.w,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                    decoration: BoxDecoration(
                      color: AppColors.seed,
                      borderRadius: BorderRadius.circular(8.r),
                      boxShadow: [BoxShadow(color: AppColors.seed.withValues(alpha: 0.35), blurRadius: 6, offset: const Offset(0, 2))],
                    ),
                    child: Text(
                      category.toUpperCase(),
                      style: TextStyle(color: Colors.white, fontSize: 10.sp, fontWeight: FontWeight.w700, letterSpacing: 0.5),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.5.h),
                    decoration: BoxDecoration(
                      color: status ? const Color(0xFF10B981) : const Color(0xFF64748B),
                      borderRadius: BorderRadius.circular(8.r),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 4, offset: const Offset(0, 2))],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6.r,
                          height: 6.r,
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          status ? "Published" : "Draft",
                          style: TextStyle(color: Colors.white, fontSize: 10.sp, fontWeight: FontWeight.w700),
                        ),
                      ],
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

  Widget _buildFallbackBanner() {
    return Container(
      color: const Color(0xFFF1F5F9),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.article_outlined, size: 48.sp, color: const Color(0xFF94A3B8)),
            SizedBox(height: 6.h),
            Text(
              "Aabroo Travel Guide",
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: const Color(0xFF94A3B8)),
            ),
          ],
        ),
      ),
    );
  }

  // 2. Header Card (Title, Category, Date)
  Widget _buildHeaderCard({required String title, required String category, required DateTime? createdAt, required bool status}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 17.sp,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F172A),
              height: 1.35,
              letterSpacing: -0.3,
            ),
          ),
          SizedBox(height: 12.h),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 12.w,
            runSpacing: 8.h,
            children: [
              _buildMetaTag(Icons.category_outlined, category, const Color(0xFF3B82F6)),
              if (createdAt != null) _buildMetaTag(Icons.calendar_today_outlined, _formatDate(createdAt), const Color(0xFF64748B)),
              _buildMetaTag(Icons.verified_outlined, status ? "Verified Article" : "Unverified", const Color(0xFF10B981)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetaTag(IconData icon, String label, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.5.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.sp, color: color),
          SizedBox(width: 5.w),
          Text(
            label,
            style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: const Color(0xFF334155)),
          ),
        ],
      ),
    );
  }

  // 3. Highlight / Summary Box
  Widget _buildSummaryCard(String summary) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline_rounded, size: 16.sp, color: const Color(0xFFD97706)),
              SizedBox(width: 6.w),
              Text(
                "Article Overview & Highlights",
                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: const Color(0xFF92400E)),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            summary,
            style: TextStyle(fontSize: 12.5.sp, color: const Color(0xFF78350F), height: 1.55, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  // 4. Content Card (HTML or Plain Text)
  Widget _buildContentCard(dynamic description, dynamic fallbackSummary) {
    final hasHtml = AppHtmlView.hasContent(description);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(6.r),
                decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8.r)),
                child: const Icon(Icons.description_outlined, color: AppColors.seed, size: 16),
              ),
              SizedBox(width: 8.w),
              Text(
                "Complete Article Content",
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A)),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          SizedBox(height: 14.h),
          if (hasHtml)
            AppHtmlView(data: description, fontSize: 13.5.sp, textColor: const Color(0xFF334155), lineHeight: 1.6)
          else if (fallbackSummary != null && fallbackSummary.toString().trim().isNotEmpty)
            Text(
              fallbackSummary.toString().trim(),
              style: TextStyle(fontSize: 13.5.sp, color: const Color(0xFF334155), height: 1.6),
            )
          else
            Text(
              "No additional content details available for this article.",
              style: TextStyle(fontSize: 13.sp, color: const Color(0xFF94A3B8), fontStyle: FontStyle.italic),
            ),
        ],
      ),
    );
  }

  // 5. Specifications & Metadata Card
  Widget _buildSpecificationsCard({
    required String title,
    required String? slug,
    required String category,
    required String? categorySlug,
    required DateTime? createdAt,
    required bool status,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(6.r),
                decoration: BoxDecoration(color: const Color(0xFF0F172A).withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8.r)),
                child: const Icon(Icons.info_outline_rounded, color: Color(0xFF0F172A), size: 16),
              ),
              SizedBox(width: 8.w),
              Text(
                "Article Information",
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A)),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          SizedBox(height: 8.h),
          _buildSpecRow("Category", category),
          if (categorySlug != null && categorySlug.isNotEmpty) _buildSpecRow("Category Slug", categorySlug),
          if (slug != null && slug.isNotEmpty) _buildSpecRow("Article Slug", slug),
          if (createdAt != null) _buildSpecRow("Published On", _formatDate(createdAt)),
          _buildSpecRow("Publication Status", status ? "Active" : "Archived"),
        ],
      ),
    );
  }

  Widget _buildSpecRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120.w,
            child: Text(
              label,
              style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w500, color: const Color(0xFF64748B)),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w600, color: const Color(0xFF0F172A)),
            ),
          ),
        ],
      ),
    );
  }

  // Shimmer Loading Skeleton
  Widget _buildLoadingShimmer() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              width: double.infinity,
              height: 210.h,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.r)),
            ),
          ),
          SizedBox(height: 16.h),
          Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              width: double.infinity,
              height: 90.h,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.r)),
            ),
          ),
          SizedBox(height: 16.h),
          Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              width: double.infinity,
              height: 200.h,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.r)),
            ),
          ),
        ],
      ),
    );
  }

  // Error State Widget
  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: 48.sp, color: const Color(0xFFEF4444)),
            SizedBox(height: 12.h),
            Text(
              "Failed to load article details",
              style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A)),
            ),
            SizedBox(height: 6.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.sp, color: const Color(0xFF64748B)),
            ),
            SizedBox(height: 18.h),
            ElevatedButton.icon(
              onPressed: () {
                if (widget.slug != null) {
                  context.read<ArticleBloc>().add(GetArticleDetailsEvent(slug: widget.slug));
                }
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text("Try Again"),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
