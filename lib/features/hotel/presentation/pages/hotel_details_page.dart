import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:fly_mm_trip/core/utilities/amount_formatter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/custom_bottom_booking_bar.dart';
import '../../domain/entities/hotel_search_response_entities.dart';
import 'hotel_available_room_page.dart';

class HotelDetailsPageArgs {
  final HotelResponseEntity hotel;
  final int noOfNights;

  HotelDetailsPageArgs({required this.hotel, required this.noOfNights});
}

class HotelDetailsPage extends StatefulWidget {
  final HotelResponseEntity hotel;
  final int noOfNights;

  const HotelDetailsPage({super.key, required this.hotel, required this.noOfNights});

  @override
  State<HotelDetailsPage> createState() => _HotelDetailsPageState();
}

class _HotelDetailsPageState extends State<HotelDetailsPage> {
  final ScrollController _scrollController = ScrollController();

  final ValueNotifier<bool> _isAboutExpandedNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _isPoliciesExpandedNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<int> _currentPageNotifier = ValueNotifier<int>(0);

  final List<String> _images = [];

  @override
  void initState() {
    super.initState();
    _extractImages();
  }

  void _extractImages() {
    _images.clear();
    final imgs = widget.hotel.images;
    if (imgs != null) {
      if (imgs.mainImage != null) {
        _addImageUrl(imgs.mainImage);
      }
      if (imgs.additionalImages != null) {
        for (var item in imgs.additionalImages!) {
          _addImageUrl(item.imageUrl);
        }
      }
    }
  }

  void _addImageUrl(dynamic raw) {
    if (raw == null) return;
    String url = raw.toString().trim();
    if (url.isEmpty || url.toLowerCase() == 'null') return;
    final fullUrl = url.startsWith('http') ? url : 'https://images.grnconnect.com/$url';
    if (!_images.contains(fullUrl)) {
      _images.add(fullUrl);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _currentPageNotifier.dispose();
    _isAboutExpandedNotifier.dispose();
    _isPoliciesExpandedNotifier.dispose();
    super.dispose();
  }

  bool get _hasAbout {
    final desc = widget.hotel.description?.toString().trim() ?? '';
    return desc.isNotEmpty && desc.toLowerCase() != 'null' && desc.toLowerCase() != 'undefined';
  }

  bool get _hasHotelInfo {
    final hotel = widget.hotel;
    final contact = hotel.contactDetails;
    final paymentTypes = hotel.details?.paymentType;
    final suppCards = hotel.suppCards;
    final boarding = hotel.details?.boardingDetails;
    final inclusions = hotel.details?.otherInclusions;
    final hasValidPhone =
        contact?.phone != null &&
        contact!.phone.toString().trim().isNotEmpty &&
        !contact.phone.toString().toLowerCase().contains('not available') &&
        contact.phone.toString().toLowerCase() != 'null' &&
        contact.phone.toString().toLowerCase() != 'undefined';
    final hasValidEmail =
        contact?.email != null &&
        contact!.email.toString().trim().isNotEmpty &&
        !contact.email.toString().toLowerCase().contains('not available') &&
        contact.email.toString().toLowerCase() != 'null' &&
        contact.email.toString().toLowerCase() != 'undefined';
    final hasValidWebsite =
        contact?.websiteUrl != null &&
        contact!.websiteUrl.toString().trim().isNotEmpty &&
        !contact.websiteUrl.toString().toLowerCase().contains('not available') &&
        contact.websiteUrl.toString().toLowerCase() != 'null' &&
        contact.websiteUrl.toString().toLowerCase() != 'undefined';
    final hasAddress = contact?.address != null &&
        contact!.address.toString().trim().isNotEmpty &&
        contact.address.toString().toLowerCase() != 'null' &&
        contact.address.toString().toLowerCase() != 'undefined';
    final hasPayment = (paymentTypes != null && paymentTypes.isNotEmpty) || (suppCards != null && suppCards.isNotEmpty);
    final hasBoarding = boarding != null && boarding.isNotEmpty;
    final hasInclusions = inclusions != null && inclusions.isNotEmpty;
    final hasRefund = hotel.refundable != null;
    return hasPayment || hasBoarding || hasInclusions || hasValidWebsite || hasValidPhone || hasValidEmail || hasAddress || hasRefund;
  }

  bool get _hasFacilities {
    final facStr = widget.hotel.facilities?.toString().trim() ?? '';
    if (facStr.isEmpty || facStr.toLowerCase() == 'null' || facStr.toLowerCase() == 'undefined') return false;
    final list = (facStr.contains(';') ? facStr.split(';') : facStr.split(',')).map((e) => e.trim()).toList();
    list.removeWhere((e) => e.isEmpty || e.toLowerCase() == 'null' || e.toLowerCase() == 'undefined');
    return list.isNotEmpty;
  }

  bool get _hasPolicies {
    final details = widget.hotel.details;
    final remarks = details?.rateComments?.remarks?.toString().trim() ?? '';
    final paxComments = details?.rateComments?.paxComments?.toString().trim() ?? '';
    final roomDetail = (widget.hotel.roomDetails != null && widget.hotel.roomDetails!.isNotEmpty) ? widget.hotel.roomDetails!.first : null;
    final cancel = roomDetail?.cancellationPolicy?.toString().trim() ?? '';
    return (remarks.isNotEmpty && remarks.toLowerCase() != 'null' && remarks.toLowerCase() != 'undefined') ||
        (paxComments.isNotEmpty && paxComments.toLowerCase() != 'null' && paxComments.toLowerCase() != 'undefined') ||
        (cancel.isNotEmpty && cancel.toLowerCase() != 'null' && cancel.toLowerCase() != 'undefined');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderInfo(),
                  if (_hasAbout) ...[SizedBox(height: 20.h), _buildAboutSection()],
                  if (_hasHotelInfo) ...[SizedBox(height: 20.h), _buildHotelInformation()],
                  if (_hasFacilities) ...[SizedBox(height: 20.h), _buildFacilitiesSection()],
                  if (_hasPolicies) ...[SizedBox(height: 20.h), _buildPoliciesSection()],
                  SizedBox(height: 24.h),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomButton(),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 300.h,
      pinned: true,
      elevation: 0,
      leading: Padding(
        padding: EdgeInsets.all(8.w),
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.8), shape: BoxShape.circle),
            child: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 20.sp),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (_images.isEmpty)
              Container(
                color: Colors.grey.shade200,
                child: Icon(Icons.broken_image, size: 50.sp, color: Colors.grey),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  return CarouselSlider.builder(
                    itemCount: _images.length,
                    options: CarouselOptions(
                      height: constraints.maxHeight,
                      viewportFraction: 1.0,
                      autoPlay: true,
                      autoPlayInterval: const Duration(seconds: 4),
                      onPageChanged: (index, reason) {
                        _currentPageNotifier.value = index;
                      },
                    ),
                    itemBuilder: (context, index, realIndex) {
                      return CachedNetworkImage(
                        imageUrl: _images[index],
                        fit: BoxFit.cover,
                        width: double.infinity,
                        placeholder: (context, url) => Container(color: Colors.grey.shade200),
                        errorWidget: (context, url, error) => Container(
                          color: Colors.grey.shade200,
                          child: Icon(Icons.broken_image_rounded, color: Colors.grey.shade400, size: 40.sp),
                        ),
                      );
                    },
                  );
                },
              ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 100.h,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black.withValues(alpha: 0.7), Colors.transparent],
                  ),
                ),
              ),
            ),
            if (_images.length > 1)
              Positioned(
                bottom: 16.h,
                left: 0,
                right: 0,
                child: ValueListenableBuilder<int>(
                  valueListenable: _currentPageNotifier,
                  builder: (context, currentPage, _) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _images.length > 10 ? 10 : _images.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: EdgeInsets.symmetric(horizontal: 4.w),
                          height: 8.h,
                          width: currentPage == index ? 24.w : 8.w,
                          decoration: BoxDecoration(
                            color: currentPage == index ? AppColors.seed : Colors.white.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderInfo() {
    final hotel = widget.hotel;
    final rating = double.tryParse(hotel.category?.toString() ?? '') ?? 0.0;
    final address = (hotel.contactDetails?.address?.toString() ?? hotel.contactDetails?.cityCode?.toString() ?? '').trim();
    final bool hasValidAddress = address.isNotEmpty &&
        address.toLowerCase() != 'null' &&
        address.toLowerCase() != 'undefined' &&
        !address.toLowerCase().contains('not available') &&
        !address.toLowerCase().contains('location unavailable');

    final bool? isRefundable = hotel.refundable;
    final boarding = hotel.details?.boardingDetails;
    final boardingText = (boarding != null && boarding.isNotEmpty) ? boarding.first.toString().trim() : '';
    final bool hasValidBoarding = boardingText.isNotEmpty &&
        boardingText.toLowerCase() != 'null' &&
        boardingText.toLowerCase() != 'undefined';

    final promo = hotel.details?.promotionsDetails;
    final promoText = (promo != null && promo.isNotEmpty) ? promo.first.toString().trim() : '';
    final bool hasValidPromo = promoText.isNotEmpty &&
        promoText != '--' &&
        promoText.toLowerCase() != 'null' &&
        promoText.toLowerCase() != 'undefined';

    final bool hasPills = (isRefundable != null) || hasValidBoarding || hasValidPromo;
    final name = hotel.name?.toString().trim() ?? '';
    final bool hasName = name.isNotEmpty && name.toLowerCase() != 'null' && name != '--';

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  hasName ? name : 'Hotel Details',
                  style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.black87, height: 1.25),
                ),
              ),
              if (rating > 0)
                Container(
                  margin: EdgeInsets.only(left: 8.w),
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: Colors.amber.shade300),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded, color: Colors.amber.shade700, size: 16.sp),
                      SizedBox(width: 3.w),
                      Text(
                        rating.toInt().toString(),
                        style: TextStyle(color: Colors.amber.shade900, fontWeight: FontWeight.bold, fontSize: 12.sp),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          if (hasValidAddress) ...[
            SizedBox(height: 8.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 2.h),
                  child: HugeIcon(icon: HugeIcons.strokeRoundedLocation01, color: AppColors.seed, size: 16.sp),
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    address,
                    style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600, height: 1.4),
                  ),
                ),
              ],
            ),
          ],
          if (hasPills) ...[
            SizedBox(height: 14.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                // Refundable / Non-Refundable Pill
                if (isRefundable != null)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                    decoration: BoxDecoration(
                      color: isRefundable ? Colors.green.shade50 : Colors.red.shade50,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: isRefundable ? Colors.green.shade300 : Colors.red.shade200),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isRefundable ? Icons.check_circle_outline_rounded : Icons.cancel_outlined,
                          color: isRefundable ? Colors.green.shade700 : Colors.red.shade700,
                          size: 14.sp,
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          isRefundable ? 'Refundable' : 'Non-Refundable',
                          style: TextStyle(
                            color: isRefundable ? Colors.green.shade800 : Colors.red.shade800,
                            fontWeight: FontWeight.bold,
                            fontSize: 11.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                // Boarding / Meal Plan Pill
                if (hasValidBoarding)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: Colors.amber.shade300),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.restaurant_rounded, color: Colors.amber.shade900, size: 14.sp),
                        SizedBox(width: 5.w),
                        Text(
                          boardingText,
                          style: TextStyle(color: Colors.amber.shade900, fontWeight: FontWeight.bold, fontSize: 11.sp),
                        ),
                      ],
                    ),
                  ),
                // Promotion Pill
                if (hasValidPromo)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                    decoration: BoxDecoration(
                      color: AppColors.seed.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: AppColors.seed.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.local_offer_outlined, color: AppColors.seed, size: 13.sp),
                        SizedBox(width: 5.w),
                        Text(
                          promoText,
                          style: TextStyle(color: AppColors.seed, fontWeight: FontWeight.bold, fontSize: 11.sp),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAboutSection() {
    final desc = widget.hotel.description?.toString() ?? '';
    if (desc.isEmpty) return const SizedBox();

    return ValueListenableBuilder<bool>(
      valueListenable: _isAboutExpandedNotifier,
      builder: (context, isAboutExpanded, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: _buildSectionTitle('About This Hotel', HugeIcons.strokeRoundedInformationCircle),
                ),
                GestureDetector(
                  onTap: () => _isAboutExpandedNotifier.value = !_isAboutExpandedNotifier.value,
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isAboutExpanded ? 'Read Less' : 'Read More',
                        style: TextStyle(color: AppColors.seed, fontWeight: FontWeight.bold, fontSize: 13.sp),
                      ),
                      Icon(
                        isAboutExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                        color: AppColors.seed,
                        size: 18.sp,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: isAboutExpanded ? const BoxConstraints() : BoxConstraints(maxHeight: 100.h),
                child: ClipRect(
                  child: Html(
                    data: desc,
                    style: {
                      "body": Style(
                        margin: Margins.zero,
                        padding: HtmlPaddings.zero,
                        fontSize: FontSize(13.sp),
                        color: Colors.grey.shade700,
                        lineHeight: LineHeight.em(1.5),
                      ),
                      "p": Style(margin: Margins.only(bottom: 8.h)),
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHotelInformation() {
    final hotel = widget.hotel;
    final contact = hotel.contactDetails;
    final paymentTypes = hotel.details?.paymentType;
    final suppCards = hotel.suppCards;

    final bool isRefundable = hotel.refundable == true;
    final String refundabilityStr = isRefundable ? 'Refundable' : 'Non-Refundable';

    // Format payment methods
    List<String> payments = [];
    if (paymentTypes != null && paymentTypes.isNotEmpty) {
      payments.addAll(
        paymentTypes.map((p) {
          final str = p.toString();
          if (str == 'AT_WEB') return 'Online Payment';
          return str;
        }),
      );
    }
    if (suppCards != null && suppCards.isNotEmpty) {
      final cardNames = suppCards
          .map((c) {
            final str = c.toString().toUpperCase();
            if (str == 'MC') return 'MasterCard';
            if (str == 'VI') return 'Visa';
            return str;
          })
          .join(', ');
      payments.add('Cards ($cardNames)');
    }
    final paymentMethodsStr = payments.join(' • ');

    // Cancellation policy details
    String cancelDetails = '';
    if (hotel.cancellationPolicy != null) {
      if (hotel.cancellationPolicy?.freeCancellation == true) {
        cancelDetails = 'Free Cancellation available';
      } else if (hotel.cancellationPolicy?.details != null && hotel.cancellationPolicy!.details!.isNotEmpty) {
        final detail = hotel.cancellationPolicy!.details!.first;
        if (detail.fromDate != null) {
          final dateStr = detail.fromDate.toString().split('T').first;
          cancelDetails = 'Cancellation fee applies from $dateStr';
        }
      }
    }

    final hasValidPhone =
        contact?.phone != null && contact!.phone.toString().trim().isNotEmpty && !contact.phone.toString().toLowerCase().contains('not available');

    final hasValidEmail =
        contact?.email != null && contact!.email.toString().trim().isNotEmpty && !contact.email.toString().toLowerCase().contains('not available');

    final hasValidWebsite =
        contact?.websiteUrl != null &&
        contact!.websiteUrl.toString().trim().isNotEmpty &&
        !contact.websiteUrl.toString().toLowerCase().contains('not available');

    final boarding = hotel.details?.boardingDetails;
    final boardingStr = (boarding != null && boarding.isNotEmpty) ? boarding.join(', ') : '';

    final inclusions = hotel.details?.otherInclusions;
    final inclusionsStr = (inclusions != null && inclusions.isNotEmpty) ? inclusions.join(', ') : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Hotel Information', HugeIcons.strokeRoundedBuilding03),
        SizedBox(height: 12.h),
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 3))],
          ),
          child: Column(
            children: [
              // Refundability
              if (hotel.refundable != null)
                _buildInfoRow(
                  HugeIcons.strokeRoundedShield01,
                  'Refund Policy',
                  refundabilityStr,
                  valueColor: isRefundable ? Colors.green.shade700 : Colors.red.shade700,
                  subtitle: cancelDetails.isNotEmpty ? cancelDetails : null,
                ),

              // Payment Methods
              if (paymentMethodsStr.isNotEmpty) _buildInfoRow(HugeIcons.strokeRoundedCreditCardPos, 'Payment Methods', paymentMethodsStr),

              // Meal Plan
              if (boardingStr.isNotEmpty) _buildInfoRow(HugeIcons.strokeRoundedRestaurant01, 'Meal Plan', boardingStr),

              // Inclusions
              if (inclusionsStr.isNotEmpty) _buildInfoRow(HugeIcons.strokeRoundedCheckmarkBadge01, 'Inclusions', inclusionsStr),

              // Contact Website (Visit Website Button)
              if (hasValidWebsite)
                _buildInfoRow(
                  HugeIcons.strokeRoundedGlobal,
                  'Website',
                  'Visit Website',
                  isLink: true,
                  onTap: () async {
                    String webUrl = contact.websiteUrl.toString().trim();
                    if (!webUrl.startsWith('http://') && !webUrl.startsWith('https://')) {
                      webUrl = 'https://$webUrl';
                    }
                    final uri = Uri.tryParse(webUrl);
                    if (uri != null && await canLaunchUrl(uri)) {
                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                    }
                  },
                ),

              // Phone
              if (hasValidPhone)
                _buildInfoRow(
                  HugeIcons.strokeRoundedCall02,
                  'Phone',
                  contact.phone.toString().trim(),
                  onTap: () async {
                    final uri = Uri.tryParse('tel:${contact.phone.toString().trim()}');
                    if (uri != null && await canLaunchUrl(uri)) {
                      await launchUrl(uri);
                    }
                  },
                ),

              // Email
              if (hasValidEmail)
                _buildInfoRow(
                  HugeIcons.strokeRoundedMail01,
                  'Email',
                  contact.email.toString().trim(),
                  onTap: () async {
                    final uri = Uri.tryParse('mailto:${contact.email.toString().trim()}');
                    if (uri != null && await canLaunchUrl(uri)) {
                      await launchUrl(uri);
                    }
                  },
                ),

              // Address
              if (contact != null && contact.address != null && contact.address.toString().trim().isNotEmpty)
                _buildInfoRow(HugeIcons.strokeRoundedLocation01, 'Address', contact.address.toString().trim(), isLast: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(
    dynamic icon,
    String title,
    String value, {
    bool isLast = false,
    bool isLink = false,
    VoidCallback? onTap,
    Color? valueColor,
    String? subtitle,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 14.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(9.w),
            decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.08), shape: BoxShape.circle),
            child: HugeIcon(icon: icon, color: AppColors.seed, size: 18.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 11.5.sp, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 3.h),
                if (isLink)
                  GestureDetector(
                    onTap: onTap,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6.r)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            value,
                            style: TextStyle(fontSize: 12.sp, color: AppColors.seed, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(width: 4.w),
                          Icon(Icons.open_in_new_rounded, size: 14.sp, color: AppColors.seed),
                        ],
                      ),
                    ),
                  )
                else
                  GestureDetector(
                    onTap: onTap,
                    child: Text(
                      value,
                      style: TextStyle(fontSize: 13.sp, color: valueColor ?? Colors.black87, fontWeight: FontWeight.w600),
                    ),
                  ),
                if (subtitle != null && subtitle.isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFacilitiesSection() {
    final facStr = widget.hotel.facilities?.toString() ?? '';
    if (facStr.isEmpty) return const SizedBox();

    List<String> list = [];
    if (facStr.contains(';')) {
      list = facStr.split(';').map((e) => e.trim()).toList();
    } else if (facStr.contains(',')) {
      list = facStr.split(',').map((e) => e.trim()).toList();
    } else {
      list = [facStr.trim()];
    }

    list.removeWhere((e) => e.isEmpty || e.toLowerCase() == 'null' || e.toLowerCase() == 'undefined');
    if (list.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Facilities & Amenities', HugeIcons.strokeRoundedWifi01),
        SizedBox(height: 16.h),
        Wrap(
          spacing: 10.w,
          runSpacing: 10.h,
          children: list.map((fac) {
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: AppColors.seed.withValues(alpha: 0.15)),
                boxShadow: [BoxShadow(color: AppColors.seed.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 2))],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle_rounded, color: AppColors.seed, size: 18.sp),
                  SizedBox(width: 8.w),
                  Text(
                    fac,
                    style: TextStyle(fontSize: 13.sp, color: Colors.black87, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPoliciesSection() {
    final details = widget.hotel.details;
    final remarks = details?.rateComments?.remarks?.toString().trim() ?? '';
    final paxComments = details?.rateComments?.paxComments?.toString().trim() ?? '';

    String fullPolicy = '';
    if (paxComments.isNotEmpty && paxComments.toLowerCase() != 'null' && paxComments.toLowerCase() != 'undefined') {
      fullPolicy += '<p><strong>Guest Informations:</strong><br/>$paxComments</p>';
    }
    if (remarks.isNotEmpty && remarks.toLowerCase() != 'null' && remarks.toLowerCase() != 'undefined') {
      fullPolicy += '<p><strong>Additional Notes:</strong><br/>$remarks</p>';
    }

    final roomDetail = (widget.hotel.roomDetails != null && widget.hotel.roomDetails!.isNotEmpty) ? widget.hotel.roomDetails!.first : null;
    final cancel = roomDetail?.cancellationPolicy?.toString().trim() ?? '';
    if (cancel.isNotEmpty && cancel.toLowerCase() != 'null' && cancel.toLowerCase() != 'undefined') {
      fullPolicy += '<p><strong>Cancellation Policy:</strong><br/>$cancel</p>';
    }

    if (fullPolicy.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Policies & Information', HugeIcons.strokeRoundedAlert02),
        SizedBox(height: 16.h),
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.red.shade50.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: Colors.red.shade100),
          ),
          child: ValueListenableBuilder<bool>(
            valueListenable: _isPoliciesExpandedNotifier,
            builder: (context, isPoliciesExpanded, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: isPoliciesExpanded ? const BoxConstraints() : BoxConstraints(maxHeight: 120.h),
                      child: ClipRect(
                        child: Html(
                          data: fullPolicy,
                          style: {
                            "body": Style(
                              margin: Margins.zero,
                              padding: HtmlPaddings.zero,
                              fontSize: FontSize(12.sp),
                              color: Colors.red.shade900,
                              lineHeight: LineHeight.em(1.5),
                            ),
                            "p": Style(margin: Margins.only(bottom: 8.h)),
                          },
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _isPoliciesExpandedNotifier.value = !_isPoliciesExpandedNotifier.value,
                    child: Padding(
                      padding: EdgeInsets.only(top: 8.h),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isPoliciesExpanded ? 'View Less' : 'View All Policies',
                            style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.bold, fontSize: 13.sp),
                          ),
                          Icon(isPoliciesExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: Colors.red.shade700, size: 18.sp),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, dynamic icon) {
    return Row(
      children: [
        HugeIcon(icon: icon, color: AppColors.seed, size: 22.sp),
        SizedBox(width: 8.w),
        Text(
          title,
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
      ],
    );
  }

  Widget _buildBottomButton() {
    final double price =
        double.tryParse(widget.hotel.priceDetails?.totalPrice?.toString() ?? widget.hotel.priceDetails?.price?.toString() ?? '0') ?? 0.0;
    final String currency = widget.hotel.currency?.toString() ?? 'BDT';

    return CustomBottomBookingBar(
      title: "Total Price",
      price: "$currency ${amountFormatter(price.toStringAsFixed(0))}",
      buttonText: "Select Room",
      onButtonPressed: () {
        Navigator.pushNamed(
          context,
          AppRoutes.hotelAvailableRoomPage,
          arguments: HotelAvailableRoomPageArgs(hotel: widget.hotel, noOfNights: widget.noOfNights),
        );
      },
    );
  }
}
