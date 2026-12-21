import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/constant/app_urls.dart';
import '../../domain/entities/get_review_response_entities.dart';
import '../bloc/review/review_bloc.dart';

class HomeCustomerReviewsSection extends StatefulWidget {
  const HomeCustomerReviewsSection({super.key});

  @override
  State<HomeCustomerReviewsSection> createState() => _HomeCustomerReviewsSectionState();
}

class _HomeCustomerReviewsSectionState extends State<HomeCustomerReviewsSection> {
  @override
  void initState() {
    super.initState();
    context.read<ReviewBloc>().add(const GetReviewEvent());
  }

  static String _getImageUrl(dynamic photo) {
    if (photo == null) return '';
    final str = photo.toString().trim();
    if (str.isEmpty || str.toLowerCase() == 'null' || str.toLowerCase() == 'undefined') return '';
    if (str.startsWith('http://') || str.startsWith('https://')) return str;
    var base = AppUrls.imageBaseUrl.trim();
    final prefix = base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    final path = str.startsWith('/') ? str.substring(1) : str;
    return '$prefix/$path';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReviewBloc, ReviewState>(
      builder: (context, state) {
        if (state is ReviewInitial || state is ReviewLoadingState) {
          return Padding(
            padding: EdgeInsets.only(bottom: 18.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Customer Reviews",
                        style: GoogleFonts.montserrat(color: const Color(0xFF0F172A), fontWeight: FontWeight.bold, letterSpacing: -0.3),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        "What travelers say about us",
                        style: GoogleFonts.montserrat(color: const Color(0xFF64748B), fontSize: 11.sp, fontWeight: FontWeight.w400),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 14.h),
                _buildShimmerReviewCard(),
              ],
            ),
          );
        }

        if (state is ReviewSuccessState) {
          final reviews = state.getReviewResponseEntities.data ?? [];
          if (reviews.isEmpty) {
            return const SizedBox.shrink();
          }

          final screenWidth = MediaQuery.of(context).size.width;
          final double cardWidth = (screenWidth * 0.78).clamp(260.0, 340.0);

          return Padding(
            padding: EdgeInsets.only(bottom: 18.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section Header
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Customer Reviews",
                      style: GoogleFonts.montserrat(color: const Color(0xFF0F172A), fontWeight: FontWeight.bold, letterSpacing: -0.3),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      "What travelers say about us",
                      style: GoogleFonts.montserrat(color: const Color(0xFF64748B), fontSize: 11.sp, fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 14.h),

              // Reviews Carousel
              if (reviews.length == 1)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: SizedBox(
                    height: 145.h,
                    child: _buildReviewCard(review: reviews.first, width: double.infinity),
                  ),
                )
              else
                SizedBox(
                  height: 145.h,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    itemCount: reviews.length,
                    separatorBuilder: (context, index) => SizedBox(width: 12.w),
                    itemBuilder: (context, index) {
                      final review = reviews[index];
                      return _buildReviewCard(review: review, width: cardWidth);
                    },
                  ),
                ),
            ],
          ),
        );
      }

        // On failure or other states when data is null/empty, don't show the section
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildReviewCard({required GetReviewResponseDataEntities review, required double width}) {
    final name = (review.reviewerName ?? '').toString().trim().isNotEmpty ? review.reviewerName.toString().trim() : 'Verified Guest';

    final initials = name.isNotEmpty ? name.split(' ').where((e) => e.isNotEmpty).map((e) => e[0]).take(2).join('').toUpperCase() : 'VG';

    final ratingStr = (review.rating ?? '5.0').toString().trim();
    final photoUrl = _getImageUrl(review.profilePicture);

    final serviceType = (review.serviceType ?? '').toString().trim();

    String formattedDate = '';
    if (review.createdAt != null) {
      try {
        formattedDate = DateFormat('MMM d, yyyy').format(review.createdAt!);
      } catch (_) {
        formattedDate = '';
      }
    }

    return Container(
      width: width,
      padding: EdgeInsets.all(13.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.025), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Avatar + Name & Verified Pill + Star Rating
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Avatar
              Container(
                width: 36.w,
                height: 36.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                ),
                clipBehavior: Clip.antiAlias,
                child: photoUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: photoUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Center(
                          child: Text(
                            initials,
                            style: GoogleFonts.montserrat(color: const Color(0xFF334155), fontSize: 11.sp, fontWeight: FontWeight.w700),
                          ),
                        ),
                        errorWidget: (context, url, error) => Center(
                          child: Text(
                            initials,
                            style: GoogleFonts.montserrat(color: const Color(0xFF334155), fontSize: 11.sp, fontWeight: FontWeight.w700),
                          ),
                        ),
                      )
                    : Center(
                        child: Text(
                          initials,
                          style: GoogleFonts.montserrat(color: const Color(0xFF334155), fontSize: 11.sp, fontWeight: FontWeight.w700),
                        ),
                      ),
              ),

              SizedBox(width: 8.w),

              // Name & Subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.montserrat(color: const Color(0xFF0F172A), fontSize: 11.5.sp, fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 1.5.h),
                    Row(
                      children: [
                        Icon(Icons.verified_rounded, color: const Color(0xFF0284C7), size: 11.sp),
                        SizedBox(width: 2.w),
                        Text(
                          serviceType.isNotEmpty ? "$serviceType Traveler" : "Verified",
                          style: GoogleFonts.montserrat(color: const Color(0xFF0284C7), fontSize: 9.sp, fontWeight: FontWeight.w600),
                        ),
                        if (formattedDate.isNotEmpty) ...[
                          Text(
                            " • ",
                            style: GoogleFonts.montserrat(color: const Color(0xFF94A3B8), fontSize: 9.sp),
                          ),
                          Flexible(
                            child: Text(
                              formattedDate,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.montserrat(color: const Color(0xFF94A3B8), fontSize: 9.sp),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(width: 6.w),

              // Rating Tag
              Container(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(6.r),
                  border: Border.all(color: const Color(0xFFFDE68A), width: 0.8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 14),
                    SizedBox(width: 2.w),
                    Text(
                      ratingStr,
                      style: GoogleFonts.montserrat(color: const Color(0xFFB45309), fontSize: 10.sp, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 10.h),

          // Review Body Text
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Text(
                review.body?.toString() ?? '',
                style: GoogleFonts.montserrat(color: const Color(0xFF475569), fontSize: 10.5.sp, height: 1.4, fontWeight: FontWeight.w400),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerReviewCard() {
    final screenWidth = MediaQuery.of(context).size.width;
    final double cardWidth = (screenWidth * 0.78).clamp(260.0, 340.0);

    return SizedBox(
      height: 145.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        itemCount: 2,
        separatorBuilder: (context, index) => SizedBox(width: 12.w),
        itemBuilder: (context, index) {
          return Shimmer.fromColors(
            baseColor: Colors.grey.shade200,
            highlightColor: Colors.grey.shade100,
            child: Container(
              height: 145.h,
              width: cardWidth,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.r)),
            ),
          );
        },
      ),
    );
  }
}
