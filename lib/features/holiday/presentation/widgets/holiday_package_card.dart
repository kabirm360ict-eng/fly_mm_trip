import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:fly_mm_trip/core/constant/app_urls.dart';
import 'package:fly_mm_trip/core/utilities/amount_formatter.dart';
import '../../domain/entities/list_of_tour_package_entities.dart';

class HolidayPackageCard extends StatelessWidget {
  final ListOfTourPackageDataEntities package;
  final VoidCallback onTap;

  const HolidayPackageCard({super.key, required this.package, required this.onTap});

  bool _isValid(dynamic val) {
    if (val == null) return false;
    final str = val.toString().trim();
    if (str.isEmpty) return false;
    final lower = str.toLowerCase();
    return lower != 'null' && lower != 'undefined' && lower != 'n/a' && lower != '--' && lower != '-';
  }

  @override
  Widget build(BuildContext context) {
    final String title = _isValid(package.title) ? package.title.toString().trim() : 'Holiday Package';
    final int? days = int.tryParse(package.duration?.toString().trim() ?? '');
    final int? nights = int.tryParse(package.durationNight?.toString().trim() ?? '');
    final String durationLabel;
    if (days != null && days > 0 && nights != null && nights > 0) {
      durationLabel = '${days}D / ${nights}N';
    } else if (days != null && days > 0) {
      durationLabel = '$days ${days == 1 ? 'Day' : 'Days'}';
    } else if (nights != null && nights > 0) {
      durationLabel = '$nights ${nights == 1 ? 'Night' : 'Nights'}';
    } else {
      durationLabel = '';
    }
    final String tourType = _isValid(package.tourType)
        ? package.tourType.toString().trim()
        : (_isValid(package.type) ? package.type.toString().trim() : '');
    final String cityName = _isValid(package.cityName) ? package.cityName.toString().trim() : '';
    final String countryName = _isValid(package.countryName) ? package.countryName.toString().trim() : '';
    final String location = [if (cityName.isNotEmpty) cityName, if (countryName.isNotEmpty) countryName].join(', ');

    final rawPhoto = package.photo?.toString().trim() ?? '';
    final String imageUrl;
    if (rawPhoto.isEmpty) {
      imageUrl = '';
    } else if (rawPhoto.startsWith('http://') || rawPhoto.startsWith('https://')) {
      imageUrl = rawPhoto;
    } else {
      final base = AppUrls.imageBaseUrl.endsWith('/')
          ? AppUrls.imageBaseUrl.substring(0, AppUrls.imageBaseUrl.length - 1)
          : AppUrls.imageBaseUrl;
      final path = rawPhoto.startsWith('/') ? rawPhoto.substring(1) : rawPhoto;
      imageUrl = '$base/$path';
    }

    // Price calculation
    final double adultPrice = double.tryParse(package.b2CAdultPrice?.toString() ?? '0') ?? 0.0;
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
            // Left Image Section
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: SizedBox(
                width: 114.w,
                height: 122.h,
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
                    if (durationLabel.isNotEmpty)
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
                                durationLabel,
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
                height: 122.h,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Location & Tour Type Tag
                        Row(
                          children: [
                            if (location.isNotEmpty)
                              Expanded(
                                child: Row(
                                  children: [
                                    HugeIcon(icon: HugeIcons.strokeRoundedLocation01, color: AppColors.seed, size: 12.sp),
                                    SizedBox(width: 3.w),
                                    Expanded(
                                      child: Text(
                                        location,
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize: 11.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (tourType.isNotEmpty)
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                                margin: EdgeInsets.only(left: 4.w),
                                decoration: BoxDecoration(
                                  color: AppColors.seed.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                                child: Text(
                                  tourType.toUpperCase(),
                                  style: TextStyle(
                                    color: AppColors.seed,
                                    fontSize: 8.5.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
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
                        if (package.groupSize != null)
                          Padding(
                            padding: EdgeInsets.only(top: 4.h),
                            child: Row(
                              children: [
                                HugeIcon(icon: HugeIcons.strokeRoundedUserGroup, color: Colors.grey.shade500, size: 12.sp),
                                SizedBox(width: 4.w),
                                Text(
                                  'Max ${package.groupSize} Persons Group',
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
              icon: HugeIcons.strokeRoundedAirplaneTakeOff01,
              color: AppColors.seed,
              size: 26.sp,
            ),
            SizedBox(height: 4.h),
            Text(
              "TOUR",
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
