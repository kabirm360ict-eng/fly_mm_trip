import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/entities/articles_response_entities.dart';
import '../bloc/article/article_bloc.dart';

class BlogPage extends StatefulWidget {
  final List<ArticlesResponseDataEntities>? initialArticles;
  const BlogPage({super.key, this.initialArticles});

  @override
  State<BlogPage> createState() => _BlogPageState();
}

class _BlogPageState extends State<BlogPage> {
  static final RegExp _whitespaceRegex = RegExp(r'\s+');

  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<String> _selectedCategoryNotifier = ValueNotifier<String>('All');
  final ValueNotifier<String> _searchQueryNotifier = ValueNotifier<String>('');
  List<ArticlesResponseDataEntities>? _cachedArticles;

  @override
  void initState() {
    super.initState();
    _cachedArticles = widget.initialArticles;

    if (_cachedArticles == null || _cachedArticles!.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final bloc = context.read<ArticleBloc>();
        if (bloc.state is ArticleSuccess) {
          final data = (bloc.state as ArticleSuccess).articlesResponseEntities.data;
          if (data != null && data.isNotEmpty && mounted) {
            setState(() {
              _cachedArticles = data;
            });
          }
        } else if (bloc.state is! ArticleLoading) {
          bloc.add(const GetArticlesEvent());
        }
      });
    }

    _searchController.addListener(() {
      _searchQueryNotifier.value = _searchController.text.trim();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _selectedCategoryNotifier.dispose();
    _searchQueryNotifier.dispose();
    super.dispose();
  }

  void _fetchArticles() {
    context.read<ArticleBloc>().add(const GetArticlesEvent());
  }

  String _resolveImageUrl(dynamic banner) {
    if (banner == null || banner.toString().trim().isEmpty) return '';
    var bannerStr = banner.toString().trim();
    if (bannerStr.toLowerCase() == 'null' || bannerStr.toLowerCase() == 'undefined') return '';
    if (bannerStr.startsWith('http')) return bannerStr;
    final base = AppUrls.imageBaseUrl.endsWith('/')
        ? AppUrls.imageBaseUrl.substring(0, AppUrls.imageBaseUrl.length - 1)
        : AppUrls.imageBaseUrl;
    final path = bannerStr.startsWith('/') ? bannerStr : '/$bannerStr';
    return '$base$path';
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Recent';
    return DateFormat('dd MMM, yyyy').format(date);
  }

  String _calculateReadTime(ArticlesResponseDataEntities article) {
    final text = '${article.title ?? ''} ${article.thumbnailDetails ?? ''}';
    final words = text.trim().split(_whitespaceRegex).length;
    final minutes = (words / 50).ceil();
    return '${minutes < 2 ? 2 : minutes} min read';
  }

  void _navigateToDetails(ArticlesResponseDataEntities article) {
    Navigator.pushNamed(context, AppRoutes.articleDetails, arguments: article);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const CustomAppBar(
        title: 'Travel Guides & Blogs',
        subtitle: 'Explore guides, stories & expert tips',
        showBackButton: true,
      ),
      body: RefreshIndicator(
        color: AppColors.seed,
        backgroundColor: Colors.white,
        onRefresh: () async {
          _fetchArticles();
        },
        child: BlocBuilder<ArticleBloc, ArticleState>(
          builder: (context, state) {
            List<ArticlesResponseDataEntities>? articles = _cachedArticles;
            if (state is ArticleSuccess) {
              articles = state.articlesResponseEntities.data ?? _cachedArticles;
            }

            if (articles == null || articles.isEmpty) {
              if (state is ArticleLoading || state is ArticleInitial) {
                return _buildLoadingShimmer();
              }

              if (state is ArticleFailure) {
                return _buildErrorState(state.message);
              }

              return _buildEmptyState();
            }

            final allArticles = articles;

            // Extract unique categories and compute counts
            final categories = <String>[];
            final categoryCounts = <String, int>{};
            for (final a in allArticles) {
              final cat = (a.categoryTitle ?? a.category)?.toString().trim();
              if (cat != null && cat.isNotEmpty && cat.toLowerCase() != 'null') {
                final lower = cat.toLowerCase();
                categoryCounts[lower] = (categoryCounts[lower] ?? 0) + 1;
                if (!categories.contains(cat)) {
                  categories.add(cat);
                }
              }
            }

            return ValueListenableBuilder<String>(
              valueListenable: _selectedCategoryNotifier,
              builder: (context, selectedCategory, _) {
                return ValueListenableBuilder<String>(
                  valueListenable: _searchQueryNotifier,
                  builder: (context, searchQuery, _) {
                    final filteredArticles = allArticles.where((a) {
                      final cat = (a.categoryTitle ?? a.category)?.toString().trim() ?? '';
                      final matchesCat = selectedCategory == 'All' || cat.toLowerCase() == selectedCategory.toLowerCase();

                      if (!matchesCat) return false;

                      if (searchQuery.isEmpty) return true;
                      final q = searchQuery.toLowerCase();
                      final title = (a.title ?? '').toString().toLowerCase();
                      final details = (a.thumbnailDetails ?? '').toString().toLowerCase();
                      return title.contains(q) || details.contains(q) || cat.toLowerCase().contains(q);
                    }).toList();

                    return CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                      slivers: [
                        // Top Search Bar
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 10.h),
                            child: _buildSearchBar(),
                          ),
                        ),

                        // Category Filter Chips
                        if (categories.isNotEmpty)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.only(bottom: 12.h),
                              child: _buildCategoryTabs(allArticles, categories, categoryCounts, selectedCategory),
                            ),
                          ),

                        // Search / Filter Empty State
                        if (filteredArticles.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: _buildNoFilteredResultsState(searchQuery, selectedCategory),
                          )
                        else ...[
                          // Featured Article
                          if (searchQuery.isEmpty && selectedCategory == 'All' && filteredArticles.isNotEmpty) ...[
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 16.h),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 4.w,
                                          height: 16.h,
                                          decoration: BoxDecoration(
                                            color: AppColors.seed,
                                            borderRadius: BorderRadius.circular(2.r),
                                          ),
                                        ),
                                        SizedBox(width: 8.w),
                                        Text(
                                          "Featured Guide",
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF0F172A),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 10.h),
                                    _buildFeaturedCard(filteredArticles.first),
                                  ],
                                ),
                              ),
                            ),
                          ],

                          // Section Header for All / Remaining Articles
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 12.h),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 4.w,
                                        height: 16.h,
                                        decoration: BoxDecoration(
                                          color: AppColors.seed,
                                          borderRadius: BorderRadius.circular(2.r),
                                        ),
                                      ),
                                      SizedBox(width: 8.w),
                                      Text(
                                        searchQuery.isNotEmpty
                                            ? "Search Results"
                                            : (selectedCategory == 'All' ? "Latest Guides & Stories" : selectedCategory),
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF0F172A),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12.r),
                                      border: Border.all(color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: Text(
                                      "${filteredArticles.length} ${filteredArticles.length == 1 ? 'Article' : 'Articles'}",
                                      style: TextStyle(
                                        fontSize: 10.sp,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF64748B),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // List of Articles
                          SliverPadding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final showFeatured = searchQuery.isEmpty && selectedCategory == 'All';
                                  final effectiveIndex = showFeatured ? index + 1 : index;
                                  final article = filteredArticles[effectiveIndex];
                                  return _buildArticleCard(article);
                                },
                                childCount: (searchQuery.isEmpty && selectedCategory == 'All')
                                    ? (filteredArticles.length > 1 ? filteredArticles.length - 1 : 0)
                                    : filteredArticles.length,
                              ),
                            ),
                          ),

                          // Bottom spacing
                          SliverToBoxAdapter(
                            child: SizedBox(height: 32.h),
                          ),
                        ],
                      ],
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  // Search Bar
  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        style: TextStyle(fontSize: 13.sp, color: const Color(0xFF0F172A)),
        decoration: InputDecoration(
          hintText: "Search travel guides, tips & news...",
          hintStyle: TextStyle(fontSize: 12.5.sp, color: const Color(0xFF94A3B8)),
          prefixIcon: Padding(
            padding: EdgeInsets.all(12.w),
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedSearch01,
              size: 18.sp,
              color: const Color(0xFF94A3B8),
            ),
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? GestureDetector(
                  onTap: () {
                    _searchController.clear();
                  },
                  child: Padding(
                    padding: EdgeInsets.all(12.w),
                    child: Icon(Icons.close_rounded, size: 18.sp, color: const Color(0xFF94A3B8)),
                  ),
                )
              : null,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        ),
      ),
    );
  }

  // Category Filter Tabs
  Widget _buildCategoryTabs(
    List<ArticlesResponseDataEntities> allArticles,
    List<String> categories,
    Map<String, int> categoryCounts,
    String selectedCategory,
  ) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          _buildFilterChip(
            label: "All Guides",
            count: allArticles.length,
            isSelected: selectedCategory == 'All',
            onTap: () => _selectedCategoryNotifier.value = 'All',
          ),
          ...categories.map((cat) {
            final count = categoryCounts[cat.toLowerCase()] ?? 0;

            return Padding(
              padding: EdgeInsets.only(left: 8.w),
              child: _buildFilterChip(
                label: cat,
                count: count,
                isSelected: selectedCategory.toLowerCase() == cat.toLowerCase(),
                onTap: () => _selectedCategoryNotifier.value = cat,
              ),
            );
          }),
        ],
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.seed : Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isSelected ? AppColors.seed : const Color(0xFFE2E8F0),
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.seed.withValues(alpha: 0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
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
                style: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF64748B),
                  fontSize: 10.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Hero Featured Article Card
  Widget _buildFeaturedCard(ArticlesResponseDataEntities article) {
    final imageUrl = _resolveImageUrl(article.thumbnail);
    final categoryText = article.categoryTitle ?? article.category ?? 'Travel Guide';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: const Color(0xFFEEF2F6), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(18.r),
          onTap: () => _navigateToDetails(article),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Banner with Overlay Badges
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(17.r)),
                    child: SizedBox(
                      height: 180.h,
                      width: double.infinity,
                      child: imageUrl.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: imageUrl,
                              fit: BoxFit.cover,
                              memCacheWidth: 600,
                              memCacheHeight: 350,
                              fadeInDuration: const Duration(milliseconds: 150),
                              fadeOutDuration: const Duration(milliseconds: 100),
                              placeholder: (context, url) => Container(
                                color: const Color(0xFFF1F5F9),
                              ),
                              errorWidget: (context, url, error) => _buildLargeImageFallback(),
                            )
                          : _buildLargeImageFallback(),
                    ),
                  ),

                  // Gradient Dark Vignette on Image
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(17.r)),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.2),
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.6),
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Top Badges Row
                  Positioned(
                    top: 12.h,
                    left: 12.w,
                    right: 12.w,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Featured Tag
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: AppColors.seed,
                            borderRadius: BorderRadius.circular(20.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.bolt_rounded, color: Colors.white, size: 14.sp),
                              SizedBox(width: 3.w),
                              Text(
                                "FEATURED",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9.5.sp,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Read time badge
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.access_time_rounded, color: Colors.white, size: 12.sp),
                              SizedBox(width: 4.w),
                              Text(
                                _calculateReadTime(article),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9.5.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Category Badge in bottom left of image
                  Positioned(
                    bottom: 12.h,
                    left: 12.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        categoryText.toUpperCase(),
                        style: TextStyle(
                          color: AppColors.seed,
                          fontSize: 9.5.sp,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Content Details
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      article.title ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                        height: 1.3,
                      ),
                    ),

                    SizedBox(height: 6.h),

                    // Excerpt
                    if (article.thumbnailDetails != null && article.thumbnailDetails.toString().trim().isNotEmpty) ...[
                      Text(
                        article.thumbnailDetails.toString().trim(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: const Color(0xFF64748B),
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: 12.h),
                    ],

                    const Divider(color: Color(0xFFF1F5F9), height: 1),

                    SizedBox(height: 12.h),

                    // Footer Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.calendar_today_outlined, size: 13.sp, color: const Color(0xFF94A3B8)),
                            SizedBox(width: 5.w),
                            Text(
                              _formatDate(article.createdAt),
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              "Read Guide",
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.seed,
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Icon(Icons.arrow_forward_rounded, size: 14.sp, color: AppColors.seed),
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

  // Regular Article Card
  Widget _buildArticleCard(ArticlesResponseDataEntities article) {
    final imageUrl = _resolveImageUrl(article.thumbnail);
    final categoryText = article.categoryTitle ?? article.category ?? 'Travel Guide';

    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFEEF2F6), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(16.r),
          onTap: () => _navigateToDetails(article),
          child: Padding(
            padding: EdgeInsets.all(12.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Thumbnail Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: SizedBox(
                    width: 105.w,
                    height: 105.h,
                    child: imageUrl.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: imageUrl,
                            fit: BoxFit.cover,
                            memCacheWidth: 260,
                            memCacheHeight: 260,
                            fadeInDuration: const Duration(milliseconds: 150),
                            fadeOutDuration: const Duration(milliseconds: 100),
                            placeholder: (context, url) => Container(
                              color: const Color(0xFFF1F5F9),
                            ),
                            errorWidget: (context, url, error) => _buildSmallImageFallback(),
                          )
                        : _buildSmallImageFallback(),
                  ),
                ),

                SizedBox(width: 12.w),

                // Content Details
                Expanded(
                  child: SizedBox(
                    height: 105.h,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Category Badge
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                              decoration: BoxDecoration(
                                color: AppColors.seedLight,
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                              child: Text(
                                categoryText.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.seed,
                                  fontSize: 8.5.sp,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),

                            SizedBox(height: 5.h),

                            // Title
                            Text(
                              article.title ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF0F172A),
                                height: 1.25,
                              ),
                            ),

                            if (article.thumbnailDetails != null && article.thumbnailDetails.toString().trim().isNotEmpty) ...[
                              SizedBox(height: 3.h),
                              Text(
                                article.thumbnailDetails.toString().trim(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5.sp,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ],
                        ),

                        // Date and Read More Action Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.calendar_today_outlined, size: 11.sp, color: const Color(0xFF94A3B8)),
                                SizedBox(width: 4.w),
                                Text(
                                  _formatDate(article.createdAt),
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF94A3B8),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Text(
                                  "Read",
                                  style: TextStyle(
                                    fontSize: 10.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.seed,
                                  ),
                                ),
                                SizedBox(width: 2.w),
                                Icon(Icons.arrow_forward_rounded, size: 12.sp, color: AppColors.seed),
                              ],
                            ),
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
      ),
    );
  }

  // Large Fallback Graphic
  Widget _buildLargeImageFallback() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.seed.withValues(alpha: 0.85),
            const Color(0xFF880E4F),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            HugeIcon(icon: HugeIcons.strokeRoundedNews01, size: 36.sp, color: Colors.white.withValues(alpha: 0.85)),
            SizedBox(height: 6.h),
            Text(
              "Aabroo Travel Guide",
              style: TextStyle(
                color: Colors.white,
                fontSize: 13.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Small Fallback Graphic
  Widget _buildSmallImageFallback() {
    return Container(
      color: const Color(0xFFF1F5F9),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.article_outlined, size: 24.sp, color: const Color(0xFF94A3B8)),
            SizedBox(height: 3.h),
            Text(
              "Guide",
              style: TextStyle(
                fontSize: 9.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Loading Shimmer List
  Widget _buildLoadingShimmer() {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 32.h),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade200,
        highlightColor: Colors.grey.shade50,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Bar Shimmer
            Container(
              height: 48.h,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14.r)),
            ),
            SizedBox(height: 14.h),

            // Chips Shimmer
            Row(
              children: List.generate(
                3,
                (index) => Container(
                  margin: EdgeInsets.only(right: 10.w),
                  width: 90.w,
                  height: 34.h,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20.r)),
                ),
              ),
            ),
            SizedBox(height: 20.h),

            // Featured Card Shimmer
            Container(
              height: 260.h,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18.r)),
            ),
            SizedBox(height: 20.h),

            // List Card Shimmers
            ...List.generate(
              3,
              (index) => Container(
                margin: EdgeInsets.only(bottom: 14.h),
                height: 125.h,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.r)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // No Filtered Results State
  Widget _buildNoFilteredResultsState(String query, String category) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(18.w),
              decoration: const BoxDecoration(
                color: Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedSearch01,
                size: 38.sp,
                color: const Color(0xFF94A3B8),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              "No Guides Found",
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              query.isNotEmpty
                  ? "We couldn't find any guides matching '$query'. Try another search term."
                  : "No guides available under '$category' category right now.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.sp,
                color: const Color(0xFF64748B),
                height: 1.4,
              ),
            ),
            SizedBox(height: 18.h),
            ElevatedButton(
              onPressed: () {
                _searchController.clear();
                _selectedCategoryNotifier.value = 'All';
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              ),
              child: Text(
                "Reset Filters",
                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Empty State (No Articles in API)
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(22.w),
              decoration: const BoxDecoration(
                color: AppColors.seedLightest,
                shape: BoxShape.circle,
              ),
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedNews01,
                size: 46.sp,
                color: AppColors.seed,
              ),
            ),
            SizedBox(height: 18.h),
            Text(
              "No Travel Guides Yet",
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              "Check back soon for new travel stories, destination tips and news.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5.sp,
                color: const Color(0xFF64748B),
                height: 1.4,
              ),
            ),
            SizedBox(height: 20.h),
            ElevatedButton.icon(
              onPressed: _fetchArticles,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: Text("Refresh", style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600)),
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

  // Error State Widget
  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(18.w),
              decoration: BoxDecoration(color: Colors.red.shade50, shape: BoxShape.circle),
              child: Icon(Icons.error_outline_rounded, size: 44.sp, color: Colors.red.shade400),
            ),
            SizedBox(height: 16.h),
            Text(
              "Failed to Load Guides",
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.sp, color: const Color(0xFF64748B), height: 1.4),
            ),
            SizedBox(height: 20.h),
            ElevatedButton.icon(
              onPressed: _fetchArticles,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: Text("Try Again", style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600)),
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
