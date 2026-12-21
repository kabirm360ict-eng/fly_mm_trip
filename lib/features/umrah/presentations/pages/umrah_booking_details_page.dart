import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/utilities/amount_formatter.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../flight_booking_history/presentation/widgets/copy_button.dart';
import '../../domain/entities/umrah_booking_details_response_entities.dart';
import '../bloc/umrah_bloc.dart';
import '../widgets/umrah_booking_status_chip.dart';

class UmrahBookingDetailsPage extends StatefulWidget {
  final String? id;
  final UmrahBookingDetailsResponseDataEntities? initialData;

  const UmrahBookingDetailsPage({super.key, this.id, this.initialData});

  @override
  State<UmrahBookingDetailsPage> createState() => _UmrahBookingDetailsPageState();
}

class _UmrahBookingDetailsPageState extends State<UmrahBookingDetailsPage> {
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
        } else if (args != null) {
          _bookingId = args.toString();
        }
      }

      if (_bookingId != null && _bookingId!.isNotEmpty) {
        _hasFetched = true;
        context.read<UmrahBloc>().add(GetUmrahBookingDetailsEvent(id: _bookingId));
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

  bool _hasPackageOverview(UmrahBookingDetailsResponseDataEntities data) {
    return _isValid(data.packageName) ||
        _isValid(data.duration) ||
        _isValid(data.groupSize) ||
        data.validTillDate != null ||
        data.journeyStartDate != null ||
        data.journeyEndDate != null ||
        _isValid(data.totalAccommodation) ||
        _isValid(data.totalDestination) ||
        _isValid(data.meetingPoint);
  }

  bool _hasTravelerOrContactInfo(UmrahBookingDetailsResponseDataEntities data, int adults, int children) {
    final name = data.firstName?.toString().trim();
    final email = data.email?.toString().trim();
    final phone = data.phone?.toString().trim();
    final address = data.address?.toString().trim();
    return _isValid(name) || _isValid(email) || _isValid(phone) || _isValid(address) || (adults + children) > 0;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UmrahBloc, UmrahState>(
      builder: (context, state) {
        UmrahBookingDetailsResponseDataEntities? currentData;
        if (state is UmrahBookingDetailsSuccessState) {
          currentData = state.umrahBookingDetailsEntities.data;
        } else if (widget.initialData != null) {
          currentData = widget.initialData;
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          appBar: CustomAppBar(
            title: 'Booking Details',
            actions: [
              if (currentData != null)
                IconButton(
                  tooltip: 'Download E-Ticket (PDF)',
                  icon: const Icon(Icons.picture_as_pdf_outlined, color: AppColors.seed),
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.umrahBookingPdfPreview, arguments: currentData);
                  },
                ),
              SizedBox(width: 8.w),
            ],
          ),
          body: SafeArea(
            child: Builder(
              builder: (context) {
                if (state is UmrahBookingDetailsLoadingState) {
                  return _buildShimmerLoading();
                } else if (state is UmrahBookingDetailsFailureState) {
                  return _buildErrorState(context, state.message);
                } else if (state is UmrahBookingDetailsSuccessState) {
                  final data = state.umrahBookingDetailsEntities.data;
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
      },
    );
  }

  Widget _buildContent(UmrahBookingDetailsResponseDataEntities data) {
    final double basePrice = double.tryParse(data.pricePerPerson?.toString() ?? data.b2CPricePerPerson?.toString() ?? '0') ?? 0.0;
    final double discount = double.tryParse(data.discount?.toString() ?? data.b2CDiscount?.toString() ?? '0') ?? 0.0;
    final String discountType = (data.discountType ?? data.b2CDiscountType ?? '').toString().toUpperCase();

    final int adults = int.tryParse(data.travelerAdult?.toString() ?? '1') ?? 1;
    final int children = int.tryParse(data.travelerChild?.toString() ?? '0') ?? 0;
    final int totalTravelers = (adults + children) > 0 ? (adults + children) : 1;

    double unitFinalPrice = basePrice;
    double discountPerPerson = 0.0;
    if (discount > 0) {
      if (discountType == 'PERCENTAGE') {
        discountPerPerson = basePrice * discount / 100;
        unitFinalPrice = basePrice - discountPerPerson;
      } else {
        discountPerPerson = discount;
        unitFinalPrice = basePrice - discount;
      }
      if (unitFinalPrice < 0) unitFinalPrice = 0;
    }

    final double totalBasePrice = basePrice * totalTravelers;
    final double totalDiscountSaved = discountPerPerson * totalTravelers;
    final double finalTotalPrice = unitFinalPrice * totalTravelers;

    final bookingRefStr = data.bookingRef?.toString() ?? data.bookingId?.toString() ?? data.id?.toString() ?? '';

    return RefreshIndicator(
      color: AppColors.seed,
      onRefresh: () async {
        if (_bookingId != null && _bookingId!.isNotEmpty) {
          context.read<UmrahBloc>().add(GetUmrahBookingDetailsEvent(id: _bookingId));
        }
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 40.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Hero Card: Booking Reference & Status
            _buildHeroBookingCard(data, bookingRefStr),

            SizedBox(height: 14.h),

            // Download E-Ticket (PDF) Action Button
            _buildDownloadPdfButton(data),

            // 2. Package Overview Card (Show only if package overview data exists)
            if (_hasPackageOverview(data)) ...[SizedBox(height: 16.h), _buildPackageOverviewCard(data)],

            // 3. Traveler & Contact Info Card (Show only if traveler or contact info exists)
            if (_hasTravelerOrContactInfo(data, adults, children)) ...[SizedBox(height: 16.h), _buildTravelerAndContactCard(data, adults, children)],

            SizedBox(height: 16.h),

            // 4. Price Breakdown Card
            _buildPriceBreakdownCard(
              data: data,
              basePrice: basePrice,
              discount: discount,
              discountType: discountType,
              discountPerPerson: discountPerPerson,
              unitFinalPrice: unitFinalPrice,
              adults: adults,
              children: children,
              totalTravelers: totalTravelers,
              totalBasePrice: totalBasePrice,
              totalDiscountSaved: totalDiscountSaved,
              finalTotalPrice: finalTotalPrice,
            ),

            SizedBox(height: 16.h),

            // 5. Important Information & Support
            _buildSupportInformationCard(context),
          ],
        ),
      ),
    );
  }

  // 1. Hero Card
  Widget _buildHeroBookingCard(UmrahBookingDetailsResponseDataEntities data, String bookingRef) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.seed, Color(0xFFC62828)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [BoxShadow(color: AppColors.seed.withValues(alpha: 0.25), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      padding: EdgeInsets.all(18.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
                    child: Icon(Icons.mosque_rounded, color: Colors.white, size: 20.sp),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'UMRAH BOOKING',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 12.sp, fontWeight: FontWeight.w700, letterSpacing: 1.2),
                  ),
                ],
              ),
              UmrahBookingStatusChip(status: data.status),
            ],
          ),
          SizedBox(height: 16.h),
          Text(
            'Booking Reference',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12.sp, fontWeight: FontWeight.w500),
          ),
          SizedBox(height: 4.h),
          Row(
            children: [
              Text(
                bookingRef,
                style: TextStyle(color: Colors.white, fontSize: 20.sp, fontWeight: FontWeight.w800, letterSpacing: 0.5),
              ),
              SizedBox(width: 10.w),
              CopyButton(textToCopy: bookingRef, iconColor: Colors.white70, copiedColor: Colors.greenAccent),
            ],
          ),
          if (data.createdAt != null) ...[
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
              decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8.r)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.calendar_today_outlined, size: 12.sp, color: Colors.white70),
                  SizedBox(width: 6.w),
                  Text(
                    'Booked on ${_formatDate(data.createdAt, format: 'dd MMM yyyy, hh:mm a')}',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 11.sp),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // 2. Package Overview Card
  Widget _buildPackageOverviewCard(UmrahBookingDetailsResponseDataEntities data) {
    final packageName = _isValid(data.packageName) ? data.packageName.toString().trim() : 'Umrah Package';
    final duration = _isValid(data.duration) ? data.duration.toString().trim() : '';
    final groupSize = _isValid(data.groupSize) ? data.groupSize.toString().trim() : '';
    final meetingPoint = _isValid(data.meetingPoint) ? data.meetingPoint.toString().trim() : '';
    final totalAccom = _isValid(data.totalAccommodation) ? data.totalAccommodation.toString().trim() : '';
    final totalDest = _isValid(data.totalDestination) ? data.totalDestination.toString().trim() : '';

    return Container(
      decoration: _cardDecoration(),
      padding: EdgeInsets.all(18.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(icon: Icons.card_travel_rounded, title: 'Package Overview'),
          SizedBox(height: 12.h),
          Text(
            packageName,
            style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.bold, color: Colors.black87, height: 1.3),
          ),
          SizedBox(height: 10.h),

          // Duration & Group Size Badges
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              if (duration.isNotEmpty) _buildBadge(icon: Icons.access_time_rounded, label: duration),
              if (groupSize.isNotEmpty) _buildBadge(icon: Icons.groups_outlined, label: 'Group: $groupSize'),
              if (data.validTillDate != null)
                _buildBadge(icon: Icons.event_available_outlined, label: 'Valid Till: ${_formatDate(data.validTillDate)}'),
            ],
          ),

          SizedBox(height: 16.h),

          // Journey Dates Timeline
          if (data.journeyStartDate != null || data.journeyEndDate != null)
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Journey Starts',
                          style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          _formatDate(data.journeyStartDate),
                          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_rounded, color: AppColors.seed, size: 20.sp),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Journey Ends',
                          style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          _formatDate(data.journeyEndDate),
                          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          SizedBox(height: 14.h),

          // Package attributes
          if (totalAccom.isNotEmpty)
            _buildDetailRow(icon: Icons.hotel_outlined, title: 'Accommodations', value: '$totalAccom Hotels / Stays Included'),
          if (totalDest.isNotEmpty) ...[
            SizedBox(height: 10.h),
            _buildDetailRow(icon: Icons.location_on_outlined, title: 'Destinations', value: '$totalDest Places & Holy Sites'),
          ],
          if (meetingPoint.isNotEmpty) ...[
            SizedBox(height: 10.h),
            _buildDetailRow(icon: Icons.pin_drop_outlined, title: 'Meeting Point', value: meetingPoint),
          ],

          if (data.umrahId != null) ...[
            SizedBox(height: 14.h),
            Divider(height: 1, color: Colors.grey.shade200),
            SizedBox(height: 12.h),
            InkWell(
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.umrahPackageDetailsPage, arguments: data.umrahId.toString());
              },
              borderRadius: BorderRadius.circular(8.r),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 4.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.menu_book_rounded, size: 16.sp, color: AppColors.seed),
                        SizedBox(width: 8.w),
                        Text(
                          'View Full Package Details & Itinerary',
                          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700, color: AppColors.seed),
                        ),
                      ],
                    ),
                    Icon(Icons.arrow_forward_ios_rounded, size: 13.sp, color: AppColors.seed),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // 3. Traveler & Contact Information Card
  Widget _buildTravelerAndContactCard(UmrahBookingDetailsResponseDataEntities data, int adults, int children) {
    final contactName = data.firstName?.toString().trim();
    final email = data.email?.toString().trim();
    final phone = data.phone?.toString().trim();
    final address = data.address?.toString().trim();
    final hasContactSection = _isValid(contactName) || _isValid(email) || _isValid(phone) || _isValid(address);

    return Container(
      decoration: _cardDecoration(),
      padding: EdgeInsets.all(18.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(icon: Icons.person_outline_rounded, title: 'Contact & Travelers'),
          if (hasContactSection) ...[
            SizedBox(height: 14.h),
            if (_isValid(contactName)) _buildDetailRow(icon: Icons.account_circle_outlined, title: 'Contact Name', value: contactName!),
            if (_isValid(email)) ...[SizedBox(height: 10.h), _buildDetailRow(icon: Icons.email_outlined, title: 'Email Address', value: email!)],
            if (_isValid(phone)) ...[SizedBox(height: 10.h), _buildDetailRow(icon: Icons.phone_outlined, title: 'Phone Number', value: phone!)],
            if (_isValid(address)) ...[SizedBox(height: 10.h), _buildDetailRow(icon: Icons.home_outlined, title: 'Address', value: address!)],
            SizedBox(height: 14.h),
            Divider(height: 1, color: Colors.grey.shade200),
          ],
          SizedBox(height: 14.h),

          // Travelers breakdown
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.person, size: 16.sp, color: Colors.grey.shade600),
                          SizedBox(width: 4.w),
                          Text(
                            'Adult Travelers',
                            style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        '$adults Person${adults > 1 ? 's' : ''}',
                        style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.child_care_rounded, size: 16.sp, color: Colors.grey.shade600),
                          SizedBox(width: 4.w),
                          Text(
                            'Child Travelers',
                            style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        children > 0 ? '$children Child${children > 1 ? 'ren' : ''}' : 'None',
                        style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 4. Price Breakdown Card
  Widget _buildPriceBreakdownCard({
    required UmrahBookingDetailsResponseDataEntities data,
    required double basePrice,
    required double discount,
    required String discountType,
    required double discountPerPerson,
    required double unitFinalPrice,
    required int adults,
    required int children,
    required int totalTravelers,
    required double totalBasePrice,
    required double totalDiscountSaved,
    required double finalTotalPrice,
  }) {
    return Container(
      decoration: _cardDecoration(),
      padding: EdgeInsets.all(18.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(icon: Icons.receipt_long_rounded, title: 'Price Breakdown'),
          SizedBox(height: 14.h),

          _buildPriceRow(label: 'Base Price Per Person', value: 'BDT ${amountFormatter(basePrice)}'),
          if (discount > 0) ...[
            SizedBox(height: 8.h),
            _buildPriceRow(
              label: 'Discount Per Person',
              value: discountType == 'PERCENTAGE'
                  ? '-${discount.toStringAsFixed(0)}% (BDT ${amountFormatter(discountPerPerson)})'
                  : '-BDT ${amountFormatter(discountPerPerson)}',
              valueColor: Colors.green.shade700,
            ),
            SizedBox(height: 8.h),
            _buildPriceRow(label: 'Net Price Per Person', value: 'BDT ${amountFormatter(unitFinalPrice)}', isBold: true),
          ],

          SizedBox(height: 10.h),
          Divider(height: 1, color: Colors.grey.shade200),
          SizedBox(height: 10.h),

          _buildPriceRow(
            label: 'Adult Travelers ($adults × BDT ${amountFormatter(unitFinalPrice)})',
            value: 'BDT ${amountFormatter(adults * unitFinalPrice)}',
          ),
          if (children > 0) ...[
            SizedBox(height: 8.h),
            _buildPriceRow(
              label: 'Child Travelers ($children × BDT ${amountFormatter(unitFinalPrice)})',
              value: 'BDT ${amountFormatter(children * unitFinalPrice)}',
            ),
          ],
          if (totalDiscountSaved > 0) ...[
            SizedBox(height: 8.h),
            _buildPriceRow(label: 'Total Discount Savings', value: '-BDT ${amountFormatter(totalDiscountSaved)}', valueColor: Colors.green.shade700),
          ],

          SizedBox(height: 14.h),
          Container(
            padding: EdgeInsets.all(14.w),
            decoration: BoxDecoration(
              color: AppColors.seedLightest,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.seedLight),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TOTAL PAYABLE',
                      style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: Colors.grey.shade700),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'All Taxes & Service Included',
                      style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
                    ),
                  ],
                ),
                Text(
                  'BDT ${amountFormatter(finalTotalPrice)}',
                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w900, color: AppColors.seed),
                ),
              ],
            ),
          ),
          SizedBox(height: 14.h),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.seed,
                side: const BorderSide(color: AppColors.seed, width: 1.2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                padding: EdgeInsets.symmetric(vertical: 10.h),
              ),
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.umrahBookingPdfPreview, arguments: data);
              },
              icon: Icon(Icons.picture_as_pdf_outlined, size: 18.sp),
              label: Text(
                'Download E-Ticket (PDF)',
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // DOWNLOAD E-TICKET (PDF) BUTTON
  // -------------------------------------------------------------
  Widget _buildDownloadPdfButton(UmrahBookingDetailsResponseDataEntities data) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.seed,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [BoxShadow(color: AppColors.seed.withValues(alpha: 0.25), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12.r),
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.umrahBookingPdfPreview, arguments: data);
          },
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.download_rounded, color: Colors.white, size: 20.sp),
                SizedBox(width: 8.w),
                Text(
                  'Download E-Ticket (PDF)',
                  style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 0.2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 5. Support Information Card
  Widget _buildSupportInformationCard(BuildContext context) {
    return Container(
      decoration: _cardDecoration(),
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(10.r)),
                child: Icon(Icons.info_outline_rounded, color: Colors.blue.shade700, size: 20.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Important Notice',
                      style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Our dedicated Umrah advisors will contact you shortly to collect passport details and manage hotel & visa logistics.',
                      style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade700, height: 1.3),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: AppColors.seed.withValues(alpha: 0.5)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
              minimumSize: Size(double.infinity, 42.h),
            ),
            icon: Icon(Icons.help_outline_rounded, color: AppColors.seed, size: 18.sp),
            label: Text(
              'Need Assistance? Contact Support',
              style: TextStyle(color: AppColors.seed, fontWeight: FontWeight.w600, fontSize: 13.sp),
            ),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.bookingSupportListPage);
            },
          ),
        ],
      ),
    );
  }

  // Helper widgets
  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16.r),
      border: Border.all(color: Colors.grey.shade200, width: 1),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 3))],
    );
  }

  Widget _buildSectionHeader({required IconData icon, required String title}) {
    return Row(
      children: [
        Icon(icon, size: 18.sp, color: AppColors.seed),
        SizedBox(width: 8.w),
        Text(
          title,
          style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
      ],
    );
  }

  Widget _buildBadge({required IconData icon, required String label}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.sp, color: Colors.grey.shade700),
          SizedBox(width: 5.w),
          Text(
            label,
            style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: Colors.grey.shade800),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({required IconData icon, required String title, required String value}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16.sp, color: Colors.grey.shade500),
        SizedBox(width: 8.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade500),
              ),
              SizedBox(height: 2.h),
              Text(
                value,
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.black87),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPriceRow({required String label, required String value, Color? valueColor, bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13.sp,
            color: isBold ? Colors.black87 : Colors.grey.shade700,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: valueColor ?? (isBold ? Colors.black87 : Colors.grey.shade800),
          ),
        ),
      ],
    );
  }

  Widget _buildShimmerLoading() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          Container(
            height: 140.h,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.r)),
          ),
          SizedBox(height: 16.h),
          Container(
            height: 180.h,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.r)),
          ),
          SizedBox(height: 16.h),
          Container(
            height: 160.h,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.r)),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, color: AppColors.seed, size: 56.sp),
            SizedBox(height: 16.h),
            Text(
              'Failed to Load Details',
              style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            SizedBox(height: 8.h),
            Text(
              message,
              style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
              ),
              onPressed: () {
                if (_bookingId != null) {
                  context.read<UmrahBloc>().add(GetUmrahBookingDetailsEvent(id: _bookingId));
                }
              },
              child: Text(
                'Retry',
                style: TextStyle(color: Colors.white, fontSize: 14.sp, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotFoundState(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 56.sp, color: Colors.grey.shade400),
            SizedBox(height: 14.h),
            Text(
              'Booking Details Not Found',
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            SizedBox(height: 6.h),
            Text(
              'The requested Umrah booking could not be found or has been removed.',
              style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('Go Back', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
