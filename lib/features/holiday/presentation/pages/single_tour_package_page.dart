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
import 'package:fly_mm_trip/core/widgets/custom_app_bar.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/app_html_view.dart';
import '../../../../core/widgets/custom_bottom_booking_bar.dart';
import '../../../../core/widgets/navigation_service.dart';
import '../../../auth/presentation/pages/sign_in_page.dart';
import '../../domain/entities/single_tour_package_entities.dart';
import '../bloc/holiday_bloc.dart';

class SingleTourPackagePage extends StatefulWidget {
  final dynamic id;
  final SingleTourPackageDataEntities? initialData;

  const SingleTourPackagePage({super.key, this.id, this.initialData});

  @override
  State<SingleTourPackagePage> createState() => _SingleTourPackagePageState();
}

class _SingleTourPackagePageState extends State<SingleTourPackagePage> {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<int> _currentPageNotifier = ValueNotifier<int>(0);
  final ValueNotifier<bool> _isAboutExpandedNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _isItineraryExpandedNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _isPoliciesExpandedNotifier = ValueNotifier<bool>(false);

  dynamic _packageId;
  bool _hasFetched = false;

  @override
  void initState() {
    super.initState();
    _packageId = widget.id;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasFetched) {
      if (_packageId == null) {
        final args = ModalRoute.of(context)?.settings.arguments;
        if (args is Map && args.containsKey('id')) {
          _packageId = args['id'];
        } else if (args != null) {
          _packageId = args;
        }
      }

      if (_packageId != null) {
        _hasFetched = true;
        context.read<HolidayBloc>().add(GetSingleTourPackageEvent(id: _packageId));
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _currentPageNotifier.dispose();
    _isAboutExpandedNotifier.dispose();
    _isItineraryExpandedNotifier.dispose();
    _isPoliciesExpandedNotifier.dispose();
    super.dispose();
  }

  bool _isValid(dynamic val) {
    if (val == null) return false;
    final str = val.toString().trim();
    if (str.isEmpty) return false;
    final lower = str.toLowerCase();
    return lower != 'null' && lower != 'undefined' && lower != 'n/a' && lower != '--' && lower != '-';
  }

  List<String> _extractImages(SingleTourPackageDataEntities data) {
    final List<String> images = [];

    if (data.photos != null && data.photos!.isNotEmpty) {
      for (var p in data.photos!) {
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
      appBar: const CustomAppBar(title: "Tour Details"),
      body: BlocBuilder<HolidayBloc, HolidayState>(
        buildWhen: (previous, current) =>
            current is SingleTourPackageLoadingState || current is SingleTourPackageSuccessState || current is SingleTourPackageFailureState,
        builder: (context, state) {
          if (state is SingleTourPackageLoadingState && widget.initialData == null) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is SingleTourPackageFailureState && widget.initialData == null) {
            return _buildErrorState(state.message);
          } else if (state is SingleTourPackageSuccessState) {
            final data = state.singleTourPackageEntities.data;
            if (data == null) {
              return _buildErrorState("Tour package details not found");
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
                if (_packageId != null) {
                  context.read<HolidayBloc>().add(GetSingleTourPackageEvent(id: _packageId));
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

  Widget _buildPackageDetailsView(SingleTourPackageDataEntities data) {
    final images = _extractImages(data);
    final hasDetails = AppHtmlHelper.hasContent(data.details);
    final hasItinerary = AppHtmlHelper.hasContent(data.itinerary);
    final hasInclusions = data.includeServices != null && data.includeServices!.any((s) => _isValid(s.title));
    final hasExclusions = data.excludeServices != null && data.excludeServices!.any((s) => _isValid(s.title));
    final hasPolicies = AppHtmlHelper.hasContent(data.cancellationPolicy) || AppHtmlHelper.hasContent(data.generalCondition);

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

            // Pricing Breakdown Card (shown right after header for instant visibility)
            SizedBox(height: 14.h),
            _buildPricingCard(data),

            // Package Overview Section
            if (hasDetails) ...[SizedBox(height: 14.h), _buildAboutSection(data)],

            // Tour Itinerary Section
            if (hasItinerary) ...[SizedBox(height: 14.h), _buildItinerarySection(data)],

            // Services Included & Excluded Section
            if (hasInclusions || hasExclusions) ...[SizedBox(height: 14.h), _buildServicesSection(data)],

            // Policies & Terms Section
            if (hasPolicies) ...[SizedBox(height: 14.h), _buildPoliciesSection(data)],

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

            // Light bottom gradient ONLY for counter pill and dots contrast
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

            // Photo counter badge (Bottom-Right)
            Positioned(
              bottom: 10.h,
              right: 12.w,
              child: ValueListenableBuilder<int>(
                valueListenable: _currentPageNotifier,
                builder: (context, currentPage, _) {
                  return Container(
                    padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.65), borderRadius: BorderRadius.circular(14.r)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.photo_library_outlined, color: Colors.white, size: 12.sp),
                        SizedBox(width: 4.w),
                        Text(
                          '${currentPage + 1} / ${images.length}',
                          style: TextStyle(color: Colors.white, fontSize: 10.5.sp, fontWeight: FontWeight.bold),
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

  Widget _buildHeaderInfo(SingleTourPackageDataEntities data) {
    final title = _isValid(data.title) ? data.title.toString().trim() : 'Tour Package';
    final cityName = _isValid(data.cityName) ? data.cityName.toString().trim() : '';
    final countryName = _isValid(data.countryName) ? data.countryName.toString().trim() : '';
    final location = [if (cityName.isNotEmpty) cityName, if (countryName.isNotEmpty) countryName].join(', ');

    final durationDays = _isValid(data.duration) ? data.duration.toString().trim() : '';
    final durationNights = _isValid(data.durationNight) ? data.durationNight.toString().trim() : '';
    final String durationLabel;
    if (durationDays.isNotEmpty && durationNights.isNotEmpty) {
      final dUnit = durationDays == '1' ? 'Day' : 'Days';
      final nUnit = durationNights == '1' ? 'Night' : 'Nights';
      durationLabel = '$durationDays $dUnit / $durationNights $nUnit';
    } else if (durationDays.isNotEmpty) {
      durationLabel = '$durationDays ${durationDays == '1' ? 'Day' : 'Days'}';
    } else if (durationNights.isNotEmpty) {
      durationLabel = '$durationNights ${durationNights == '1' ? 'Night' : 'Nights'}';
    } else {
      durationLabel = 'Flexible';
    }
    final tourType = _isValid(data.tourType)
        ? data.tourType.toString().trim()
        : (_isValid(data.type) ? data.type.toString().trim() : '');
    final groupSize = _isValid(data.groupSize) ? data.groupSize.toString().trim() : '';
    final validTill = data.validTillDate;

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
          // Top Badges Row (Tour Type & Discount/Featured)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (tourType.isNotEmpty)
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
                      HugeIcon(icon: HugeIcons.strokeRoundedTicket01, color: AppColors.seed, size: 12.sp),
                      SizedBox(width: 4.w),
                      Text(
                        tourType.toUpperCase(),
                        style: TextStyle(color: AppColors.seed, fontWeight: FontWeight.bold, fontSize: 10.5.sp, letterSpacing: 0.5),
                      ),
                    ],
                  ),
                )
              else
                const SizedBox.shrink(),

              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (discount > 0)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(color: Colors.red.shade600, borderRadius: BorderRadius.circular(12.r)),
                      child: Text(
                        discountType == 'PERCENTAGE' ? '${discount.toInt()}% DISCOUNT' : 'BDT ${amountFormatter(discount)} OFF',
                        style: TextStyle(color: Colors.white, fontSize: 10.sp, fontWeight: FontWeight.bold),
                      ),
                    ),
                  if (data.isFeatured == true) ...[
                    SizedBox(width: 6.w),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(color: Colors.amber.shade700, borderRadius: BorderRadius.circular(12.r)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star_rounded, color: Colors.white, size: 12.sp),
                          SizedBox(width: 2.w),
                          Text(
                            'Featured',
                            style: TextStyle(color: Colors.white, fontSize: 10.sp, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),

          SizedBox(height: 10.h),

          // Main Package Title
          Text(
            title,
            style: TextStyle(fontSize: 19.sp, fontWeight: FontWeight.bold, color: Colors.black87, height: 1.3, letterSpacing: -0.3),
          ),

          // Location Row
          if (location.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Row(
              children: [
                HugeIcon(icon: HugeIcons.strokeRoundedLocation01, color: AppColors.seed, size: 15.sp),
                SizedBox(width: 5.w),
                Expanded(
                  child: Text(
                    location,
                    style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ],

          SizedBox(height: 16.h),
          Divider(color: Colors.grey.shade100, height: 1),
          SizedBox(height: 14.h),

          // 2x2 Highlights Grid (Properly sized with zero truncation)
          Row(
            children: [
              Expanded(
                child: _buildHighlightTile(
                  icon: HugeIcons.strokeRoundedClock01,
                  label: "Duration",
                  value: durationLabel,
                  iconColor: Colors.blue.shade700,
                  bgColor: Colors.blue.shade50.withValues(alpha: 0.6),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _buildHighlightTile(
                  icon: HugeIcons.strokeRoundedUserGroup,
                  label: "Group Size",
                  value: groupSize.isNotEmpty ? '$groupSize Persons' : 'Any Group',
                  iconColor: Colors.green.shade700,
                  bgColor: Colors.green.shade50.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: _buildHighlightTile(
                  icon: HugeIcons.strokeRoundedCalendar01,
                  label: "Valid Till",
                  value: validTill != null ? DateFormat('dd MMM yyyy').format(validTill.toLocal()) : 'Ongoing',
                  iconColor: Colors.amber.shade900,
                  bgColor: Colors.amber.shade50.withValues(alpha: 0.6),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _buildHighlightTile(
                  icon: HugeIcons.strokeRoundedCompass01,
                  label: "Category",
                  value: tourType.isNotEmpty ? tourType : 'Tour',
                  iconColor: AppColors.seed,
                  bgColor: AppColors.seed.withValues(alpha: 0.08),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHighlightTile({
    required dynamic icon,
    required String label,
    required String value,
    required Color iconColor,
    required Color bgColor,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: iconColor.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(7.w),
            decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8.r)),
            child: HugeIcon(icon: icon, color: iconColor, size: 16.sp),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label.toUpperCase(),
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 9.5.sp, fontWeight: FontWeight.w600, letterSpacing: 0.5),
                ),
                SizedBox(height: 2.h),
                Text(
                  value,
                  style: TextStyle(color: Colors.black87, fontSize: 12.sp, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutSection(SingleTourPackageDataEntities data) {
    if (!AppHtmlHelper.hasContent(data.details)) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Package Overview', HugeIcons.strokeRoundedInformationCircle),
        SizedBox(height: 10.h),
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 3))],
          ),
          child: ValueListenableBuilder<bool>(
            valueListenable: _isAboutExpandedNotifier,
            builder: (context, isExpanded, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: isExpanded ? const BoxConstraints() : BoxConstraints(maxHeight: 120.h),
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: AppHtmlView(data: data.details, fontSize: 13.sp, textColor: Colors.grey.shade800),
                      ),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  GestureDetector(
                    onTap: () => _isAboutExpandedNotifier.value = !_isAboutExpandedNotifier.value,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isExpanded ? 'Read Less' : 'Read Full Overview',
                          style: TextStyle(color: AppColors.seed, fontWeight: FontWeight.bold, fontSize: 12.5.sp),
                        ),
                        SizedBox(width: 4.w),
                        Icon(isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded, color: AppColors.seed, size: 18.sp),
                      ],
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

  Widget _buildItinerarySection(SingleTourPackageDataEntities data) {
    if (!AppHtmlHelper.hasContent(data.itinerary)) return const SizedBox.shrink();

    return ValueListenableBuilder<bool>(
      valueListenable: _isItineraryExpandedNotifier,
      builder: (context, isExpanded, _) {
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
              // Header + View Full / Show Less pill inside the card
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: _buildSectionHeader(
                      'Tour Itinerary',
                      HugeIcons.strokeRoundedRoute01,
                      subtitle: "Detailed schedule & travel guideline",
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Material(
                    color: AppColors.seedLightest,
                    borderRadius: BorderRadius.circular(20.r),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20.r),
                      onTap: () => _isItineraryExpandedNotifier.value = !isExpanded,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isExpanded ? 'Show Less' : 'View Full',
                              style: TextStyle(
                                color: AppColors.seed,
                                fontWeight: FontWeight.w700,
                                fontSize: 11.sp,
                              ),
                            ),
                            SizedBox(width: 2.w),
                            Icon(
                              isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                              color: AppColors.seed,
                              size: 16.sp,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: Divider(height: 1, color: AppColors.borderLight),
              ),
              // Itinerary HTML Content
              AnimatedSize(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: isExpanded ? const BoxConstraints() : BoxConstraints(maxHeight: 150.h),
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: AppHtmlView(data: data.itinerary, fontSize: 13.sp, textColor: Colors.grey.shade800),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildServicesSection(SingleTourPackageDataEntities data) {
    final inclusions = (data.includeServices ?? []).where((s) => _isValid(s.title)).toList();
    final exclusions = (data.excludeServices ?? []).where((s) => _isValid(s.title)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Services Included & Excluded', HugeIcons.strokeRoundedCheckmarkBadge01),
        SizedBox(height: 10.h),

        // What's Included Card
        if (inclusions.isNotEmpty)
          Container(
            margin: EdgeInsets.only(bottom: 12.h),
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: Colors.green.shade100),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2))],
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
                          padding: EdgeInsets.all(5.w),
                          decoration: BoxDecoration(color: Colors.green.shade50, shape: BoxShape.circle),
                          child: Icon(Icons.check_rounded, color: Colors.green.shade700, size: 14.sp),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'What is Included',
                          style: TextStyle(fontSize: 14.5.sp, fontWeight: FontWeight.bold, color: Colors.green.shade900),
                        ),
                      ],
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                      decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(12.r)),
                      child: Text(
                        '${inclusions.length} items',
                        style: TextStyle(color: Colors.green.shade800, fontSize: 10.sp, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                ...inclusions.map((service) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 4.h),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(top: 2.h),
                          child: Icon(Icons.check_circle_outline_rounded, color: Colors.green.shade600, size: 16.sp),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            service.title.toString(),
                            style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade800, height: 1.35),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),

        // What's Excluded Card
        if (exclusions.isNotEmpty)
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: Colors.red.shade100),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2))],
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
                          padding: EdgeInsets.all(5.w),
                          decoration: BoxDecoration(color: Colors.red.shade50, shape: BoxShape.circle),
                          child: Icon(Icons.close_rounded, color: Colors.red.shade700, size: 14.sp),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'What is Excluded',
                          style: TextStyle(fontSize: 14.5.sp, fontWeight: FontWeight.bold, color: Colors.red.shade900),
                        ),
                      ],
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                      decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12.r)),
                      child: Text(
                        '${exclusions.length} items',
                        style: TextStyle(color: Colors.red.shade800, fontSize: 10.sp, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                ...exclusions.map((service) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 4.h),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(top: 2.h),
                          child: Icon(Icons.highlight_off_rounded, color: Colors.red.shade600, size: 16.sp),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            service.title.toString(),
                            style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade800, height: 1.35),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildPoliciesSection(SingleTourPackageDataEntities data) {
    final hasPolicy = AppHtmlHelper.hasContent(data.cancellationPolicy);
    final hasCondition = AppHtmlHelper.hasContent(data.generalCondition);

    if (!hasPolicy && !hasCondition) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Policies & Conditions', HugeIcons.strokeRoundedAlert02),
        SizedBox(height: 10.h),
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: Colors.amber.shade200),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))],
          ),
          child: ValueListenableBuilder<bool>(
            valueListenable: _isPoliciesExpandedNotifier,
            builder: (context, isExpanded, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: isExpanded ? const BoxConstraints() : BoxConstraints(maxHeight: 140.h),
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (hasPolicy) ...[
                              Row(
                                children: [
                                  Icon(Icons.gavel_rounded, size: 16.sp, color: Colors.amber.shade900),
                                  SizedBox(width: 6.w),
                                  Text(
                                    'Cancellation Policy',
                                    style: TextStyle(color: Colors.amber.shade900, fontWeight: FontWeight.bold, fontSize: 13.5.sp),
                                  ),
                                ],
                              ),
                              SizedBox(height: 6.h),
                              AppHtmlView(data: data.cancellationPolicy, textColor: Colors.grey.shade800, fontSize: 12.5.sp),
                            ],
                            if (hasPolicy && hasCondition) ...[
                              SizedBox(height: 12.h),
                              Divider(color: Colors.amber.shade100, height: 1),
                              SizedBox(height: 12.h),
                            ],
                            if (hasCondition) ...[
                              Row(
                                children: [
                                  Icon(Icons.info_outline_rounded, size: 16.sp, color: Colors.blue.shade800),
                                  SizedBox(width: 6.w),
                                  Text(
                                    'General Conditions & Child Policy',
                                    style: TextStyle(color: Colors.blue.shade900, fontWeight: FontWeight.bold, fontSize: 13.5.sp),
                                  ),
                                ],
                              ),
                              SizedBox(height: 6.h),
                              AppHtmlView(data: data.generalCondition, textColor: Colors.grey.shade800, fontSize: 12.5.sp),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  GestureDetector(
                    onTap: () => _isPoliciesExpandedNotifier.value = !_isPoliciesExpandedNotifier.value,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isExpanded ? 'View Less' : 'View All Policies',
                          style: TextStyle(color: Colors.amber.shade900, fontWeight: FontWeight.bold, fontSize: 12.5.sp),
                        ),
                        SizedBox(width: 4.w),
                        Icon(
                          isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                          color: Colors.amber.shade900,
                          size: 18.sp,
                        ),
                      ],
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

  Widget _buildSectionHeader(String title, dynamic icon, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            HugeIcon(icon: icon, color: AppColors.seed, size: 19.sp),
            SizedBox(width: 8.w),
            Text(
              title,
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
          ],
        ),
        if (subtitle != null) ...[
          SizedBox(height: 2.h),
          Padding(
            padding: EdgeInsets.only(left: 27.w),
            child: Text(
              subtitle,
              style: TextStyle(fontSize: 11.5.sp, color: Colors.grey.shade500),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPricingCard(SingleTourPackageDataEntities data) {
    final durationDays = _isValid(data.duration) ? data.duration.toString().trim() : '';
    final durationNights = _isValid(data.durationNight) ? data.durationNight.toString().trim() : '';
    final String durationLabel;
    if (durationDays.isNotEmpty && durationNights.isNotEmpty) {
      final dUnit = durationDays == '1' ? 'Day' : 'Days';
      final nUnit = durationNights == '1' ? 'Night' : 'Nights';
      durationLabel = '$durationDays $dUnit / $durationNights $nUnit';
    } else if (durationDays.isNotEmpty) {
      durationLabel = '$durationDays ${durationDays == '1' ? 'Day' : 'Days'}';
    } else if (durationNights.isNotEmpty) {
      durationLabel = '$durationNights ${durationNights == '1' ? 'Night' : 'Nights'}';
    } else {
      durationLabel = 'Flexible';
    }
    final double adultPrice = double.tryParse(data.b2CAdultPrice?.toString() ?? data.b2BAdultPrice?.toString() ?? '0') ?? 0.0;
    final double childPrice = double.tryParse(data.b2CChildPrice?.toString() ?? data.b2BChildPrice?.toString() ?? '0') ?? 0.0;
    final double discount = double.tryParse(data.b2CDiscount?.toString() ?? '0') ?? 0.0;
    final String discountType = data.b2CDiscountType?.toString().toUpperCase() ?? '';

    double finalAdultPrice = adultPrice;
    if (discount > 0) {
      if (discountType == 'PERCENTAGE') {
        finalAdultPrice = adultPrice - (adultPrice * discount / 100);
      } else {
        finalAdultPrice = adultPrice - discount;
      }
      if (finalAdultPrice < 0) finalAdultPrice = 0;
    }

    String validityText = '';
    if (data.createdAt != null && data.validTillDate != null) {
      validityText =
          'Valid: ${DateFormat('dd MMM yyyy').format(data.createdAt!.toLocal())} – ${DateFormat('dd MMM yyyy').format(data.validTillDate!.toLocal())}';
    } else if (data.validTillDate != null) {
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
              Text(
                'Pricing Breakdown',
                style: TextStyle(fontSize: 16.5.sp, fontWeight: FontWeight.bold, color: Colors.black87),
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
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12.sp),
            ),
          ],
          SizedBox(height: 16.h),

          // Duration Row
          if (durationDays.isNotEmpty || durationNights.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    HugeIcon(icon: HugeIcons.strokeRoundedClock01, color: Colors.grey.shade500, size: 14.sp),
                    SizedBox(width: 6.w),
                    Text(
                      'Duration',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13.5.sp),
                    ),
                  ],
                ),
                Text(
                  durationLabel,
                  style: TextStyle(color: Colors.black87, fontSize: 13.5.sp, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Divider(color: Colors.grey.shade100, height: 1),
            SizedBox(height: 10.h),
          ],

          // Adult Price Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  HugeIcon(icon: HugeIcons.strokeRoundedUser, color: Colors.grey.shade500, size: 14.sp),
                  SizedBox(width: 6.w),
                  Text(
                    'Adult (per person)',
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 13.5.sp),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'BDT ${amountFormatter(finalAdultPrice)}',
                    style: TextStyle(color: AppColors.seed, fontSize: 15.sp, fontWeight: FontWeight.bold),
                  ),
                  if (discount > 0 && adultPrice > finalAdultPrice)
                    Text(
                      'BDT ${amountFormatter(adultPrice)}',
                      style: TextStyle(color: Colors.grey.shade400, fontSize: 11.5.sp, decoration: TextDecoration.lineThrough),
                    ),
                ],
              ),
            ],
          ),

          // Child Price Row
          if (childPrice > 0) ...[
            SizedBox(height: 10.h),
            Divider(color: Colors.grey.shade100, height: 1),
            SizedBox(height: 10.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    HugeIcon(icon: HugeIcons.strokeRoundedUserGroup, color: Colors.grey.shade500, size: 14.sp),
                    SizedBox(width: 6.w),
                    Text(
                      'Child (per person)',
                      style: TextStyle(color: Colors.grey.shade700, fontSize: 13.5.sp),
                    ),
                  ],
                ),
                Text(
                  'BDT ${amountFormatter(childPrice)}',
                  style: TextStyle(color: Colors.black87, fontSize: 14.sp, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],

          // Promo notice banner if discount exists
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
                      'Special price applied! You save ${discountType == 'PERCENTAGE' ? '$discount%' : 'BDT ${amountFormatter(discount)}'} on this package.',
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

  Widget _buildBottomBookingBar(SingleTourPackageDataEntities data) {
    final double adultPrice = double.tryParse(data.b2CAdultPrice?.toString() ?? '0') ?? 0.0;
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
      title: "Total Price",
      price: "BDT ${amountFormatter(finalPrice)}",
      priceUnit: "/person",
      originalPrice: (discount > 0 && adultPrice > finalPrice) ? "BDT ${amountFormatter(adultPrice)}" : null,
      buttonText: "Book Package",
      onButtonPressed: () {
        if (!AuthService.isLoggedIn) {
          Navigator.pushNamed(
            context,
            AppRoutes.signIn,
            arguments: SignInPageArgs(targetRoute: AppRoutes.confirmTourBookingPage, targetArguments: data),
          );
          return;
        }

        Navigator.pushNamed(context, AppRoutes.confirmTourBookingPage, arguments: data);
      },
    );
  }
}
