import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/utilities/amount_formatter.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../flight_booking_history/presentation/widgets/copy_button.dart';
import '../../domain/entities/tour_package_booking_details_response_entities.dart';
import '../../domain/entities/tour_package_booking_list_response_entities.dart';
import '../bloc/holiday_bloc.dart';
import '../widgets/tour_booking_status_chip.dart';

class TourPackageBookingDetailsPage extends StatefulWidget {
  final String? id;
  final TourPackageBookingDetailsResponseDataEntities? initialData;

  const TourPackageBookingDetailsPage({super.key, this.id, this.initialData});

  @override
  State<TourPackageBookingDetailsPage> createState() => _TourPackageBookingDetailsPageState();
}

class _TourPackageBookingDetailsPageState extends State<TourPackageBookingDetailsPage> {
  String? _bookingId;
  bool _hasFetched = false;

  @override
  void initState() {
    super.initState();
    _bookingId = widget.id;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasFetched) {
      if (_bookingId == null || _bookingId!.isEmpty) {
        final args = ModalRoute.of(context)?.settings.arguments;
        if (args is String) {
          _bookingId = args;
        } else if (args is Map && args.containsKey('id')) {
          _bookingId = args['id']?.toString();
        } else if (args is Map && args.containsKey('bookingId')) {
          _bookingId = args['bookingId']?.toString();
        } else if (args is Map && args.containsKey('booking_id')) {
          _bookingId = args['booking_id']?.toString();
        } else if (args is TourPackageBookingListResponseDataEntities) {
          _bookingId = args.bookingId?.toString() ?? args.tourId?.toString();
        } else if (args != null) {
          _bookingId = args.toString();
        }
      }

      if (_bookingId != null && _bookingId!.isNotEmpty) {
        _hasFetched = true;
        context.read<HolidayBloc>().add(GetTourPackageBookingDetailsEvent(id: _bookingId!));
      }
    }
  }

  String _formatDate(DateTime? date, {String format = 'dd MMM yyyy'}) {
    if (date == null) return '';
    try {
      return DateFormat(format).format(date.toLocal());
    } catch (_) {
      return date.toString().split(' ').first;
    }
  }

  bool _isValid(dynamic val) {
    if (val == null) return false;
    final str = val.toString().trim();
    if (str.isEmpty) return false;
    final lower = str.toLowerCase();
    return lower != 'null' && lower != 'undefined' && lower != 'n/a' && lower != '--' && lower != '-';
  }

  bool _hasTourOverview(TourPackageBookingDetailsResponseDataEntities data) {
    return _isValid(data.duration) ||
        _isValid(data.travelerAdult) ||
        _isValid(data.groupSize) ||
        data.doubleRoom != null ||
        data.twinRoom != null ||
        data.validTillDate != null ||
        data.createdAt != null ||
        _isValid(data.details);
  }

  bool _hasContactInfo(TourPackageBookingDetailsResponseDataEntities data) {
    return _isValid(data.firstName) ||
        _isValid(data.email) ||
        _isValid(data.phone) ||
        _isValid(data.address) ||
        _isValid(data.noteFromCustomer);
  }

  String _getFullImageUrl(String? path) {
    if (path == null || path.trim().isEmpty) return '';
    final trimmed = path.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final base = AppUrls.imageBaseUrl.endsWith('/')
        ? AppUrls.imageBaseUrl.substring(0, AppUrls.imageBaseUrl.length - 1)
        : AppUrls.imageBaseUrl;
    final cleanPath = trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;
    return '$base/$cleanPath';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: const CustomAppBar(title: 'Booking Details'),
      body: SafeArea(
        child: BlocBuilder<HolidayBloc, HolidayState>(
          buildWhen: (previous, current) =>
              current is TourPackageBookingDetailsLoadingState ||
              current is TourPackageBookingDetailsSuccessState ||
              current is TourPackageBookingDetailsFailureState,
          builder: (context, state) {
            if (state is TourPackageBookingDetailsLoadingState) {
              return _buildShimmerLoading();
            } else if (state is TourPackageBookingDetailsFailureState) {
              return _buildErrorState(context, state.message);
            } else if (state is TourPackageBookingDetailsSuccessState) {
              final data = state.response.data;
              if (data == null) {
                return _buildNotFoundState(context);
              }
              return _buildContent(data);
            } else if (widget.initialData != null) {
              return _buildContent(widget.initialData!);
            }

            return _buildShimmerLoading();
          },
        ),
      ),
    );
  }

  Widget _buildContent(TourPackageBookingDetailsResponseDataEntities data) {
    final double adultPrice = double.tryParse(data.adultPrice?.toString() ?? '0') ?? 0.0;
    final double childPrice = double.tryParse(data.childPrice?.toString() ?? '0') ?? 0.0;
    final int adults = int.tryParse(data.travelerAdult?.toString() ?? '1') ?? 1;
    final int children = int.tryParse(data.travelerChild?.toString() ?? '0') ?? 0;
    final int totalTravelers = (adults + children) > 0 ? (adults + children) : 1;

    final double discount = double.tryParse(data.discount?.toString() ?? '0') ?? 0.0;
    final String discountType = (data.discountType ?? '').toString().toUpperCase();

    final double subtotal = (adultPrice * adults) + (childPrice * children);
    double discountAmount = 0.0;
    if (discount > 0) {
      if (discountType == 'PERCENTAGE') {
        discountAmount = subtotal * discount / 100;
      } else {
        discountAmount = discount;
      }
    }

    double finalTotal = subtotal - discountAmount;
    if (finalTotal < 0) finalTotal = 0;

    final rawBookingRef = data.bookingRef?.toString().trim();
    final bool hasValidBookingRef = rawBookingRef != null &&
        rawBookingRef.isNotEmpty &&
        rawBookingRef != 'AT-T-00NaN' &&
        rawBookingRef.toLowerCase() != 'null' &&
        rawBookingRef.toLowerCase() != 'undefined';
    final bookingRefStr = hasValidBookingRef ? rawBookingRef : null;

    final rawBookingId = data.id?.toString().trim() ?? '';
    final bool hasValidBookingId = rawBookingId.isNotEmpty &&
        rawBookingId.toLowerCase() != 'null' &&
        rawBookingId.toLowerCase() != 'undefined';

    final displayRef = hasValidBookingRef
        ? bookingRefStr!
        : (hasValidBookingId ? '#$rawBookingId' : '');

    return RefreshIndicator(
      color: const Color(0xFFFA7B1E),
      onRefresh: () async {
        if (_bookingId != null && _bookingId!.isNotEmpty) {
          context.read<HolidayBloc>().add(GetTourPackageBookingDetailsEvent(id: _bookingId!));
        }
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 40.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Hero Card: Package Title, Destination, Status & Ref
            _buildHeroCard(data, displayRef, bookingRefStr, finalTotal),

            // 2. Photos Gallery (if any)
            if (data.photos != null && data.photos!.isNotEmpty) ...[
              SizedBox(height: 16.h),
              _buildPhotosCard(data.photos!),
            ],

            // 3. Tour Overview & Room Info Card (Show only if tour overview data exists)
            if (_hasTourOverview(data)) ...[
              SizedBox(height: 16.h),
              _buildTourOverviewCard(data, totalTravelers, adults, children),
            ],

            SizedBox(height: 16.h),

            // 4. Pricing & Payment Breakdown Card
            _buildPricingCard(adultPrice, childPrice, adults, children, subtotal, discount, discountType, discountAmount, finalTotal),

            // 5. Contact Information & Customer Notes Card (Show only if contact details exist from API)
            if (_hasContactInfo(data)) ...[
              SizedBox(height: 16.h),
              _buildContactInfoCard(data),
            ],

            // 6. Included & Excluded Services Card (if any)
            if ((data.includeServices != null && data.includeServices!.isNotEmpty) ||
                (data.excludeServices != null && data.excludeServices!.isNotEmpty) ||
                (data.highlightServices != null && data.highlightServices!.isNotEmpty)) ...[
              SizedBox(height: 16.h),
              _buildServicesCard(data),
            ],

            SizedBox(height: 16.h),

            // 7. Customer Support Card
            _buildSupportCard(context),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // 1. HERO CARD
  // -------------------------------------------------------------
  Widget _buildHeroCard(TourPackageBookingDetailsResponseDataEntities data, String displayRef, String? rawRef, double payable) {
    final title = _isValid(data.title) ? data.title.toString().trim() : 'Holiday Tour Package';
    final tourType = _isValid(data.tourType) ? data.tourType.toString().trim() : '';
    final destParts = [
      if (_isValid(data.cityName)) data.cityName.toString().trim(),
      if (_isValid(data.countryName)) data.countryName.toString().trim(),
    ];
    final destination = destParts.join(', ');

    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(color: const Color(0xFFFA7B1E).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14.r)),
                child: HugeIcon(icon: HugeIcons.strokeRoundedBeach02, color: const Color(0xFFFA7B1E), size: 26.sp),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.montserrat(fontSize: 16.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B), height: 1.25),
                    ),
                    SizedBox(height: 4.h),
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 4.h,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (tourType.isNotEmpty)
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFA7B1E).withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              tourType,
                              style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.w600, color: const Color(0xFFFA7B1E)),
                            ),
                          ),
                        if (destination.isNotEmpty)
                          Text(
                            destination,
                            style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w500, color: const Color(0xFF64748B)),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              TourBookingStatusChip(status: data.status?.toString()),
            ],
          ),

          Padding(
            padding: EdgeInsets.symmetric(vertical: 14.h),
            child: Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
          ),

          // Booking Ref & Travel Date
          if (displayRef.isNotEmpty || _formatDate(data.travelDate).isNotEmpty)
            Row(
              children: [
                if (displayRef.isNotEmpty)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Booking Reference',
                          style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade500),
                        ),
                        SizedBox(height: 4.h),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                displayRef,
                                style: GoogleFonts.montserrat(fontSize: 13.5.sp, fontWeight: FontWeight.w700, color: Colors.black87),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (rawRef != null && rawRef.isNotEmpty && rawRef.toLowerCase() != 'null' && rawRef.toLowerCase() != 'undefined') ...[
                              SizedBox(width: 4.w),
                              CopyButton(textToCopy: rawRef),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                if (_formatDate(data.travelDate).isNotEmpty)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: displayRef.isNotEmpty ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Travel Date',
                          style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade500),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          _formatDate(data.travelDate),
                          style: GoogleFonts.montserrat(fontSize: 13.5.sp, fontWeight: FontWeight.w600, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

          SizedBox(height: 12.h),

          // Total Price Container
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: const Color(0xFFFA7B1E).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: const Color(0xFFFA7B1E).withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.payments_outlined, size: 18.sp, color: const Color(0xFFFA7B1E)),
                    SizedBox(width: 8.w),
                    Text(
                      'Total Payable',
                      style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w600, color: const Color(0xFFFA7B1E)),
                    ),
                  ],
                ),
                Text(
                  '৳ ${amountFormatter(payable)}',
                  style: GoogleFonts.montserrat(fontSize: 15.sp, fontWeight: FontWeight.w800, color: const Color(0xFFFA7B1E)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // 2. PHOTOS CARD
  // -------------------------------------------------------------
  Widget _buildPhotosCard(List<PhotoEntities> photos) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              HugeIcon(icon: HugeIcons.strokeRoundedImage01, color: const Color(0xFFFA7B1E), size: 20.sp),
              SizedBox(width: 10.w),
              Text(
                'Tour Gallery',
                style: GoogleFonts.montserrat(fontSize: 14.5.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          SizedBox(
            height: 110.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: photos.length,
              separatorBuilder: (context, index) => SizedBox(width: 10.w),
              itemBuilder: (context, index) {
                final rawUrl = photos[index].photo?.toString() ?? '';
                final photoUrl = _getFullImageUrl(rawUrl);
                return GestureDetector(
                  onTap: () {
                    if (photoUrl.isNotEmpty) {
                      showDialog(
                        context: context,
                        builder: (ctx) => Dialog(
                          backgroundColor: Colors.transparent,
                          insetPadding: EdgeInsets.all(16.w),
                          child: Stack(
                            alignment: Alignment.topRight,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16.r),
                                child: InteractiveViewer(
                                  child: CachedNetworkImage(
                                    imageUrl: photoUrl,
                                    fit: BoxFit.contain,
                                    placeholder: (context, url) => Container(
                                      height: 250.h,
                                      color: Colors.black26,
                                      child: const Center(
                                        child: CircularProgressIndicator(color: Color(0xFFFA7B1E)),
                                      ),
                                    ),
                                    errorWidget: (context, url, error) => Container(
                                      height: 250.h,
                                      color: Colors.black26,
                                      child: const Center(
                                        child: Icon(Icons.broken_image_rounded, color: Colors.white, size: 48),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    icon: const Icon(Icons.close, color: Colors.white, size: 20),
                                    onPressed: () => Navigator.pop(ctx),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: CachedNetworkImage(
                      imageUrl: photoUrl,
                      width: 150.w,
                      height: 110.h,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        width: 150.w,
                        color: Colors.grey.shade200,
                        child: const Center(child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFFA7B1E))),
                      ),
                      errorWidget: (context, url, error) => Container(
                        width: 150.w,
                        color: Colors.grey.shade100,
                        child: Icon(Icons.broken_image_rounded, color: Colors.grey.shade400),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // 3. TOUR OVERVIEW & ROOM CONFIGURATION CARD
  // -------------------------------------------------------------
  Widget _buildTourOverviewCard(TourPackageBookingDetailsResponseDataEntities data, int totalTravelers, int adults, int children) {
    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              HugeIcon(icon: HugeIcons.strokeRoundedDocumentAttachment, color: const Color(0xFFFA7B1E), size: 20.sp),
              SizedBox(width: 10.w),
              Text(
                'Tour Details & Requirements',
                style: GoogleFonts.montserrat(fontSize: 15.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          if (_isValid(data.duration))
            _buildInfoRow('Duration', data.duration.toString().trim()),
          _buildInfoRow(
            'Travelers',
            '$totalTravelers Person${totalTravelers > 1 ? 's' : ''} ($adults Adult${children > 0 ? ', $children Child' : ''})',
          ),
          if (_isValid(data.groupSize)) _buildInfoRow('Group Size', '${data.groupSize.toString().trim()} Person(s)'),
          if (data.doubleRoom != null || data.twinRoom != null)
            _buildInfoRow(
              'Room Allocation',
              '${data.doubleRoom != null ? 'Double: ${data.doubleRoom}' : ''} ${data.twinRoom != null ? 'Twin: ${data.twinRoom}' : ''}'.trim(),
            ),
          if (data.validTillDate != null) _buildInfoRow('Validity Till', _formatDate(data.validTillDate)),
          if (data.createdAt != null) _buildInfoRow('Booked On', _formatDate(data.createdAt)),

          if (_isValid(data.details)) ...[
            Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h),
              child: Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
            ),
            Text(
              'Package Overview:',
              style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 6.h),
            Text(
              data.details.toString().trim(),
              style: TextStyle(fontSize: 12.5.sp, color: const Color(0xFF64748B), height: 1.4),
            ),
          ],
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // 4. PRICING BREAKDOWN CARD
  // -------------------------------------------------------------
  Widget _buildPricingCard(
    double adultPrice,
    double childPrice,
    int adults,
    int children,
    double subtotal,
    double discount,
    String discountType,
    double discountAmount,
    double finalTotal,
  ) {
    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              HugeIcon(icon: HugeIcons.strokeRoundedInvoice03, color: const Color(0xFFFA7B1E), size: 20.sp),
              SizedBox(width: 10.w),
              Text(
                'Price Summary',
                style: GoogleFonts.montserrat(fontSize: 15.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          _buildPriceRow('Adult Price ($adults × ৳ ${amountFormatter(adultPrice)})', '৳ ${amountFormatter(adultPrice * adults)}'),
          if (children > 0 && childPrice > 0)
            _buildPriceRow('Child Price ($children × ৳ ${amountFormatter(childPrice)})', '৳ ${amountFormatter(childPrice * children)}'),
          _buildPriceRow('Subtotal', '৳ ${amountFormatter(subtotal)}'),
          if (discount > 0)
            _buildPriceRow(
              'Discount ${discountType == 'PERCENTAGE' ? '(${discount.toStringAsFixed(0)}%)' : ''}',
              '- ৳ ${amountFormatter(discountAmount)}',
              isDiscount: true,
            ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: Divider(height: 1, thickness: 1, color: Colors.grey.shade200),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Payable',
                style: GoogleFonts.montserrat(fontSize: 14.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
              ),
              Text(
                '৳ ${amountFormatter(finalTotal)}',
                style: GoogleFonts.montserrat(fontSize: 16.sp, fontWeight: FontWeight.w800, color: const Color(0xFFFA7B1E)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // 5. CONTACT INFORMATION CARD
  // -------------------------------------------------------------
  Widget _buildContactInfoCard(TourPackageBookingDetailsResponseDataEntities data) {
    final name = data.firstName?.toString().trim();
    final email = data.email?.toString().trim();
    final phone = data.phone?.toString().trim();
    final address = data.address?.toString().trim();
    final note = data.noteFromCustomer?.toString().trim();

    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              HugeIcon(icon: HugeIcons.strokeRoundedUserCheck01, color: const Color(0xFFFA7B1E), size: 20.sp),
              SizedBox(width: 10.w),
              Text(
                'Contact Details',
                style: GoogleFonts.montserrat(fontSize: 15.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          if (_isValid(name)) _buildInfoRow('Contact Person', name!),
          if (_isValid(email)) _buildInfoRow('Email Address', email!),
          if (_isValid(phone)) _buildInfoRow('Phone Number', phone!),
          if (_isValid(address)) _buildInfoRow('Address', address!),

          if (_isValid(note)) ...[
            Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h),
              child: Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
            ),
            Text(
              'Special Requests / Notes:',
              style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 6.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: const Color(0xFFFA7B1E).withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: const Color(0xFFFA7B1E).withValues(alpha: 0.15)),
              ),
              child: Text(
                note!,
                style: TextStyle(fontSize: 12.5.sp, color: const Color(0xFF334155), fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // 6. INCLUDED & EXCLUDED SERVICES CARD
  // -------------------------------------------------------------
  Widget _buildServicesCard(TourPackageBookingDetailsResponseDataEntities data) {
    final includes = data.includeServices ?? [];
    final excludes = data.excludeServices ?? [];
    final highlights = data.highlightServices ?? [];

    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              HugeIcon(icon: HugeIcons.strokeRoundedCheckList, color: const Color(0xFFFA7B1E), size: 20.sp),
              SizedBox(width: 10.w),
              Text(
                'Services & Amenities',
                style: GoogleFonts.montserrat(fontSize: 15.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
              ),
            ],
          ),
          SizedBox(height: 14.h),

          // Highlights
          if (highlights.isNotEmpty) ...[
            Text(
              'Highlights',
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: const Color(0xFFFA7B1E)),
            ),
            SizedBox(height: 8.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: highlights.map((h) {
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFA7B1E).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: const Color(0xFFFA7B1E).withValues(alpha: 0.25)),
                  ),
                  child: Text(
                    h.toString(),
                    style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w600, color: const Color(0xFFFA7B1E)),
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: 14.h),
          ],

          // Included
          if (includes.isNotEmpty) ...[
            Text(
              'Included in Package',
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: const Color(0xFF00A86B)),
            ),
            SizedBox(height: 8.h),
            ...includes.map(
              (s) => Padding(
                padding: EdgeInsets.only(bottom: 6.h),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: const Color(0xFF00A86B), size: 16.sp),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        s.title?.toString() ?? '',
                        style: TextStyle(fontSize: 12.5.sp, color: const Color(0xFF334155)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10.h),
          ],

          // Excluded
          if (excludes.isNotEmpty) ...[
            Text(
              'Excluded from Package',
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: const Color(0xFFE52020)),
            ),
            SizedBox(height: 8.h),
            ...excludes.map(
              (s) => Padding(
                padding: EdgeInsets.only(bottom: 6.h),
                child: Row(
                  children: [
                    Icon(Icons.cancel_rounded, color: const Color(0xFFE52020), size: 16.sp),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        s.title?.toString() ?? '',
                        style: TextStyle(fontSize: 12.5.sp, color: const Color(0xFF64748B)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // 7. SUPPORT / NEED HELP CARD
  // -------------------------------------------------------------
  Widget _buildSupportCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(color: const Color(0xFFFA7B1E).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12.r)),
            child: Icon(Icons.support_agent_rounded, color: const Color(0xFFFA7B1E), size: 24.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Need assistance with your tour?',
                  style: GoogleFonts.montserrat(fontSize: 13.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Our holiday travel specialists are ready to guide you.',
                  style: TextStyle(fontSize: 11.5.sp, color: const Color(0xFF64748B)),
                ),
              ],
            ),
          ),
          SizedBox(width: 6.w),
          TextButton(
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.supportCenterPage);
            },
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFFA7B1E),
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            ),
            child: Text(
              'Get Help',
              style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // HELPER ROWS
  // -------------------------------------------------------------
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600),
          ),
          Flexible(
            child: Text(
              value,
              style: GoogleFonts.montserrat(fontSize: 12.5.sp, fontWeight: FontWeight.w600, color: const Color(0xFF1E293B)),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, String price, {bool isDiscount = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade600),
          ),
          Text(
            price,
            style: GoogleFonts.montserrat(fontSize: 13.sp, fontWeight: FontWeight.w600, color: isDiscount ? const Color(0xFF00A86B) : Colors.black87),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // SHIMMER LOADING STATE
  // -------------------------------------------------------------
  Widget _buildShimmerLoading() {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 40.h),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade200,
        highlightColor: Colors.grey.shade100,
        child: Column(
          children: [
            Container(
              height: 180.h,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18.r)),
            ),
            SizedBox(height: 16.h),
            Container(
              height: 140.h,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18.r)),
            ),
            SizedBox(height: 16.h),
            Container(
              height: 160.h,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18.r)),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // ERROR & NOT FOUND STATES
  // -------------------------------------------------------------
  Widget _buildErrorState(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 24.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, color: AppColors.seed, size: 48.sp),
            SizedBox(height: 14.h),
            Text(
              'Failed to load details',
              style: GoogleFonts.montserrat(fontSize: 16.sp, fontWeight: FontWeight.w700, color: Colors.black87),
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
                if (_bookingId != null && _bookingId!.isNotEmpty) {
                  context.read<HolidayBloc>().add(GetTourPackageBookingDetailsEvent(id: _bookingId!));
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFA7B1E),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotFoundState(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 24.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 56.sp, color: Colors.grey.shade400),
            SizedBox(height: 14.h),
            Text(
              'Booking Not Found',
              style: GoogleFonts.montserrat(fontSize: 16.sp, fontWeight: FontWeight.w700, color: Colors.black87),
            ),
            SizedBox(height: 6.h),
            Text(
              'The requested tour package booking details could not be found.',
              style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFA7B1E),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
              ),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }
}
