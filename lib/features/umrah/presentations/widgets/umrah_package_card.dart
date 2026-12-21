import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:fly_mm_trip/core/constant/app_urls.dart';
import 'package:fly_mm_trip/core/utilities/amount_formatter.dart';
import '../../domain/entities/get_umrah_package_response_entities.dart';

class UmrahPackageCard extends StatelessWidget {
  final GetUmrahPackageResponseDataEntities package;
  final VoidCallback onTap;

  const UmrahPackageCard({
    super.key,
    required this.package,
    required this.onTap,
  });

  bool _isValid(dynamic val) {
    if (val == null) return false;
    final str = val.toString().trim();
    if (str.isEmpty) return false;
    final lower = str.toLowerCase();
    return lower != 'null' && lower != 'undefined' && lower != 'n/a' && lower != '--' && lower != '-';
  }

  @override
  Widget build(BuildContext context) {
    final String title = _isValid(package.packageName) ? package.packageName.toString().trim() : 'Umrah Package';
    final String duration = _isValid(package.duration) ? package.duration.toString().trim() : '';
    final String groupSize = _isValid(package.groupSize) ? package.groupSize.toString().trim() : '';
    final DateTime? validTill = package.validTillDate;

    // Image URL extraction
    String imageUrl = '';
    if (package.images != null && package.images!.isNotEmpty) {
      final rawPhoto = package.images!.first.photo?.toString().trim() ?? '';
      if (rawPhoto.isNotEmpty) {
        if (rawPhoto.startsWith('http://') || rawPhoto.startsWith('https://')) {
          imageUrl = rawPhoto;
        } else {
          final base = AppUrls.imageBaseUrl.endsWith('/')
              ? AppUrls.imageBaseUrl.substring(0, AppUrls.imageBaseUrl.length - 1)
              : AppUrls.imageBaseUrl;
          final path = rawPhoto.startsWith('/') ? rawPhoto.substring(1) : rawPhoto;
          imageUrl = '$base/$path';
        }
      }
    }

    // Price calculation
    final double adultPrice = double.tryParse(package.b2CPricePerPerson?.toString() ?? '0') ?? 0.0;
    final double discount = double.tryParse(package.b2CDiscount?.toString() ?? '0') ?? 0.0;
    final String discountType = package.b2CDiscountType?.toString().toUpperCase() ?? '';

    double finalPrice = adultPrice;
    if (discount > 0) {
      if (discountType == 'PERCENTAGE') {
        finalPrice = adultPrice - (adultPrice * discount / 100);
      } else {
        finalPrice = adultPrice - discount;
      }
      if (finalPrice < 0) finalPrice = 0;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Image Thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: SizedBox(
                width: 114.w,
                height: 124.h,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (imageUrl.isNotEmpty)
                      CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: Colors.grey.shade100,
                          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                        ),
                        errorWidget: (context, url, error) => _buildPlaceholderImage(),
                      )
                    else
                      _buildPlaceholderImage(),

                    // Subtle Bottom Gradient
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.5),
                            ],
                            stops: const [0.4, 1.0],
                          ),
                        ),
                      ),
                    ),

                    // Duration Badge (Bottom-left of image)
                    if (duration.isNotEmpty)
                      Positioned(
                        bottom: 6.h,
                        left: 6.w,
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.5.h),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              HugeIcon(icon: HugeIcons.strokeRoundedClock01, color: Colors.white, size: 10.sp),
                              SizedBox(width: 3.w),
                              Text(
                                '$duration Days',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9.5.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Discount Badge (Top-left of image)
                    if (discount > 0)
                      Positioned(
                        top: 6.h,
                        left: 6.w,
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: Colors.red.shade600,
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          child: Text(
                            discountType == 'PERCENTAGE' ? '${discount.toInt()}% OFF' : 'SAVE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 8.5.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 12.w),

            // Right Content Section
            Expanded(
              child: SizedBox(
                height: 124.h,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Tag Row
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                              decoration: BoxDecoration(
                                color: AppColors.seed.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  HugeIcon(
                                    icon: HugeIcons.strokeRoundedAlAqsaMosque,
                                    color: AppColors.seed,
                                    size: 11.sp,
                                  ),
                                  SizedBox(width: 3.w),
                                  Text(
                                    "UMRAH",
                                    style: TextStyle(
                                      color: AppColors.seed,
                                      fontSize: 9.sp,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (validTill != null) ...[
                              SizedBox(width: 6.w),
                              Expanded(
                                child: Text(
                                  'Till ${DateFormat('dd MMM').format(validTill.toLocal())}',
                                  style: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 9.5.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                        SizedBox(height: 5.h),

                        // Title
                        Text(
                          title,
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                            height: 1.25,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        // Group Size Meta
                        if (groupSize.isNotEmpty)
                          Padding(
                            padding: EdgeInsets.only(top: 4.h),
                            child: Row(
                              children: [
                                HugeIcon(icon: HugeIcons.strokeRoundedUserGroup, color: Colors.grey.shade500, size: 12.sp),
                                SizedBox(width: 4.w),
                                Text(
                                  '$groupSize Persons Group',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 10.5.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),

                    // Price and Action Button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (discount > 0 && adultPrice > finalPrice)
                              Text(
                                "BDT ${amountFormatter(adultPrice)}",
                                style: TextStyle(
                                  color: Colors.grey.shade400,
                                  fontSize: 9.sp,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              )
                            else
                              Text(
                                "Starts from",
                                style: TextStyle(color: Colors.grey.shade500, fontSize: 9.5.sp),
                              ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  "BDT ${amountFormatter(finalPrice)}",
                                  style: TextStyle(
                                    color: AppColors.seed,
                                    fontSize: 13.5.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 2.w),
                                Text(
                                  "/person",
                                  style: TextStyle(color: Colors.grey.shade500, fontSize: 9.5.sp),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                          decoration: BoxDecoration(
                            color: AppColors.seed,
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "View",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 3.w),
                              Icon(Icons.arrow_forward_ios, size: 9.sp, color: Colors.white),
                            ],
                          ),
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
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: AppColors.seed.withValues(alpha: 0.08),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            HugeIcon(
              icon: HugeIcons.strokeRoundedAlAqsaMosque,
              color: AppColors.seed,
              size: 28.sp,
            ),
            SizedBox(height: 4.h),
            Text(
              "UMRAH",
              style: TextStyle(
                color: AppColors.seed,
                fontSize: 9.5.sp,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
