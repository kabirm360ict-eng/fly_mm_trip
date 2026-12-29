import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';

import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:fly_mm_trip/core/utilities/amount_formatter.dart';
import '../../domain/entities/hotel_search_response_entities.dart';

class HotelCard extends StatelessWidget {
  final HotelResponseEntity hotel;
  final int noOfNights;
  final VoidCallback onTap;

  const HotelCard({super.key, required this.hotel, required this.noOfNights, required this.onTap});

  @override
  Widget build(BuildContext context) {
    String rawImageUrl = '';
    final imgs = hotel.images;
    if (imgs != null) {
      if (imgs.mainImage != null && imgs.mainImage.toString().trim().isNotEmpty) {
        rawImageUrl = imgs.mainImage.toString().trim();
      } else if (imgs.additionalImages != null && imgs.additionalImages!.isNotEmpty) {
        rawImageUrl = imgs.additionalImages!.first.imageUrl?.toString().trim() ?? '';
      }
    }

    final String imageUrl = rawImageUrl.isNotEmpty
        ? (rawImageUrl.startsWith('http') ? rawImageUrl : 'https://images.grnconnect.com/$rawImageUrl')
        : '';

    final String name = hotel.name?.toString() ?? 'Unknown Hotel';
    final String rawAddress = (hotel.contactDetails?.address?.toString() ?? hotel.contactDetails?.cityCode?.toString() ?? '').trim();
    final bool hasValidAddress = rawAddress.isNotEmpty &&
        rawAddress.toLowerCase() != 'null' &&
        rawAddress.toLowerCase() != 'undefined' &&
        !rawAddress.toLowerCase().contains('location unavailable') &&
        !rawAddress.toLowerCase().contains('not available');
    final String address = hasValidAddress ? rawAddress : '';
    final double rating = double.tryParse(hotel.category?.toString() ?? '0') ?? 0.0;

    final roomDetail = (hotel.roomDetails != null && hotel.roomDetails!.isNotEmpty) ? hotel.roomDetails!.first : null;
    final double price = double.tryParse(hotel.priceDetails?.totalPrice?.toString() ?? '0') ?? 0.0;
    final double tax = double.tryParse(hotel.priceDetails?.tax?.toString() ?? '0') ?? 0.0;
    final String currency = hotel.currency?.toString() ?? 'BDT';

    bool? isRefundable;
    if (hotel.refundable != null) {
      isRefundable = hotel.refundable;
    } else if (roomDetail?.cancellationPolicy != null) {
      final policy = roomDetail!.cancellationPolicy.toString().toLowerCase();
      if (policy.contains('non-refundable')) {
        isRefundable = false;
      } else if (policy.contains('refundable')) {
        isRefundable = true;
      }
    }

    final roomBoarding = roomDetail?.boardingDetails;
    final detailsBoarding = hotel.details?.boardingDetails;
    final boardingDetails = (roomBoarding != null && roomBoarding.isNotEmpty)
        ? roomBoarding
        : (detailsBoarding != null && detailsBoarding.isNotEmpty ? detailsBoarding : null);
    String mealPlan = '';
    if (boardingDetails != null && boardingDetails.isNotEmpty) {
      final bText = boardingDetails.first.toString().trim();
      if (bText.isNotEmpty && bText.toLowerCase() != 'null' && bText.toLowerCase() != 'undefined') {
        mealPlan = bText;
      }
    }

    final facilitiesList = _getFacilitiesList();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.75), width: 1.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Image Header with Rating & Refundable Badges
              Stack(
                children: [
                  SizedBox(
                    height: 170.h,
                    width: double.infinity,
                    child: imageUrl.isNotEmpty
                        ? CachedNetworkImage(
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
                        : _buildPlaceholder(),
                  ),
                  if (rating > 0)
                    Positioned(
                      top: 10.h,
                      right: 10.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
                        decoration: BoxDecoration(
                          color: AppColors.heroDarkStart.withValues(alpha: 0.82),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.star_rounded, color: const Color(0xFFFBBF24), size: 14.sp),
                            SizedBox(width: 3.w),
                            Text(
                              rating == rating.roundToDouble()
                                  ? rating.toInt().toString()
                                  : rating.toStringAsFixed(1),
                              style: GoogleFonts.montserrat(
                                color: AppColors.surface,
                                fontSize: 11.5.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (isRefundable != null)
                    Positioned(
                      top: 10.h,
                      left: 10.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
                        decoration: BoxDecoration(
                          color: isRefundable
                              ? const Color(0xFFECFDF5).withValues(alpha: 0.96)
                              : const Color(0xFFFEF2F2).withValues(alpha: 0.96),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6.r,
                              height: 6.r,
                              decoration: BoxDecoration(
                                color: isRefundable ? AppColors.success : AppColors.seed,
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: 5.w),
                            Text(
                              isRefundable ? 'Refundable' : 'Non-Refundable',
                              style: GoogleFonts.montserrat(
                                color: isRefundable ? const Color(0xFF047857) : const Color(0xFFB91C1C),
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),

              // 2. Details Body
              Padding(
                padding: EdgeInsets.all(14.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.montserrat(
                        fontSize: 15.5.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.2,
                        height: 1.25,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (hasValidAddress) ...[
                      SizedBox(height: 5.h),
                      Row(
                        children: [
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedLocation01,
                            color: AppColors.textSecondary,
                            size: 13.sp,
                          ),
                          SizedBox(width: 4.w),
                          Expanded(
                            child: Text(
                              address,
                              style: GoogleFonts.montserrat(
                                fontSize: 11.5.sp,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],

                    if (mealPlan.isNotEmpty || facilitiesList.isNotEmpty) ...[
                      SizedBox(height: 10.h),
                      Wrap(
                        spacing: 6.w,
                        runSpacing: 6.h,
                        children: [
                          if (mealPlan.isNotEmpty)
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFBEB),
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(color: const Color(0xFFFDE68A)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  HugeIcon(
                                    icon: HugeIcons.strokeRoundedRestaurant01,
                                    color: const Color(0xFFB45309),
                                    size: 12.sp,
                                  ),
                                  SizedBox(width: 4.w),
                                  Text(
                                    mealPlan,
                                    style: GoogleFonts.montserrat(
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFFB45309),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ...facilitiesList.take(3).map(_buildFacilityChip),
                          if (facilitiesList.length > 3)
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                              decoration: BoxDecoration(
                                color: AppColors.borderLight,
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Text(
                                '+${facilitiesList.length - 3}',
                                style: GoogleFonts.montserrat(
                                  fontSize: 10.sp,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],

                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      child: Divider(color: AppColors.borderLight, height: 1, thickness: 1),
                    ),

                    // 3. Price & CTA Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TOTAL PRICE ($noOfNights ${noOfNights == 1 ? 'NIGHT' : 'NIGHTS'})',
                                style: GoogleFonts.montserrat(
                                  fontSize: 9.5.sp,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                '$currency ${amountFormatter(price.toStringAsFixed(0))}',
                                style: GoogleFonts.montserrat(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.seed,
                                  letterSpacing: -0.3,
                                  height: 1.1,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (tax > 0) ...[
                                SizedBox(height: 2.h),
                                Text(
                                  '+ $currency ${tax.toStringAsFixed(0)} tax',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 10.sp,
                                    color: AppColors.textSecondary.withValues(alpha: 0.8),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        SizedBox(width: 10.w),
                        ElevatedButton(
                          onPressed: onTap,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.seed,
                            foregroundColor: AppColors.surface,
                            elevation: 0,
                            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 11.h),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
                          ),
                          child: Text(
                            'View Details',
                            style: GoogleFonts.montserrat(
                              fontSize: 12.5.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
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

  Widget _buildPlaceholder() {
    return Container(
      color: AppColors.borderLight,
      child: Center(
        child: Icon(Icons.hotel_outlined, color: AppColors.textSecondary.withValues(alpha: 0.45), size: 42.sp),
      ),
    );
  }

  Widget _buildFacilityChip(String label) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_rounded, size: 11.sp, color: AppColors.textSecondary),
          SizedBox(width: 3.w),
          Text(
            label,
            style: GoogleFonts.montserrat(
              fontSize: 10.sp,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  List<String> _getFacilitiesList() {
    if (hotel.facilities == null) return [];
    final String facStr = hotel.facilities.toString().trim();
    if (facStr.isEmpty || facStr.toLowerCase() == 'null' || facStr.toLowerCase() == 'undefined') return [];
    List<String> rawList = [];
    if (facStr.contains(';')) {
      rawList = facStr.split(';').map((e) => e.trim()).toList();
    } else if (facStr.contains(',')) {
      rawList = facStr.split(',').map((e) => e.trim()).toList();
    } else {
      rawList = [facStr];
    }
    return rawList.where((e) => e.isNotEmpty && e.toLowerCase() != 'null' && e.toLowerCase() != 'undefined').toList();
  }
}
