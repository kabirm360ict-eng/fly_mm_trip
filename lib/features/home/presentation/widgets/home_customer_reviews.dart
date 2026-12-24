import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/constant/app_colors.dart';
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
    final base = AppUrls.imageBaseUrl.trim();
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
                _buildSectionHeader(),
                SizedBox(height: 14.h),
                _buildShimmerReviewCard(),
              ],
            ),
          );
        }

        if (state is ReviewSuccessState) {
          final reviews = state.getReviewResponseEntities.data ?? [];
          if (reviews.isEmpty) return const SizedBox.shrink();

          final screenWidth = MediaQuery.of(context).size.width;
          final double cardWidth = (screenWidth * 0.80).clamp(270.0, 345.0);

          return Padding(
            padding: EdgeInsets.only(bottom: 18.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader(),
                SizedBox(height: 14.h),
                if (reviews.length == 1)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: SizedBox(
                      height: 184.h,
                      child: _buildReviewCard(review: reviews.first, width: double.infinity),
                    ),
                  )
                else
                  SizedBox(
                    height: 184.h,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      itemCount: reviews.length,
                      separatorBuilder: (context, index) => SizedBox(width: 12.w),
                      itemBuilder: (context, index) => _buildReviewCard(review: reviews[index], width: cardWidth),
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

  Widget _buildSectionHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Customer Reviews',
            style: GoogleFonts.montserrat(
              color: AppColors.textPrimary,
              fontSize: 16.sp,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            'What travelers say about us',
            style: GoogleFonts.montserrat(
              color: AppColors.textSecondary,
              fontSize: 11.sp,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard({required GetReviewResponseDataEntities review, required double width}) {
    final name = (review.reviewerName ?? '').toString().trim().isNotEmpty
        ? review.reviewerName.toString().trim()
        : 'Verified Guest';

    final initials = name
        .split(' ')
        .where((e) => e.isNotEmpty)
        .map((e) => e[0])
        .take(2)
        .join('')
        .toUpperCase();

    final ratingVal = double.tryParse((review.rating ?? '5').toString().trim()) ?? 5.0;
    final ratingStr = ratingVal.toStringAsFixed(1);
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
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Quote badge + Rating badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 28.w,
                height: 28.w,
                decoration: BoxDecoration(
                  color: AppColors.seedLight,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                alignment: Alignment.center,
                child: Icon(Icons.format_quote_rounded, color: AppColors.seed, size: 17.sp),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.scaffoldBg,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: AppColors.borderLight, width: 1.0),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star_rounded, color: Colors.amber.shade600, size: 14.sp),
                    SizedBox(width: 3.w),
                    Text(
                      ratingStr,
                      style: GoogleFonts.montserrat(
                        color: AppColors.textPrimary,
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 10.h),

          // Review Body
          Expanded(
            child: Text(
              review.body?.toString().trim() ?? '',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.montserrat(
                color: AppColors.textPrimary.withValues(alpha: 0.85),
                fontSize: 11.5.sp,
                height: 1.45,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),

          SizedBox(height: 8.h),
          const Divider(height: 1, color: AppColors.borderLight),
          SizedBox(height: 9.h),

          // Bottom Author Row
          Row(
            children: [
              Container(
                width: 34.w,
                height: 34.w,
                decoration: const BoxDecoration(
                  color: AppColors.heroDarkEnd,
                  shape: BoxShape.circle,
                ),
                clipBehavior: Clip.antiAlias,
                child: photoUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: photoUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => _buildInitials(initials),
                        errorWidget: (_, __, ___) => _buildInitials(initials),
                      )
                    : _buildInitials(initials),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.montserrat(
                        color: AppColors.textPrimary,
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    Row(
                      children: [
                        Icon(Icons.verified_rounded, color: AppColors.success, size: 11.sp),
                        SizedBox(width: 3.w),
                        Text(
                          serviceType.isNotEmpty ? '$serviceType Traveler' : 'Verified',
                          style: GoogleFonts.montserrat(
                            color: AppColors.success,
                            fontSize: 9.5.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (formattedDate.isNotEmpty) ...[
                          Text(
                            ' • ',
                            style: GoogleFonts.montserrat(color: AppColors.textSecondary, fontSize: 9.5.sp),
                          ),
                          Flexible(
                            child: Text(
                              formattedDate,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.montserrat(color: AppColors.textSecondary, fontSize: 9.5.sp),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInitials(String initials) {
    return Center(
      child: Text(
        initials.isNotEmpty ? initials : 'VG',
        style: GoogleFonts.montserrat(
          color: AppColors.surface,
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildShimmerReviewCard() {
    final screenWidth = MediaQuery.of(context).size.width;
    final double cardWidth = (screenWidth * 0.80).clamp(270.0, 345.0);

    return SizedBox(
      height: 162.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        itemCount: 2,
        separatorBuilder: (context, index) => SizedBox(width: 12.w),
        itemBuilder: (context, index) {
          return Shimmer.fromColors(
            baseColor: AppColors.borderLight,
            highlightColor: AppColors.surface,
            child: Container(
              height: 162.h,
              width: cardWidth,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18.r),
              ),
            ),
          );
        },
      ),
    );
  }
}
