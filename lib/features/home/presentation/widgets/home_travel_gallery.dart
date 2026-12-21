import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/constant/app_urls.dart';
import '../../domain/entities/gallery_response_entities.dart';
import '../bloc/gallery/gallery_bloc.dart';

class HomeTravelGallerySection extends StatelessWidget {
  const HomeTravelGallerySection({super.key});

  static String _getImageUrl(dynamic attachment) {
    if (attachment == null) return '';
    final str = attachment.toString().trim();
    if (str.isEmpty) return '';
    if (str.startsWith('http://') || str.startsWith('https://')) return str;
    final base = AppUrls.imageBaseUrl;
    final prefix = base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    final path = str.startsWith('/') ? str.substring(1) : str;
    return '$prefix/$path';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GalleryBloc, GalleryState>(
      builder: (context, state) {
        if (state is GalleryInitial) {
          context.read<GalleryBloc>().add(const GetGalleryEvent());
          return _buildShimmerSection();
        }

        if (state is GalleryLoadingState) {
          return _buildShimmerSection();
        }

        if (state is GallerySuccessState) {
          final items = state.galleryResponseEntities.data ?? [];
          if (items.isEmpty) {
            return const SizedBox.shrink();
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Text(
                  "Travel Gallery",
                  style: TextStyle(color: const Color(0xFF0F172A), fontSize: 18.sp, fontWeight: FontWeight.w800, letterSpacing: -0.3),
                ),
              ),

              SizedBox(height: 14.h),

              // Gallery Items List
              SizedBox(
                height: 195.h,
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: items.length,
                  separatorBuilder: (context, index) => SizedBox(width: 14.w),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return _buildGalleryCard(context, item);
                  },
                ),
              ),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildGalleryCard(BuildContext context, GalleryResponseDataEntities item) {
    final imageUrl = _getImageUrl(item.attachment);
    final title = (item.title ?? '').toString().trim();
    final description = (item.description ?? '').toString().trim();

    return Container(
      width: 205.w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Photo
            SizedBox(
              height: 110.h,
              width: double.infinity,
              child: imageUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Shimmer.fromColors(
                        baseColor: Colors.grey.shade300,
                        highlightColor: Colors.grey.shade100,
                        child: Container(color: Colors.white),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: const Color(0xFF1E293B),
                        child: const Icon(Icons.photo_size_select_actual_rounded, color: Colors.white54),
                      ),
                    )
                  : Container(
                      color: const Color(0xFF1E293B),
                      child: const Icon(Icons.photo_size_select_actual_rounded, color: Colors.white54),
                    ),
            ),

            // Text Info
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title.isNotEmpty)
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: const Color(0xFF0F172A), fontSize: 13.sp, fontWeight: FontWeight.w800),
                    ),
                  if (title.isNotEmpty && description.isNotEmpty) SizedBox(height: 4.h),
                  if (description.isNotEmpty)
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: const Color(0xFF64748B), fontSize: 10.5.sp, height: 1.3),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Shimmer.fromColors(
                baseColor: Colors.grey.shade200,
                highlightColor: Colors.grey.shade100,
                child: Container(
                  width: 130.w,
                  height: 20.h,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
                ),
              ),
              Shimmer.fromColors(
                baseColor: Colors.grey.shade200,
                highlightColor: Colors.grey.shade100,
                child: Container(
                  width: 60.w,
                  height: 16.h,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 14.h),
        SizedBox(
          height: 195.h,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 3,
            separatorBuilder: (context, index) => SizedBox(width: 14.w),
            itemBuilder: (context, index) {
              return Shimmer.fromColors(
                baseColor: Colors.grey.shade200,
                highlightColor: Colors.grey.shade100,
                child: Container(
                  width: 205.w,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.r)),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
