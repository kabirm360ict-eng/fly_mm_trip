import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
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

    final hasImage = imageUrl.isNotEmpty;
    final processingType = _isValid(visa.processingType) ? visa.processingType.toString().trim() : '';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.75), width: 1.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(11.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Thumbnail
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: SizedBox(
                    width: 102.w,
                    height: 112.h,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (hasImage)
                          CachedNetworkImage(
                            imageUrl: imageUrl,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: AppColors.borderLight,
                              child: const Center(
                                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.seed),
                              ),
                            ),
                            errorWidget: (context, url, error) => _buildPlaceholder(),
                          )
                        else
                          _buildPlaceholder(),
                        if (hasImage)
                          Positioned.fill(
                            child: DecoratedBox(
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
                        if (processingType.isNotEmpty)
                          Positioned(
                            bottom: 6.h,
                            left: 6.w,
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.5.h),
                              decoration: BoxDecoration(
                                color: hasImage ? Colors.black.withValues(alpha: 0.65) : AppColors.heroDarkStart,
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                              child: Text(
                                processingType,
                                style: GoogleFonts.montserrat(
                                  color: AppColors.surface,
                                  fontSize: 8.5.sp,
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
                            // Country & Type badges
                            Row(
                              children: [
                                if (displayCountry.isNotEmpty)
                                  Flexible(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.5.h),
                                      margin: EdgeInsets.only(right: 6.w),
                                      decoration: BoxDecoration(
                                        color: AppColors.seedLightest,
                                        borderRadius: BorderRadius.circular(6.r),
                                      ),
                                      child: Text(
                                        displayCountry.toUpperCase(),
                                        style: GoogleFonts.montserrat(
                                          fontSize: 9.sp,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.seed,
                                          letterSpacing: 0.3,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.5.h),
                                  decoration: BoxDecoration(
                                    color: AppColors.borderLight,
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                  child: Text(
                                    visaType,
                                    style: GoogleFonts.montserrat(
                                      fontSize: 9.sp,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 6.h),

                            // Title
                            Text(
                              "${maxVal.isNotEmpty ? '$maxVal Days ' : ''}$visaType".trim(),
                              style: GoogleFonts.montserrat(
                                fontSize: 13.5.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                                letterSpacing: -0.2,
                                height: 1.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (stayVal.isNotEmpty) ...[
                              SizedBox(height: 4.h),
                              Row(
                                children: [
                                  Icon(Icons.schedule_rounded, size: 12.sp, color: AppColors.textSecondary),
                                  SizedBox(width: 4.w),
                                  Text(
                                    'Stay up to $stayVal days',
                                    style: GoogleFonts.montserrat(
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),

                        // Price & Apply CTA
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'TOTAL FEE',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 9.sp,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                                Text(
                                  '৳${amountFormatter(totalFee)}',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 14.5.sp,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.seed,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 6.h),
                              decoration: BoxDecoration(
                                color: AppColors.seed,
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Apply',
                                    style: GoogleFonts.montserrat(
                                      color: AppColors.surface,
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(width: 2.w),
                                  Icon(Icons.chevron_right_rounded, size: 14.sp, color: AppColors.surface),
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
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.seedLightest, Color(0xFFFDECEC)],
        ),
      ),
      child: Center(
        child: Padding(
          padding: EdgeInsets.only(bottom: 14.h),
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
                'VISA',
                style: GoogleFonts.montserrat(
                  color: AppColors.seed,
                  fontSize: 9.5.sp,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
