import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
                  child: CachedNetworkImage(
                    imageUrl: imageUrl.isNotEmpty ? imageUrl : 'https://via.placeholder.com/400x200?text=No+Image',
                    height: 180.h,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(color: Colors.grey.shade100),
                    errorWidget: (context, url, error) => Container(
                      color: Colors.grey.shade100,
                      child: Icon(Icons.broken_image_rounded, color: Colors.grey.shade300, size: 40.sp),
                    ),
                  ),
                ),
                if (rating > 0)
                  Positioned(
                    top: 12.h,
                    right: 12.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(20.r),
                        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star_rounded, color: Colors.amber, size: 16.sp),
                          SizedBox(width: 4.w),
                          Text(
                            rating.toString(),
                            style: TextStyle(color: Colors.white, fontSize: 13.sp, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),

            // Details Section
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isRefundable != null) ...[
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            border: Border.all(color: isRefundable ? Colors.green : Colors.red, width: 1),
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          child: Text(
                            isRefundable ? 'Refundable' : 'Non-Refundable',
                            style: TextStyle(color: isRefundable ? Colors.green : Colors.red, fontSize: 10.sp, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (hasValidAddress) ...[
                    SizedBox(height: 8.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HugeIcon(icon: HugeIcons.strokeRoundedLocation01, color: Colors.grey.shade500, size: 14.sp),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Text(
                            address,
                            style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  SizedBox(height: 12.h),

                  // Meal Plan
                  Builder(
                    builder: (context) {
                      final roomBoarding = roomDetail?.boardingDetails;
                      final detailsBoarding = hotel.details?.boardingDetails;
                      final boardingDetails = (roomBoarding != null && roomBoarding.isNotEmpty)
                          ? roomBoarding
                          : (detailsBoarding != null && detailsBoarding.isNotEmpty ? detailsBoarding : null);

                      if (boardingDetails != null && boardingDetails.isNotEmpty) {
                        final bText = boardingDetails.first.toString().trim();
                        if (bText.isEmpty || bText.toLowerCase() == 'null' || bText.toLowerCase() == 'undefined') {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: EdgeInsets.only(bottom: 12.h),
                          child: Row(
                            children: [
                              HugeIcon(icon: HugeIcons.strokeRoundedRestaurant01, color: Colors.grey.shade700, size: 16.sp),
                              SizedBox(width: 8.w),
                              Text(
                                'Meal Plan: ',
                                style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade700),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(4.r)),
                                child: Text(
                                  bText,
                                  style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: Colors.black),
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),

                  // Facilities
                  if (_getFacilitiesList().isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: Wrap(
                        spacing: 8.w,
                        runSpacing: 8.h,
                        children: [
                          ..._getFacilitiesList().take(3).map((f) => _buildFacilityChip(Icons.check, f)),
                          if (_getFacilitiesList().length > 3)
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                              decoration: BoxDecoration(color: Colors.grey.shade700, borderRadius: BorderRadius.circular(12.r)),
                              child: Text(
                                '+${_getFacilitiesList().length - 3} more',
                                style: TextStyle(fontSize: 11.sp, color: Colors.white, fontWeight: FontWeight.w500),
                              ),
                            ),
                        ],
                      ),
                    ),

                  SizedBox(height: 16.h),
                  Divider(color: Colors.grey.shade200, height: 1, thickness: 1),
                  SizedBox(height: 16.h),

                  // Bottom Price and Button Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Price on Bottom Left
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Price',
                              style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              '$currency ${amountFormatter(price.toStringAsFixed(0))}',
                              style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.w900, color: AppColors.seed, height: 1),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'for $noOfNights Night${noOfNights > 1 ? 's' : ''}, per room',
                              style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
                            ),
                            if (tax > 0)
                              Text(
                                '+ $currency ${tax.toStringAsFixed(0)} tax',
                                style: TextStyle(fontSize: 10.sp, color: Colors.grey.shade400),
                              ),
                          ],
                        ),
                      ),

                      SizedBox(width: 12.w),
                      // View Details on Bottom Right
                      ElevatedButton(
                        onPressed: onTap,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.seed,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                        ),
                        child: Text(
                          'View Details',
                          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold),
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
    );
  }

  Widget _buildFacilityChip(IconData icon, String label) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(color: Colors.cyan.shade50, borderRadius: BorderRadius.circular(12.r)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.sp, color: Colors.teal),
          SizedBox(width: 4.w),
          Text(
            label,
            style: TextStyle(fontSize: 11.sp, color: Colors.teal.shade700, fontWeight: FontWeight.w500),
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
