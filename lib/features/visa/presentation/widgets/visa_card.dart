import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:fly_mm_trip/core/constant/app_urls.dart';
import 'package:fly_mm_trip/core/utilities/amount_formatter.dart';
import '../../domain/entities/get_visa_list_response_entities.dart';

class VisaCard extends StatelessWidget {
  final GetVisaListResponseDataEntities visa;
  final VoidCallback onTap;
  final String? countryName;

  const VisaCard({
    super.key,
    required this.visa,
    required this.onTap,
    this.countryName,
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
    final double visaFee = double.tryParse(visa.visaFee?.toString() ?? '0') ?? 0;
    final double processingFee = double.tryParse(visa.processingFee?.toString() ?? '0') ?? 0;
    final double totalFee = visaFee + processingFee;

    final String rawCountry = (countryName != null && countryName!.isNotEmpty && countryName != "All Country")
        ? countryName!
        : (visa.countryName?.toString() ?? '');
    final String displayCountry = _isValid(rawCountry) ? rawCountry.trim() : '';
    final String visaType = _isValid(visa.type) ? visa.type.toString().trim() : 'Visa';
    final String maxVal = _isValid(visa.maxValidity) ? visa.maxValidity.toString().trim() : '';
    final String stayVal = _isValid(visa.stayValidity) ? visa.stayValidity.toString().trim() : '';

    final rawFile = visa.file?.toString().trim() ?? '';
    final String imageUrl;
    if (rawFile.isEmpty) {
      imageUrl = '';
    } else if (rawFile.startsWith('http://') || rawFile.startsWith('https://')) {
      imageUrl = rawFile;
    } else {
      final base = AppUrls.imageBaseUrl.endsWith('/')
          ? AppUrls.imageBaseUrl.substring(0, AppUrls.imageBaseUrl.length - 1)
          : AppUrls.imageBaseUrl;
      final path = rawFile.startsWith('/') ? rawFile.substring(1) : rawFile;
      imageUrl = '$base/$path';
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
            // Left Image
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: SizedBox(
                width: 108.w,
                height: 112.h,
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
                        errorWidget: (context, url, error) => _buildPlaceholder(),
                      )
                    else
                      _buildPlaceholder(),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.35),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (visa.processingType != null && visa.processingType.toString().isNotEmpty)
                      Positioned(
                        bottom: 6.h,
                        left: 6.w,
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          child: Text(
                            visa.processingType.toString(),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 12.w),

            // Right Details
            Expanded(
              child: SizedBox(
                height: 112.h,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Country and Type badges
                        Row(
                          children: [
                            if (displayCountry.isNotEmpty)
                              Flexible(
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.5.h),
                                  margin: EdgeInsets.only(right: 6.w),
                                  decoration: BoxDecoration(
                                    color: AppColors.seed.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                  child: Text(
                                    displayCountry,
                                    style: TextStyle(
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.seed,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.5.h),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(6.r),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Text(
                                visaType,
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 5.h),

                        // Title
                        Text(
                          "${maxVal.isNotEmpty ? '$maxVal Days ' : ''}$visaType".trim(),
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                            height: 1.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (stayVal.isNotEmpty) ...[
                          SizedBox(height: 4.h),
                          Row(
                            children: [
                              Icon(Icons.schedule, size: 12.sp, color: Colors.grey.shade600),
                              SizedBox(width: 4.w),
                              Text(
                                "Stay up to $stayVal days",
                                style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),

                    // Price & Action Button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Total fee",
                              style: TextStyle(fontSize: 10.sp, color: Colors.grey.shade500),
                            ),
                            Text(
                              "BDT ${amountFormatter(totalFee)}",
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.seed,
                              ),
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
                                "Apply",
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

  Widget _buildPlaceholder() {
    return Container(
      color: AppColors.seed.withValues(alpha: 0.08),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            HugeIcon(
              icon: HugeIcons.strokeRoundedPassport,
              color: AppColors.seed,
              size: 28.sp,
            ),
            SizedBox(height: 4.h),
            Text(
              "VISA",
              style: TextStyle(
                color: AppColors.seed,
                fontSize: 10.sp,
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
