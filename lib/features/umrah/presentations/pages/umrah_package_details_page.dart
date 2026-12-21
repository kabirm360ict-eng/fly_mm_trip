import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:fly_mm_trip/core/constant/app_urls.dart';
import 'package:fly_mm_trip/core/utilities/amount_formatter.dart';
import 'package:fly_mm_trip/core/widgets/app_html_view.dart';
import 'package:fly_mm_trip/core/widgets/custom_app_bar.dart';
import 'package:fly_mm_trip/core/widgets/custom_bottom_booking_bar.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/navigation_service.dart';
import '../../../auth/presentation/pages/sign_in_page.dart';
import '../../domain/entities/umrah_package_details_response_entities.dart';
import '../bloc/umrah_bloc.dart';

class UmrahPackageDetailsPage extends StatefulWidget {
  final String? slug;
  final dynamic id;
  final UmrahPackageDetailsResponseDataEntities? initialData;

  const UmrahPackageDetailsPage({super.key, this.slug, this.id, this.initialData});

  @override
  State<UmrahPackageDetailsPage> createState() => _UmrahPackageDetailsPageState();
}

class _UmrahPackageDetailsPageState extends State<UmrahPackageDetailsPage> {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<int> _currentPageNotifier = ValueNotifier<int>(0);
  final ValueNotifier<bool> _isOverviewExpandedNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _isItineraryExpandedNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _isPoliciesExpandedNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _isAccommodationExpandedNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _isInclusionExpandedNotifier = ValueNotifier<bool>(false);

  String? _packageSlug;
  bool _hasFetched = false;

  @override
  void initState() {
    super.initState();
    _packageSlug = widget.slug ?? widget.id?.toString();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasFetched) {
      if (_packageSlug == null || _packageSlug!.isEmpty) {
        final args = ModalRoute.of(context)?.settings.arguments;
        if (args is Map && args.containsKey('slug')) {
          _packageSlug = args['slug']?.toString();
        } else if (args is Map && args.containsKey('id')) {
          _packageSlug = args['id']?.toString();
        } else if (args != null) {
          _packageSlug = args.toString();
        }
      }

      if (_packageSlug != null && _packageSlug!.isNotEmpty) {
        _hasFetched = true;
        context.read<UmrahBloc>().add(GetUmrahPackageDetailsEvent(slug: _packageSlug));
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _currentPageNotifier.dispose();
    _isOverviewExpandedNotifier.dispose();
    _isItineraryExpandedNotifier.dispose();
    _isPoliciesExpandedNotifier.dispose();
    _isAccommodationExpandedNotifier.dispose();
    _isInclusionExpandedNotifier.dispose();
    super.dispose();
  }

  bool _isValid(dynamic val) {
    if (val == null) return false;
    final str = val.toString().trim();
    if (str.isEmpty) return false;
    final lower = str.toLowerCase();
    return lower != 'null' && lower != 'undefined' && lower != 'n/a' && lower != '--' && lower != '-';
  }

  List<String> _extractImages(UmrahPackageDetailsResponseDataEntities data) {
    final List<String> images = [];

    if (data.images != null && data.images!.isNotEmpty) {
      for (var p in data.images!) {
        final photoStr = p.photo?.toString().trim() ?? '';
        if (photoStr.isNotEmpty) {
          final String fullUrl;
          if (photoStr.startsWith('http://') || photoStr.startsWith('https://')) {
            fullUrl = photoStr;
          } else {
            final base = AppUrls.imageBaseUrl.endsWith('/')
                ? AppUrls.imageBaseUrl.substring(0, AppUrls.imageBaseUrl.length - 1)
                : AppUrls.imageBaseUrl;
            final path = photoStr.startsWith('/') ? photoStr.substring(1) : photoStr;
            fullUrl = '$base/$path';
          }
          if (!images.contains(fullUrl)) {
            images.add(fullUrl);
          }
        }
      }
    }

    return images;
  }

  void _showFullScreenImage(List<String> images, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          final PageController pageController = PageController(initialPage: initialIndex);
          final ValueNotifier<int> activeIndex = ValueNotifier(initialIndex);

          return Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(
              backgroundColor: Colors.black,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              title: ValueListenableBuilder<int>(
                valueListenable: activeIndex,
                builder: (context, idx, _) {
                  return Text(
                    '${idx + 1} / ${images.length}',
                    style: TextStyle(color: Colors.white, fontSize: 15.sp),
                  );
                },
              ),
              centerTitle: true,
            ),
            body: PageView.builder(
              controller: pageController,
              itemCount: images.length,
              onPageChanged: (index) => activeIndex.value = index,
              itemBuilder: (context, index) {
                return Center(
                  child: InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 3.5,
                    child: CachedNetworkImage(
                      imageUrl: images[index],
                      fit: BoxFit.contain,
                      placeholder: (context, url) => const Center(child: CircularProgressIndicator(color: Colors.white)),
                      errorWidget: (context, url, error) => const Icon(Icons.broken_image_rounded, color: Colors.white54, size: 48),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: const CustomAppBar(title: "Umrah Package Details"),
      body: BlocBuilder<UmrahBloc, UmrahState>(
        buildWhen: (previous, current) =>
            current is UmrahPackageDetailsLoadingState || current is UmrahPackageDetailsSuccessState || current is UmrahPackageDetailsFailureState,
        builder: (context, state) {
          if (state is UmrahPackageDetailsLoadingState && widget.initialData == null) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is UmrahPackageDetailsFailureState && widget.initialData == null) {
            return _buildErrorState(state.message);
          } else if (state is UmrahPackageDetailsSuccessState) {
            final data = state.umrahPackageDetailsEntities.data;
            if (data == null) {
              return _buildErrorState("Umrah package details not found");
            }
            return _buildPackageDetailsView(data);
          } else if (widget.initialData != null) {
            return _buildPackageDetailsView(widget.initialData!);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, color: Colors.red.shade400, size: 48.sp),
            SizedBox(height: 12.h),
            Text(
              message,
              style: TextStyle(color: Colors.black87, fontSize: 14.sp),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: () {
                if (_packageSlug != null) {
                  context.read<UmrahBloc>().add(GetUmrahPackageDetailsEvent(slug: _packageSlug));
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
              ),
              child: const Text("Retry"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPackageDetailsView(UmrahPackageDetailsResponseDataEntities data) {
    final images = _extractImages(data);
    final hasDescription = AppHtmlHelper.hasContent(data.description);
    final hasItinerary = AppHtmlHelper.hasContent(data.itinerary);
    final hasAccommodation = AppHtmlHelper.hasContent(data.accommodationDetails);
    final hasInclude = AppHtmlHelper.hasContent(data.include);
    final hasPolicies = AppHtmlHelper.hasContent(data.paymentPolicy);
    final hasPriceDetails = (data.priceDetails ?? []).any((item) {
      final t = item.title?.toString().trim() ?? '';
      final d = item.description?.toString().trim() ?? '';
      return _isValid(t) || _isValid(d);
    });

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Framed Hero Image Gallery Card
            if (images.isNotEmpty) ...[_buildHeroImageCard(images), SizedBox(height: 14.h)],

            // Main Details & Highlights Header Card
            _buildHeaderInfo(data),

            // Package Overview / Description Section
            if (hasDescription) ...[SizedBox(height: 14.h), _buildOverviewSection(data)],

            // Accommodation / Hotel Details Section
            if (hasAccommodation) ...[SizedBox(height: 14.h), _buildAccommodationSection(data)],

            // Umrah Ritual & Itinerary Section
            if (hasItinerary) ...[SizedBox(height: 14.h), _buildItinerarySection(data)],

            // Inclusions Section
            if (hasInclude) ...[SizedBox(height: 14.h), _buildInclusionsSection(data)],

            // Price Details Breakdown Section
            if (hasPriceDetails) ...[SizedBox(height: 14.h), _buildPriceDetailsSection(data)],

            // Payment Policy Section
            if (hasPolicies) ...[SizedBox(height: 14.h), _buildPoliciesSection(data)],

            // Final Pricing Summary Card
            SizedBox(height: 14.h),
            _buildPricingCard(data),

            SizedBox(height: 30.h),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBookingBar(data),
    );
  }

  Widget _buildHeroImageCard(List<String> images) {
    if (images.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 215.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CarouselSlider.builder(
              itemCount: images.length,
              options: CarouselOptions(
                height: 215.h,
                viewportFraction: 1.0,
                autoPlay: images.length > 1,
                autoPlayInterval: const Duration(seconds: 4),
                onPageChanged: (index, reason) {
                  _currentPageNotifier.value = index;
                },
              ),
              itemBuilder: (context, index, realIndex) {
                return GestureDetector(
                  onTap: () => _showFullScreenImage(images, index),
                  child: CachedNetworkImage(
                    imageUrl: images[index],
                    fit: BoxFit.cover,
                    width: double.infinity,
                    placeholder: (context, url) => Container(
                      color: Colors.grey.shade100,
                      child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: AppColors.seed.withValues(alpha: 0.08),
                      child: Center(
                        child: Icon(Icons.broken_image_rounded, color: Colors.grey.shade400, size: 40.sp),
                      ),
                    ),
                  ),
                );
              },
            ),

            // Light bottom gradient for counter pill contrast
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 48.h,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black.withValues(alpha: 0.35), Colors.transparent],
                  ),
                ),
              ),
            ),

            // Photo Count Pill Badge (Bottom-Right)
            Positioned(
              bottom: 12.h,
              right: 12.w,
              child: ValueListenableBuilder<int>(
                valueListenable: _currentPageNotifier,
                builder: (context, currentPage, _) {
                  return Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(20.r)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.photo_library_outlined, color: Colors.white, size: 12.sp),
                        SizedBox(width: 4.w),
                        Text(
                          '${currentPage + 1}/${images.length}',
                          style: TextStyle(color: Colors.white, fontSize: 11.sp, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Animated dot indicator (Bottom-Left)
            if (images.length > 1)
              Positioned(
                bottom: 14.h,
                left: 14.w,
                child: ValueListenableBuilder<int>(
                  valueListenable: _currentPageNotifier,
                  builder: (context, currentPage, _) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        images.length > 6 ? 6 : images.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: EdgeInsets.symmetric(horizontal: 2.5.w),
                          height: 5.h,
                          width: currentPage == index ? 16.w : 5.w,
                          decoration: BoxDecoration(
                            color: currentPage == index ? AppColors.seed : Colors.white.withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

            // Tap to view full screen hint (Top-Right)
            Positioned(
              top: 10.h,
              right: 10.w,
              child: Container(
                padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.45), shape: BoxShape.circle),
                child: Icon(Icons.fullscreen_rounded, color: Colors.white, size: 16.sp),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderInfo(UmrahPackageDetailsResponseDataEntities data) {
    final title = _isValid(data.packageName) ? data.packageName.toString().trim() : 'Umrah Package';
    final duration = _isValid(data.duration) ? data.duration.toString().trim() : '';
    final groupSize = _isValid(data.groupSize) ? data.groupSize.toString().trim() : '';
    final validTill = data.validTillDate;
    final totalAccom = _isValid(data.totalAccommodation) ? data.totalAccommodation.toString().trim() : '';
    final totalDest = _isValid(data.totalDestination) ? data.totalDestination.toString().trim() : '';
    final meetingPoint = _isValid(data.meetingPoint) ? data.meetingPoint.toString().trim() : '';

    final double discount = double.tryParse(data.b2CDiscount?.toString() ?? '0') ?? 0.0;
    final String discountType = data.b2CDiscountType?.toString().toUpperCase() ?? '';

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Badges Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.seed.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: AppColors.seed.withValues(alpha: 0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    HugeIcon(icon: HugeIcons.strokeRoundedAlAqsaMosque, color: AppColors.seed, size: 12.sp),
                    SizedBox(width: 4.w),
                    Text(
                      "HOLY UMRAH",
                      style: TextStyle(color: AppColors.seed, fontWeight: FontWeight.bold, fontSize: 10.5.sp, letterSpacing: 0.5),
                    ),
                  ],
                ),
              ),
              if (discount > 0)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(color: Colors.red.shade600, borderRadius: BorderRadius.circular(12.r)),
                  child: Text(
                    discountType == 'PERCENTAGE' ? '${discount.toInt()}% DISCOUNT' : 'BDT ${amountFormatter(discount)} OFF',
                    style: TextStyle(color: Colors.white, fontSize: 10.sp, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          SizedBox(height: 10.h),

          // Title
          Text(
            title,
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black87, height: 1.3),
          ),
          SizedBox(height: 14.h),
          Divider(color: Colors.grey.shade100, height: 1),
          SizedBox(height: 14.h),

          // Highlights Grid (Compact & Aligned)
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              if (duration.isNotEmpty) _buildHighlightChip(icon: HugeIcons.strokeRoundedClock01, label: "Duration", value: "$duration Days"),
              if (groupSize.isNotEmpty) _buildHighlightChip(icon: HugeIcons.strokeRoundedUserGroup, label: "Group Size", value: "$groupSize Persons"),
              if (validTill != null)
                _buildHighlightChip(
                  icon: HugeIcons.strokeRoundedCalendar01,
                  label: "Valid Till",
                  value: DateFormat('dd MMM yyyy').format(validTill.toLocal()),
                ),
              if (totalAccom.isNotEmpty)
                _buildHighlightChip(icon: HugeIcons.strokeRoundedBuilding03, label: "Hotels", value: "$totalAccom Accommodations"),
              if (totalDest.isNotEmpty)
                _buildHighlightChip(icon: HugeIcons.strokeRoundedLocation01, label: "Destinations", value: "$totalDest Cities"),
              if (meetingPoint.isNotEmpty)
                _buildHighlightChip(icon: HugeIcons.strokeRoundedPinLocation01, label: "Meeting Point", value: meetingPoint),
              if (data.journeyStartDate != null && data.journeyEndDate != null)
                _buildHighlightChip(
                  icon: HugeIcons.strokeRoundedAirplaneTakeOff01,
                  label: "Journey Dates",
                  value:
                      "${DateFormat('dd MMM').format(data.journeyStartDate!.toLocal())} – ${DateFormat('dd MMM yyyy').format(data.journeyEndDate!.toLocal())}",
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHighlightChip({required dynamic icon, required String label, required String value}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(5.w),
            decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.08), shape: BoxShape.circle),
            child: HugeIcon(icon: icon, color: AppColors.seed, size: 13.sp),
          ),
          SizedBox(width: 8.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(color: Colors.grey.shade500, fontSize: 9.5.sp),
              ),
              Text(
                value,
                style: TextStyle(color: Colors.black87, fontSize: 11.5.sp, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewSection(UmrahPackageDetailsResponseDataEntities data) {
    return _buildExpandableCard(
      title: "Package Overview",
      icon: HugeIcons.strokeRoundedInformationCircle,
      subtitle: "Detailed description of the holy pilgrimage package",
      isExpandedNotifier: _isOverviewExpandedNotifier,
      contentWidget: AppHtmlView(data: data.description?.toString() ?? ''),
    );
  }

  Widget _buildAccommodationSection(UmrahPackageDetailsResponseDataEntities data) {
    return _buildExpandableCard(
      title: "Hotels & Accommodation",
      icon: HugeIcons.strokeRoundedBuilding03,
      subtitle: "Makkah & Madinah hotel arrangements",
      isExpandedNotifier: _isAccommodationExpandedNotifier,
      contentWidget: AppHtmlView(data: data.accommodationDetails?.toString() ?? ''),
    );
  }

  Widget _buildItinerarySection(UmrahPackageDetailsResponseDataEntities data) {
    return _buildExpandableCard(
      title: "Umrah Itinerary & Schedule",
      icon: HugeIcons.strokeRoundedRoute01,
      subtitle: "Day by day spiritual ritual and tour schedule",
      isExpandedNotifier: _isItineraryExpandedNotifier,
      contentWidget: AppHtmlView(data: data.itinerary?.toString() ?? ''),
    );
  }

  Widget _buildInclusionsSection(UmrahPackageDetailsResponseDataEntities data) {
    return _buildExpandableCard(
      title: "What's Included",
      icon: HugeIcons.strokeRoundedCheckList,
      subtitle: "Included services, transfers, and facilities",
      isExpandedNotifier: _isInclusionExpandedNotifier,
      contentWidget: AppHtmlView(data: data.include?.toString() ?? ''),
    );
  }

  Widget _buildPriceDetailsSection(UmrahPackageDetailsResponseDataEntities data) {
    final list = (data.priceDetails ?? []).where((item) {
      final t = item.title?.toString().trim() ?? '';
      final d = item.description?.toString().trim() ?? '';
      return _isValid(t) || _isValid(d);
    }).toList();
    if (list.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            "Price Details & Inclusions",
            HugeIcons.strokeRoundedInvoice01,
            subtitle: "Transparent pricing breakdown & included perks",
          ),
          SizedBox(height: 14.h),
          ...list.map((item) {
            final titleStr = _isValid(item.title) ? item.title.toString().trim() : '';
            final descStr = _isValid(item.description) ? item.description.toString().trim() : '';
            return Container(
              margin: EdgeInsets.only(bottom: 8.h),
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.1), shape: BoxShape.circle),
                    child: Icon(Icons.check_rounded, color: AppColors.seed, size: 14.sp),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (titleStr.isNotEmpty)
                          Text(
                            titleStr,
                            style: TextStyle(color: Colors.black87, fontSize: 12.5.sp, fontWeight: FontWeight.bold),
                          ),
                        if (descStr.isNotEmpty) ...[
                          if (titleStr.isNotEmpty) SizedBox(height: 3.h),
                          Text(
                            descStr,
                            style: TextStyle(color: Colors.grey.shade700, fontSize: 11.5.sp, height: 1.35),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPoliciesSection(UmrahPackageDetailsResponseDataEntities data) {
    return _buildExpandableCard(
      title: "Payment & Cancellation Policy",
      icon: HugeIcons.strokeRoundedShield01,
      subtitle: "Booking rules, payment milestones & cancellation guidelines",
      isExpandedNotifier: _isPoliciesExpandedNotifier,
      contentWidget: AppHtmlView(data: data.paymentPolicy?.toString() ?? ''),
    );
  }

  Widget _buildExpandableCard({
    required String title,
    required dynamic icon,
    String? subtitle,
    required ValueNotifier<bool> isExpandedNotifier,
    required Widget contentWidget,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(title, icon, subtitle: subtitle),
          SizedBox(height: 12.h),
          ValueListenableBuilder<bool>(
            valueListenable: isExpandedNotifier,
            builder: (context, isExpanded, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: isExpanded ? double.infinity : 175.h),
                        child: ClipRect(child: contentWidget),
                      ),
                      if (!isExpanded)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: 65.h,
                          child: IgnorePointer(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Colors.white.withValues(alpha: 0.0), Colors.white.withValues(alpha: 0.9), Colors.white],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  Center(
                    child: InkWell(
                      onTap: () => isExpandedNotifier.value = !isExpanded,
                      borderRadius: BorderRadius.circular(20.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: AppColors.seedLightest,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(color: AppColors.seed.withValues(alpha: 0.2)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isExpanded ? 'Show Less' : 'Read Full Details',
                              style: TextStyle(color: AppColors.seed, fontWeight: FontWeight.bold, fontSize: 12.sp),
                            ),
                            SizedBox(width: 4.w),
                            Icon(
                              isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                              color: AppColors.seed,
                              size: 18.sp,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, dynamic icon, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(7.w),
              decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(10.r)),
              child: HugeIcon(icon: icon, color: AppColors.seed, size: 18.sp),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
            ),
          ],
        ),
        if (subtitle != null) ...[
          SizedBox(height: 3.h),
          Padding(
            padding: EdgeInsets.only(left: 41.w),
            child: Text(
              subtitle,
              style: TextStyle(fontSize: 11.5.sp, color: Colors.grey.shade500),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPricingCard(UmrahPackageDetailsResponseDataEntities data) {
    final duration = data.duration?.toString() ?? '';
    final groupSize = data.groupSize?.toString() ?? '';
    final double adultPrice = double.tryParse(data.b2CPricePerPerson?.toString() ?? '0') ?? 0.0;
    final double discount = double.tryParse(data.b2CDiscount?.toString() ?? '0') ?? 0.0;
    final String discountType = data.b2CDiscountType?.toString().toUpperCase() ?? '';

    double finalPrice = adultPrice;
    if (discount > 0) {
      if (discountType == 'PERCENTAGE') {
        finalPrice = adultPrice - (adultPrice * discount / 100);
      } else {
        finalPrice = adultPrice - discount;
      }
      if (finalPrice < 0) finalPrice = 0;
    }

    String validityText = '';
    if (data.validTillDate != null) {
      validityText = 'Valid Till: ${DateFormat('dd MMM yyyy').format(data.validTillDate!.toLocal())}';
    }

    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(6.w),
                    decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8.r)),
                    child: HugeIcon(icon: HugeIcons.strokeRoundedInvoice02, color: AppColors.seed, size: 16.sp),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'Pricing Summary',
                    style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                ],
              ),
              if (discount > 0)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Text(
                    discountType == 'PERCENTAGE' ? '${discount.toInt()}% OFF' : 'DISCOUNT APPLIED',
                    style: TextStyle(color: Colors.red.shade700, fontSize: 10.sp, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          if (validityText.isNotEmpty) ...[
            SizedBox(height: 4.h),
            Text(
              validityText,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 11.5.sp),
            ),
          ],
          SizedBox(height: 14.h),

          // Duration Row
          if (duration.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    HugeIcon(icon: HugeIcons.strokeRoundedClock01, color: Colors.grey.shade500, size: 14.sp),
                    SizedBox(width: 6.w),
                    Text(
                      'Duration',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13.sp),
                    ),
                  ],
                ),
                Text(
                  '$duration Days',
                  style: TextStyle(color: Colors.black87, fontSize: 13.sp, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Divider(color: Colors.grey.shade100, height: 1),
            SizedBox(height: 10.h),
          ],

          // Group Size Row
          if (groupSize.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    HugeIcon(icon: HugeIcons.strokeRoundedUserGroup, color: Colors.grey.shade500, size: 14.sp),
                    SizedBox(width: 6.w),
                    Text(
                      'Group Size',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13.sp),
                    ),
                  ],
                ),
                Text(
                  '$groupSize Persons',
                  style: TextStyle(color: Colors.black87, fontSize: 13.sp, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Divider(color: Colors.grey.shade100, height: 1),
            SizedBox(height: 10.h),
          ],

          // Price Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  HugeIcon(icon: HugeIcons.strokeRoundedUser, color: Colors.grey.shade500, size: 14.sp),
                  SizedBox(width: 6.w),
                  Text(
                    'Price per Person',
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 13.5.sp),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'BDT ${amountFormatter(finalPrice)}',
                    style: TextStyle(color: AppColors.seed, fontSize: 16.5.sp, fontWeight: FontWeight.bold),
                  ),
                  if (discount > 0 && adultPrice > finalPrice)
                    Text(
                      'BDT ${amountFormatter(adultPrice)}',
                      style: TextStyle(color: Colors.grey.shade400, fontSize: 11.5.sp, decoration: TextDecoration.lineThrough),
                    ),
                ],
              ),
            ],
          ),

          // Promo banner
          if (discount > 0) ...[
            SizedBox(height: 14.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.discount_outlined, color: Colors.green.shade700, size: 16.sp),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      'Special spiritual package offer! You save ${discountType == 'PERCENTAGE' ? '${discount.toInt()}%' : 'BDT ${amountFormatter(discount)}'} on this package.',
                      style: TextStyle(color: Colors.green.shade900, fontSize: 11.5.sp, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomBookingBar(UmrahPackageDetailsResponseDataEntities data) {
    final double adultPrice = double.tryParse(data.b2CPricePerPerson?.toString() ?? '0') ?? 0.0;
    final double discount = double.tryParse(data.b2CDiscount?.toString() ?? '0') ?? 0.0;
    final String discountType = data.b2CDiscountType?.toString().toUpperCase() ?? '';

    double finalPrice = adultPrice;
    if (discount > 0) {
      if (discountType == 'PERCENTAGE') {
        finalPrice = adultPrice - (adultPrice * discount / 100);
      } else {
        finalPrice = adultPrice - discount;
      }
      if (finalPrice < 0) finalPrice = 0;
    }

    return CustomBottomBookingBar(
      title: "Price per person",
      price: "BDT ${amountFormatter(finalPrice)}",
      buttonText: "Book Now",
      onButtonPressed: () {
        if (!AuthService.isLoggedIn) {
          Navigator.pushNamed(
            context,
            AppRoutes.signIn,
            arguments: SignInPageArgs(targetRoute: AppRoutes.confirmUmrahBookingPage, targetArguments: data),
          );
          return;
        }
        Navigator.pushNamed(context, AppRoutes.confirmUmrahBookingPage, arguments: data);
      },
    );
  }
}
