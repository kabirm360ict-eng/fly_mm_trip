import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/utilities/amount_formatter.dart';
import '../../../flight_booking_history/presentation/widgets/copy_button.dart';
import '../../domain/entities/umrah_booking_list_response_entities.dart';
import 'umrah_booking_status_chip.dart';

class UmrahBookingCard extends StatelessWidget {
  final UmrahBookingListResponseDataEntities booking;
  final VoidCallback? onTap;

  const UmrahBookingCard({super.key, required this.booking, this.onTap});

  bool _isValid(dynamic val) {
    if (val == null) return false;
    final str = val.toString().trim();
    if (str.isEmpty) return false;
    final lower = str.toLowerCase();
    return lower != 'null' && lower != 'undefined' && lower != 'n/a' && lower != '--' && lower != '-';
  }

  @override
  Widget build(BuildContext context) {
    final double price = double.tryParse(booking.pricePerPerson?.toString() ?? '0') ?? 0.0;
    final double discount = double.tryParse(booking.discount?.toString() ?? '0') ?? 0.0;
    final String discType = booking.discountType?.toString().toUpperCase() ?? '';
    final int adults = int.tryParse(booking.travelerAdult?.toString() ?? '1') ?? 1;
    final int children = int.tryParse(booking.travelerChild?.toString() ?? '0') ?? 0;
    final int totalTravelers = (adults + children) > 0 ? (adults + children) : 1;

    double unitFinalPrice = price;
    if (discount > 0) {
      if (discType == 'PERCENTAGE') {
        unitFinalPrice = price - (price * discount / 100);
      } else {
        unitFinalPrice = price - discount;
      }
      if (unitFinalPrice < 0) unitFinalPrice = 0;
    }
    final double totalPrice = unitFinalPrice * totalTravelers;

    final rawBookingId = (booking.bookingId ?? booking.umrahId)?.toString().trim() ?? '';
    final bool hasValidBookingId = _isValid(rawBookingId);
    final bookingIdStr = hasValidBookingId ? rawBookingId : '';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200, width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16.r),
          onTap:
              onTap ??
              () {
                final targetId = booking.bookingId?.toString() ?? booking.umrahId?.toString();
                if (targetId != null && targetId.isNotEmpty) {
                  Navigator.pushNamed(context, AppRoutes.umrahBookingDetailsPage, arguments: targetId);
                }
              },
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header: Mosque Icon + Package Name + Status Chip
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.all(10.w),
                      decoration: BoxDecoration(color: AppColors.seedLight, borderRadius: BorderRadius.circular(12.r)),
                      child: Icon(Icons.mosque_rounded, color: AppColors.seed, size: 22.sp),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isValid(booking.packageName) ? booking.packageName.toString().trim() : 'Umrah Package',
                            style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w700, color: Colors.black87, height: 1.25),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 6.h),
                          if (bookingIdStr.isNotEmpty)
                            Row(
                              children: [
                                Text(
                                  'ID: $bookingIdStr',
                                  style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: Colors.grey.shade600),
                                ),
                                SizedBox(width: 6.w),
                                CopyButton(textToCopy: bookingIdStr),
                              ],
                            ),
                          if (booking.createdAt != null) ...[
                            SizedBox(height: 4.h),
                            Row(
                              children: [
                                Icon(Icons.access_time_rounded, size: 12.sp, color: Colors.grey.shade500),
                                SizedBox(width: 4.w),
                                Text(
                                  DateFormat('dd MMM yyyy, hh:mm a').format(booking.createdAt!.toLocal()),
                                  style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    UmrahBookingStatusChip(status: booking.status),
                  ],
                ),

                Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
                ),

                // Middle Info: Contact & Travelers
                Builder(
                  builder: (context) {
                    final rawContact = booking.contactName?.toString().trim() ?? '';
                    final bool hasValidContact = rawContact.isNotEmpty &&
                        rawContact.toLowerCase() != 'null' &&
                        rawContact.toLowerCase() != 'undefined';
                    final rawEmail = booking.contactEmail?.toString().trim();
                    final bool hasValidEmail = rawEmail != null &&
                        rawEmail.isNotEmpty &&
                        rawEmail.toLowerCase() != 'null' &&
                        rawEmail.toLowerCase() != 'undefined';

                    return Row(
                      children: [
                        // Contact Info
                        Expanded(
                          child: hasValidContact
                              ? _buildInfoItem(
                                  icon: Icons.person_outline_rounded,
                                  label: 'Contact Person',
                                  value: rawContact,
                                  subValue: hasValidEmail ? rawEmail : null,
                                )
                              : _buildInfoItem(
                                  icon: Icons.mosque_outlined,
                                  label: 'Package Type',
                                  value: 'Umrah Package',
                                ),
                        ),
                        Container(
                          height: 36.h,
                          width: 1,
                          color: Colors.grey.shade200,
                          margin: EdgeInsets.symmetric(horizontal: 10.w),
                        ),
                        // Travelers Info
                        Expanded(
                          child: _buildInfoItem(
                            icon: Icons.group_outlined,
                            label: 'Travelers',
                            value: '$adults Adult${adults > 1 ? 's' : ''}',
                            subValue: children > 0 ? '$children Child${children > 1 ? 'ren' : ''}' : null,
                          ),
                        ),
                      ],
                    );
                  },
                ),

                if (price > 0 || discount > 0) ...[
                  SizedBox(height: 12.h),

                  // Price Per Person & Discount Tag (if any)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.sell_outlined, size: 14.sp, color: Colors.grey.shade600),
                            SizedBox(width: 6.w),
                            Text(
                              'Price/Person: ',
                              style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600),
                            ),
                            Text(
                              'BDT ${amountFormatter(price)}',
                              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: Colors.black87),
                            ),
                          ],
                        ),
                        if (discount > 0)
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                            decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(6.r)),
                            child: Text(
                              discType == 'PERCENTAGE' ? '${discount.toStringAsFixed(0)}% OFF' : 'BDT ${amountFormatter(discount)} OFF',
                              style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: AppColors.seed),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],

                Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
                ),

                // Footer: Total Price + View Details Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Estimated Total',
                          style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'BDT ${amountFormatter(totalPrice)}',
                          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800, color: AppColors.seed),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Text(
                          'View Details',
                          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700, color: AppColors.seed),
                        ),
                        SizedBox(width: 4.w),
                        Icon(Icons.arrow_forward_ios_rounded, size: 13.sp, color: AppColors.seed),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem({required IconData icon, required String label, required String value, String? subValue}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14.sp, color: Colors.grey.shade500),
            SizedBox(width: 4.w),
            Text(
              label,
              style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.black87),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (subValue != null && subValue.isNotEmpty) ...[
          SizedBox(height: 2.h),
          Text(
            subValue,
            style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }
}
