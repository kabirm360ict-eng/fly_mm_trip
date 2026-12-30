// ignore_for_file: unnecessary_underscores

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/utilities/amount_formatter.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/entities/hotel_rooms_request_entitites.dart';
import '../../domain/entities/hotel_rooms_response_entitites.dart';
import '../../domain/entities/hotel_search_response_entities.dart';
import '../bloc/hotel_rooms/hotel_rooms_bloc.dart';
import '../bloc/hotel_rooms/hotel_rooms_event.dart';
import '../bloc/hotel_rooms/hotel_rooms_state.dart';
import '../../../../app/routes/app_routes.dart';
import '../widgets/hotel_room_filter_chip.dart';
import 'hotel_room_recheck_page.dart';
import '../../../auth/presentation/pages/sign_in_page.dart';
import '../../../../core/widgets/navigation_service.dart';

class HotelAvailableRoomPageArgs {
  final HotelResponseEntity? hotel;
  final dynamic hcode;
  final dynamic searchId;
  final String? hotelName;
  final int noOfNights;

  const HotelAvailableRoomPageArgs({this.hotel, this.hcode, this.searchId, this.hotelName, this.noOfNights = 1});
}

class HotelAvailableRoomPage extends StatelessWidget {
  final HotelAvailableRoomPageArgs args;

  const HotelAvailableRoomPage({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    final hcode = args.hotel?.hotelCode ?? args.hcode;
    final searchId = args.hotel?.searchId ?? args.searchId;

    return BlocProvider(
      create: (context) => getIt<HotelRoomsBloc>()..add(GetHotelRoomsEvent(HotelRoomsRequestEntities(hcode: hcode, searchId: searchId))),
      child: _HotelAvailableRoomView(args: args),
    );
  }
}

class _HotelAvailableRoomView extends StatefulWidget {
  final HotelAvailableRoomPageArgs args;

  const _HotelAvailableRoomView({required this.args});

  @override
  State<_HotelAvailableRoomView> createState() => _HotelAvailableRoomViewState();
}

class _HotelAvailableRoomViewState extends State<_HotelAvailableRoomView> {
  final ValueNotifier<String> _selectedRoomTypeNotifier = ValueNotifier<String>('All');

  @override
  void dispose() {
    _selectedRoomTypeNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hotelName = widget.args.hotel?.name?.toString() ?? widget.args.hotelName ?? 'Hotel Rooms';
    final noOfNights = widget.args.noOfNights;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Available Rooms',
        subtitle: '$hotelName • $noOfNights Night${noOfNights > 1 ? 's' : ''}',
        // backgroundColor: Colors.white,
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: BlocBuilder<HotelRoomsBloc, HotelRoomsState>(
                builder: (context, state) {
                  if (state is HotelRoomsLoadingState) {
                    return _buildShimmerLoading();
                  }

                  if (state is HotelRoomsFailureState) {
                    return _buildErrorView(context, state.message);
                  }

                  if (state is HotelRoomsSuccessState) {
                    final allOffers = state.response.data ?? [];
                    if (allOffers.isEmpty) {
                      return _buildEmptyView('No available rooms found for this hotel.');
                    }

                    // Extract distinct room types for filter
                    final roomTypes = <String>{};
                    for (final offer in allOffers) {
                      if (offer.rooms != null) {
                        for (final r in offer.rooms!) {
                          final t = r.roomType?.toString().trim();
                          if (t != null && t.isNotEmpty) {
                            roomTypes.add(t);
                          }
                        }
                      }
                    }

                    return ValueListenableBuilder<String>(
                      valueListenable: _selectedRoomTypeNotifier,
                      builder: (context, selectedRoomType, _) {
                        // Filter list by selected room type
                        final filteredOffers = selectedRoomType == 'All'
                            ? allOffers
                            : allOffers.where((offer) {
                                return offer.rooms?.any(
                                      (r) => r.roomType?.toString().trim().toLowerCase() == selectedRoomType.toLowerCase(),
                                    ) ??
                                    false;
                              }).toList();

                        return Column(
                          children: [
                            // Room Types Filter Section
                            if (roomTypes.isNotEmpty) _buildRoomTypeFilter(roomTypes.toList(), allOffers, selectedRoomType),

                            // Filtered Room Cards Count
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${filteredOffers.length} Room Option${filteredOffers.length > 1 ? 's' : ''} Found',
                                    style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: Colors.grey.shade700),
                                  ),
                                  if (selectedRoomType != 'All')
                                    GestureDetector(
                                      onTap: () => _selectedRoomTypeNotifier.value = 'All',
                                      child: Text(
                                        'Clear Filter',
                                        style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: AppColors.seed),
                                      ),
                                    ),
                                ],
                              ),
                            ),

                            // List of Room Cards
                            Expanded(
                              child: filteredOffers.isEmpty
                                  ? _buildEmptyView('No rooms match "$selectedRoomType"')
                                  : ListView.separated(
                                      padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 20.h, top: 4.h),
                                      itemCount: filteredOffers.length,
                                      separatorBuilder: (_, __) => SizedBox(height: 14.h),
                                      itemBuilder: (context, index) {
                                        return _buildRoomCard(filteredOffers[index]);
                                      },
                                    ),
                            ),
                          ],
                        );
                      },
                    );
                  }

                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomTypeFilter(List<String> roomTypes, List<HotelRoomsResponseDataEntities> allOffers, String selectedRoomType) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 16.w),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: [
            // "All" filter chip
            HotelRoomFilterChip(
              title: 'All',
              count: allOffers.length,
              isSelected: selectedRoomType == 'All',
              onTap: () => _selectedRoomTypeNotifier.value = 'All',
            ),
            ...roomTypes.map((type) {
              final count = allOffers.where((offer) {
                return offer.rooms?.any((r) => r.roomType?.toString().trim().toLowerCase() == type.toLowerCase()) ?? false;
              }).length;

              return Padding(
                padding: EdgeInsets.only(left: 8.w),
                child: HotelRoomFilterChip(
                  title: type,
                  count: count,
                  isSelected: selectedRoomType.toLowerCase() == type.toLowerCase(),
                  onTap: () => _selectedRoomTypeNotifier.value = type,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomCard(HotelRoomsResponseDataEntities offer) {
    final room = (offer.rooms != null && offer.rooms!.isNotEmpty) ? offer.rooms!.first : null;
    final roomTitle = room?.roomType?.toString() ?? room?.description?.toString() ?? 'Standard Room';
    final roomDesc = room?.description?.toString() ?? '';

    final adults = room?.noOfAdults != null ? int.tryParse(room!.noOfAdults.toString()) ?? 1 : 1;
    final children = room?.noOfChildren != null ? int.tryParse(room!.noOfChildren.toString()) ?? 0 : 0;
    final noOfRooms = offer.noOfRooms != null ? int.tryParse(offer.noOfRooms.toString()) ?? 1 : 1;

    // Refundability
    final bool isRefundable = offer.refundable == true;

    // Boarding
    String boardingText = 'Room Only';
    if (offer.boardingDetails != null && offer.boardingDetails!.isNotEmpty) {
      boardingText = offer.boardingDetails!.join(', ');
    } else if (offer.rateComments?.mealplan != null && offer.rateComments!.mealplan.toString().trim().isNotEmpty) {
      boardingText = offer.rateComments!.mealplan.toString().trim();
    } else if (offer.includesBoarding == true) {
      boardingText = 'Boarding Included';
    }

    // Pricing
    final currency = offer.currency?.toString() ?? 'BDT';
    final priceDetails = offer.priceDetails;
    final totalPrice = double.tryParse(priceDetails?.totalPrice?.toString() ?? priceDetails?.price?.toString() ?? '0') ?? 0.0;
    final tax = double.tryParse(priceDetails?.tax?.toString() ?? '0') ?? 0.0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Room Title & Refundable Badge
          Padding(
            padding: EdgeInsets.all(14.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(10.r)),
                      child: Icon(Icons.hotel_rounded, color: AppColors.seed, size: 20.sp),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            roomTitle,
                            style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: Colors.black87, height: 1.25),
                          ),
                          if (roomDesc.isNotEmpty && roomDesc != roomTitle) ...[
                            SizedBox(height: 3.h),
                            Text(
                              roomDesc,
                              style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600, height: 1.3),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    // Refundability Badge
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: isRefundable ? Colors.green.shade50 : Colors.red.shade50,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: isRefundable ? Colors.green.shade300 : Colors.red.shade200),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isRefundable ? Icons.check_circle_outline_rounded : Icons.cancel_outlined,
                            color: isRefundable ? Colors.green.shade700 : Colors.red.shade700,
                            size: 13.sp,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            isRefundable ? 'Refundable' : 'Non-Refundable',
                            style: TextStyle(
                              color: isRefundable ? Colors.green.shade800 : Colors.red.shade800,
                              fontWeight: FontWeight.bold,
                              fontSize: 10.5.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),

                // Features Chips
                Wrap(
                  spacing: 6.w,
                  runSpacing: 6.h,
                  children: [
                    _buildInfoBadge(
                      Icons.people_outline,
                      '$adults Adult${adults > 1 ? 's' : ''}${children > 0 ? ', $children ${children > 1 ? 'Children' : 'Child'}' : ''}',
                    ),
                    _buildInfoBadge(Icons.meeting_room_outlined, '$noOfRooms Room${noOfRooms > 1 ? 's' : ''}'),
                    _buildInfoBadge(
                      Icons.restaurant_menu_rounded,
                      boardingText,
                      bgColor: Colors.amber.shade50,
                      color: Colors.amber.shade900,
                    ),
                  ],
                ),
              ],
            ),
          ),

          Divider(height: 1, color: Colors.grey.shade200),

          // Pricing & Action Button Row
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total for ${widget.args.noOfNights} Night${widget.args.noOfNights > 1 ? 's' : ''}',
                        style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        '$currency ${amountFormatter(totalPrice.toStringAsFixed(0))}',
                        style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w900, color: AppColors.seed, height: 1.1),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        tax > 0 ? '+ $currency ${amountFormatter(tax.toStringAsFixed(0))} tax' : 'Taxes included',
                        style: TextStyle(fontSize: 10.5.sp, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    String rawImageUrl = '';
                    final imgs = widget.args.hotel?.images;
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

                    final recheckArgs = HotelRoomRecheckPageArgs(
                      searchId: widget.args.hotel?.searchId ?? widget.args.searchId,
                      hotelCode: widget.args.hotel?.hotelCode ?? widget.args.hcode,
                      noOfNights: widget.args.noOfNights,
                      hotelName: widget.args.hotel?.name?.toString() ?? widget.args.hotelName,
                      hotelAddress:
                          widget.args.hotel?.contactDetails?.address?.toString() ?? widget.args.hotel?.contactDetails?.cityCode?.toString(),
                      hotelImage: imageUrl,
                      selectedRoomOffer: offer,
                      hotel: widget.args.hotel,
                    );

                    if (!AuthService.isLoggedIn) {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.signIn,
                        arguments: SignInPageArgs(targetRoute: AppRoutes.hotelRoomRecheckPage, targetArguments: recheckArgs),
                      );
                      return;
                    }

                    Navigator.pushNamed(context, AppRoutes.hotelRoomRecheckPage, arguments: recheckArgs);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.seed,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 11.h),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.r)),
                    // elevation: 3,
                    // shadowColor: AppColors.seed.withValues(alpha: 0.3),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Book Now',
                        style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.bold, letterSpacing: 0.3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBadge(IconData icon, String label, {Color? color, Color? bgColor}) {
    final textColor = color ?? Colors.grey.shade800;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(color: bgColor ?? Colors.grey.shade100, borderRadius: BorderRadius.circular(6.r)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.sp, color: textColor),
          SizedBox(width: 4.w),
          Text(
            label,
            style: TextStyle(fontSize: 11.sp, color: textColor, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return Column(
      children: [
        // Top Filter Chips Shimmer Skeleton
        Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 16.w),
            child: Row(
              children: [
                Container(
                  width: 58.w,
                  height: 32.h,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20.r)),
                ),
                SizedBox(width: 8.w),
                Container(
                  width: 140.w,
                  height: 32.h,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20.r)),
                ),
                SizedBox(width: 8.w),
                Container(
                  width: 110.w,
                  height: 32.h,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20.r)),
                ),
              ],
            ),
          ),
        ),

        // Count Text Placeholder Shimmer
        Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
            child: Row(
              children: [
                Container(
                  width: 130.w,
                  height: 14.h,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
                ),
              ],
            ),
          ),
        ),

        // Realistic Room Card Shimmers
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 20.h, top: 4.h),
            itemCount: 4,
            separatorBuilder: (_, __) => SizedBox(height: 14.h),
            itemBuilder: (_, __) => _buildShimmerRoomCard(),
          ),
        ),
      ],
    );
  }

  Widget _buildShimmerRoomCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Icon + Title/Subtitle + Badge
            Padding(
              padding: EdgeInsets.all(14.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Square Bed Icon Box
                      Container(
                        width: 36.w,
                        height: 36.w,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10.r)),
                      ),
                      SizedBox(width: 10.w),
                      // Title & Subtitle lines
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 130.w,
                              height: 15.h,
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
                            ),
                            SizedBox(height: 6.h),
                            Container(
                              width: 175.w,
                              height: 12.h,
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),
                      // Refundability Badge pill
                      Container(
                        width: 80.w,
                        height: 24.h,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.r)),
                      ),
                    ],
                  ),
                  SizedBox(height: 14.h),

                  // Feature Chips Row
                  Row(
                    children: [
                      Container(
                        width: 66.w,
                        height: 22.h,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6.r)),
                      ),
                      SizedBox(width: 6.w),
                      Container(
                        width: 58.w,
                        height: 22.h,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6.r)),
                      ),
                      SizedBox(width: 6.w),
                      Container(
                        width: 76.w,
                        height: 22.h,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6.r)),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Divider(height: 1, color: Colors.grey.shade200),

            // Footer: Price Details + Action Button
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 85.w,
                        height: 11.h,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(3.r)),
                      ),
                      SizedBox(height: 5.h),
                      Container(
                        width: 110.w,
                        height: 18.h,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
                      ),
                      SizedBox(height: 5.h),
                      Container(
                        width: 70.w,
                        height: 10.h,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(3.r)),
                      ),
                    ],
                  ),
                  // Book Now Button placeholder
                  Container(
                    width: 100.w,
                    height: 38.h,
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30.r)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: 54.sp, color: Colors.red.shade400),
            SizedBox(height: 14.h),
            Text(
              'Failed to load available rooms',
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 6.h),
            Text(
              message,
              style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),
            ElevatedButton.icon(
              onPressed: () {
                final hcode = widget.args.hotel?.hotelCode ?? widget.args.hcode;
                final searchId = widget.args.hotel?.searchId ?? widget.args.searchId;
                context.read<HotelRoomsBloc>().add(GetHotelRoomsEvent(HotelRoomsRequestEntities(hcode: hcode, searchId: searchId)));
              },
              icon: Icon(Icons.refresh_rounded, size: 18.sp),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.r)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyView(String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            HugeIcon(icon: HugeIcons.strokeRoundedBedDouble, size: 48.sp, color: Colors.grey.shade400),
            SizedBox(height: 12.h),
            Text(
              message,
              style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
