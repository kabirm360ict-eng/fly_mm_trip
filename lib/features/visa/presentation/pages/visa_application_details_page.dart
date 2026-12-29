import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/utilities/amount_formatter.dart';
import '../../../../core/widgets/app_html_view.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../flight_booking_history/presentation/widgets/copy_button.dart';
import '../../domain/entities/visa_application_details_response_entities.dart';
import '../bloc/visa_bloc.dart';
import '../widgets/visa_application_status_chip.dart';

class VisaApplicationDetailsPage extends StatefulWidget {
  final String? id;
  final VisaApplicationDetailsResponseDataEntities? initialData;

  const VisaApplicationDetailsPage({super.key, this.id, this.initialData});

  @override
  State<VisaApplicationDetailsPage> createState() => _VisaApplicationDetailsPageState();
}

class _VisaApplicationDetailsPageState extends State<VisaApplicationDetailsPage> {
  String? _applicationId;
  bool _hasFetched = false;

  @override
  void initState() {
    super.initState();
    _applicationId = widget.id;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasFetched) {
      if (_applicationId == null || _applicationId!.isEmpty) {
        final args = ModalRoute.of(context)?.settings.arguments;
        if (args is String) {
          _applicationId = args;
        } else if (args is Map && args.containsKey('id')) {
          _applicationId = args['id']?.toString();
        } else if (args != null) {
          _applicationId = args.toString();
        }
      }

      if (_applicationId != null && _applicationId!.isNotEmpty) {
        _hasFetched = true;
        context.read<VisaBloc>().add(VisaApplicationDetailsEvent(id: _applicationId!));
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

  String _formatDateTime(DateTime? date) {
    if (date == null) return '';
    try {
      return DateFormat('dd MMM yyyy, hh:mm a').format(date.toLocal());
    } catch (_) {
      return date.toString();
    }
  }

  bool _isValid(dynamic val) {
    if (val == null) return false;
    final str = val.toString().trim();
    if (str.isEmpty) return false;
    final lower = str.toLowerCase();
    return lower != 'null' && lower != 'undefined' && lower != 'n/a' && lower != '--' && lower != '-';
  }

  bool _hasVisaSpecs(VisaApplicationDetailsResponseDataEntities data) {
    return _isValid(data.countryName) ||
        _isValid(data.type) ||
        _isValid(data.maxValidity) ||
        _isValid(data.traveler) ||
        data.fromDate != null ||
        data.toDate != null ||
        _isValid(data.description);
  }

  bool _hasContactInfo(VisaApplicationDetailsResponseDataEntities data) {
    final name = [
      if (_isValid(data.firstName)) data.firstName.toString().trim(),
      if (_isValid(data.lastName)) data.lastName.toString().trim(),
    ].join(' ');
    return _isValid(name) ||
        _isValid(data.username) ||
        _isValid(data.contactEmail) ||
        _isValid(data.email) ||
        _isValid(data.contactNumber) ||
        _isValid(data.whatsappNumber);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VisaBloc, VisaState>(
      buildWhen: (previous, current) =>
          current is VisaApplicationDetailsLoadingState ||
          current is VisaApplicationDetailsSuccessState ||
          current is VisaApplicationDetailsFailureState,
      builder: (context, state) {
        VisaApplicationDetailsResponseDataEntities? currentData;
        if (state is VisaApplicationDetailsSuccessState) {
          currentData = state.visaApplicationDetailsResponseEntities.data;
        } else if (widget.initialData != null) {
          currentData = widget.initialData;
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          appBar: CustomAppBar(
            title: 'Application Details',
            actions: [
              if (currentData != null)
                Padding(
                  padding: EdgeInsets.only(right: 12.w),
                  child: Material(
                    color: AppColors.surface.withValues(alpha: 0.14),
                    shape: CircleBorder(
                      side: BorderSide(color: AppColors.surface.withValues(alpha: 0.24), width: 1.0),
                    ),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.visaApplicationPdfPreview, arguments: currentData);
                      },
                      child: SizedBox(
                        width: 36.w,
                        height: 36.w,
                        child: Icon(Icons.picture_as_pdf_outlined, color: AppColors.surface, size: 18.sp),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          body: SafeArea(
            child: Builder(
              builder: (context) {
                if (state is VisaApplicationDetailsLoadingState) {
                  return _buildShimmerLoading();
                } else if (state is VisaApplicationDetailsFailureState) {
                  return _buildErrorState(context, state.message);
                } else if (state is VisaApplicationDetailsSuccessState) {
                  final data = state.visaApplicationDetailsResponseEntities.data;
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

  Widget _buildContent(VisaApplicationDetailsResponseDataEntities data) {
    final double visaFee = double.tryParse(data.visaFee?.toString() ?? '0') ?? 0.0;
    final double processingFee = double.tryParse(data.processingFee?.toString() ?? '0') ?? 0.0;
    final double payable = double.tryParse(data.payable?.toString() ?? '${visaFee + processingFee}') ?? (visaFee + processingFee);

    final rawBookingRef = data.bookingRef?.toString().trim();
    final bool hasValidBookingRef =
        rawBookingRef != null && rawBookingRef.isNotEmpty && rawBookingRef.toLowerCase() != 'null' && rawBookingRef.toLowerCase() != 'undefined';
    final bookingRefStr = hasValidBookingRef ? rawBookingRef : null;

    final rawAppId = data.id?.toString().trim() ?? '';
    final bool hasValidAppId = rawAppId.isNotEmpty && rawAppId.toLowerCase() != 'null' && rawAppId.toLowerCase() != 'undefined';

    final displayRef = hasValidBookingRef ? bookingRefStr! : (hasValidAppId ? '#$rawAppId' : '');

    return RefreshIndicator(
      color: AppColors.seed,
      onRefresh: () async {
        if (_applicationId != null && _applicationId!.isNotEmpty) {
          context.read<VisaBloc>().add(VisaApplicationDetailsEvent(id: _applicationId!));
        }
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 40.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Hero Card: Country, Visa Type, Status & Ref
            _buildHeroCard(data, displayRef, bookingRefStr, payable),

            SizedBox(height: 16.h),

            // 2. Price Calculation Card
            _buildPricingCard(visaFee, processingFee, payable, data),

            // 3. Application Tracking Timeline (Show only if trackingData exists from API)
            if (data.trackingData != null && data.trackingData!.isNotEmpty) ...[
              SizedBox(height: 16.h),
              _buildTrackingTimelineCard(data.trackingData!),
            ],

            // 4. Visa Specification Card (Show only if specifications exist from API)
            if (_hasVisaSpecs(data)) ...[SizedBox(height: 16.h), _buildVisaSpecificationsCard(data)],

            // 5. Contact Information Card (Show only if contact details exist from API)
            if (_hasContactInfo(data)) ...[SizedBox(height: 16.h), _buildContactInfoCard(data)],

            // 6. Travelers Details Card (Show only if travelers exist from API)
            if (data.travelerData != null && data.travelerData!.isNotEmpty) ...[SizedBox(height: 16.h), _buildTravelersListCard(data.travelerData!)],

            // 7. Need Help / Customer Support Card
            SizedBox(height: 16.h),
            _buildSupportCard(context),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // 1. HERO CARD
  // -------------------------------------------------------------
  Widget _buildHeroCard(VisaApplicationDetailsResponseDataEntities data, String displayRef, String? rawRef, double payable) {
    final country = data.countryName?.toString().trim();
    final countryDisplay = _isValid(country) ? country! : 'Visa Application';
    final visaType = _isValid(data.type) ? data.type.toString().trim() : 'Visa';
    final validity = _isValid(data.maxValidity) ? data.maxValidity.toString().trim() : '';
    final countryIso = _isValid(data.countryIso) ? data.countryIso.toString().trim() : '';

    // Check latest tracking status
    String latestStatus = 'Pending';
    if (data.trackingData != null && data.trackingData!.isNotEmpty) {
      final s = data.trackingData!.last.status?.toString();
      if (_isValid(s)) latestStatus = s!.trim();
    }

    return Container(
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.75)),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 42.w,
                height: 42.w,
                decoration: BoxDecoration(
                  color: AppColors.seedLightest,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Center(
                  child: HugeIcon(icon: HugeIcons.strokeRoundedPassport, color: AppColors.seed, size: 22.sp),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            countryDisplay,
                            style: GoogleFonts.montserrat(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (countryIso.isNotEmpty) ...[
                          SizedBox(width: 6.w),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                            decoration: BoxDecoration(
                              color: AppColors.borderLight,
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              countryIso.toUpperCase(),
                              style: GoogleFonts.montserrat(
                                fontSize: 9.5.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      validity.isNotEmpty ? '$visaType • $validity' : visaType,
                      style: GoogleFonts.montserrat(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              VisaApplicationStatusChip(status: latestStatus),
            ],
          ),

          if (displayRef.isNotEmpty || _formatDate(data.applicationDate).isNotEmpty) ...[
            Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h),
              child: Divider(height: 1, thickness: 1, color: AppColors.borderLight),
            ),
            Row(
              children: [
                if (displayRef.isNotEmpty)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'APPLICATION REF',
                          style: GoogleFonts.montserrat(
                            fontSize: 9.5.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                            letterSpacing: 0.5,
                          ),
                        ),
                        SizedBox(height: 3.h),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                displayRef,
                                style: GoogleFonts.montserrat(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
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
                if (_formatDate(data.applicationDate).isNotEmpty)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: displayRef.isNotEmpty ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                      children: [
                        Text(
                          'APPLIED ON',
                          style: GoogleFonts.montserrat(
                            fontSize: 9.5.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                            letterSpacing: 0.5,
                          ),
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          _formatDate(data.applicationDate),
                          style: GoogleFonts.montserrat(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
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

  // -------------------------------------------------------------
  // 2. TRACKING TIMELINE CARD
  // -------------------------------------------------------------
  Widget _buildTrackingTimelineCard(List<TrackingDataEntities>? trackingList) {
    if (trackingList == null || trackingList.isEmpty) return const SizedBox.shrink();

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
              HugeIcon(icon: HugeIcons.strokeRoundedRoute01, color: AppColors.seed, size: 20.sp),
              SizedBox(width: 10.w),
              Text(
                'Application Status & Tracking',
                style: GoogleFonts.montserrat(fontSize: 15.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: trackingList.length,
            itemBuilder: (context, index) {
              final isLast = index == trackingList.length - 1;
              final item = trackingList[index];
              return _buildTimelineStep(
                title: _isValid(item.status) ? item.status.toString().trim() : 'Update',
                description: _isValid(item.details) ? item.details.toString().trim() : '',
                dateTime: item.createdDate,
                isLast: isLast,
                isCompleted: true,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineStep({
    required String title,
    required String description,
    required DateTime? dateTime,
    required bool isLast,
    required bool isCompleted,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Indicator column
          Column(
            children: [
              Container(
                width: 22.w,
                height: 22.w,
                decoration: BoxDecoration(
                  color: isCompleted ? AppColors.seed : Colors.grey.shade300,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [BoxShadow(color: (isCompleted ? AppColors.seed : Colors.grey).withValues(alpha: 0.3), blurRadius: 6)],
                ),
                child: const Icon(Icons.check, size: 12, color: Colors.white),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2.w,
                    margin: EdgeInsets.symmetric(vertical: 4.h),
                    color: isCompleted ? AppColors.seed.withValues(alpha: 0.5) : Colors.grey.shade300,
                  ),
                ),
            ],
          ),
          SizedBox(width: 14.w),
          // Content column
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
                        ),
                      ),
                      if (dateTime != null)
                        Text(
                          _formatDateTime(dateTime),
                          style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade500),
                        ),
                    ],
                  ),
                  if (description.isNotEmpty) ...[
                    SizedBox(height: 4.h),
                    Text(
                      description,
                      style: TextStyle(fontSize: 12.5.sp, color: const Color(0xFF64748B), height: 1.35),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // 3. VISA SPECIFICATIONS CARD
  // -------------------------------------------------------------
  Widget _buildVisaSpecificationsCard(VisaApplicationDetailsResponseDataEntities data) {
    final country = data.countryName?.toString().trim();
    final visaType = data.type?.toString().trim();
    final validity = data.maxValidity?.toString().trim();
    final travelers = data.traveler?.toString().trim();
    final travelDates = (data.fromDate != null || data.toDate != null)
        ? '${data.fromDate?.toString() ?? ''} - ${data.toDate?.toString() ?? ''}'.trim()
        : '';
    final description = data.description?.toString().trim();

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
              HugeIcon(icon: HugeIcons.strokeRoundedDocumentAttachment, color: AppColors.seed, size: 20.sp),
              SizedBox(width: 10.w),
              Text(
                'Visa Details',
                style: GoogleFonts.montserrat(fontSize: 15.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          if (country != null && country.isNotEmpty) _buildInfoRow('Country', country),
          if (visaType != null && visaType.isNotEmpty) _buildInfoRow('Visa Category / Type', visaType),
          if (validity != null && validity.isNotEmpty) _buildInfoRow('Max Validity', validity),
          if (travelers != null && travelers.isNotEmpty) _buildInfoRow('Total Travelers', '$travelers Person(s)'),
          if (travelDates.isNotEmpty && travelDates != '-') _buildInfoRow('Planned Travel Dates', travelDates),
          if (description != null && description.isNotEmpty) ...[
            SizedBox(height: 10.h),
            Text(
              'Note / Requirements:',
              style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 6.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: AppHtmlView(
                data: description,
                fontSize: 12.sp,
                textColor: const Color(0xFF334155),
                customStyles: {
                  "body": Style(
                    margin: Margins.zero,
                    padding: HtmlPaddings.zero,
                    fontSize: FontSize(12.sp),
                    color: const Color(0xFF334155),
                    lineHeight: LineHeight.number(1.5),
                  ),
                  "h1": Style(
                    fontSize: FontSize(14.sp),
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                    margin: Margins.only(top: 4.h, bottom: 4.h),
                  ),
                  "h2": Style(
                    fontSize: FontSize(13.sp),
                    fontWeight: FontWeight.w700,
                    color: AppColors.seed,
                    margin: Margins.only(top: 8.h, bottom: 4.h),
                  ),
                  "h3": Style(
                    fontSize: FontSize(12.5.sp),
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E293B),
                    margin: Margins.only(top: 6.h, bottom: 4.h),
                  ),
                  "p": Style(
                    margin: Margins.only(bottom: 6.h),
                    padding: HtmlPaddings.zero,
                    lineHeight: LineHeight.number(1.5),
                  ),
                  "li": Style(
                    margin: Margins.only(bottom: 4.h),
                    padding: HtmlPaddings.zero,
                    lineHeight: LineHeight.number(1.5),
                  ),
                  "ol": Style(
                    margin: Margins.only(left: 4.w, bottom: 6.h),
                  ),
                  "ul": Style(
                    margin: Margins.only(left: 4.w, bottom: 6.h),
                  ),
                  "strong": Style(fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
                  "hr": Style(margin: Margins.symmetric(vertical: 8.h)),
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // 4. PRICING & PAYMENT BREAKDOWN CARD
  // -------------------------------------------------------------
  Widget _buildPricingCard(double rawVisaFee, double rawProcessingFee, double payable, VisaApplicationDetailsResponseDataEntities data) {
    final int travelerListCount = data.travelerData?.length ?? 0;
    final int totalTravelers = travelerListCount > 0
        ? travelerListCount
        : ((int.tryParse(data.traveler?.toString() ?? '1') ?? 1) > 0 ? (int.tryParse(data.traveler?.toString() ?? '1') ?? 1) : 1);

    final double rawSum = rawVisaFee + rawProcessingFee;
    final bool apiIsPerPerson =
        totalTravelers > 1 && payable > 0 && ((rawSum * totalTravelers) - payable).abs() < (rawSum - payable).abs();

    final double totalVisaFee = apiIsPerPerson ? (rawVisaFee * totalTravelers) : rawVisaFee;
    final double totalProcessingFee = apiIsPerPerson ? (rawProcessingFee * totalTravelers) : rawProcessingFee;
    final double unitVisaFee = apiIsPerPerson ? rawVisaFee : (totalTravelers > 0 ? (rawVisaFee / totalTravelers) : rawVisaFee);
    final double unitProcessingFee =
        apiIsPerPerson ? rawProcessingFee : (totalTravelers > 0 ? (rawProcessingFee / totalTravelers) : rawProcessingFee);
    final double grandTotal = payable > 0 ? payable : (totalVisaFee + totalProcessingFee);
    final double perTravelerTotal = totalTravelers > 0 ? (grandTotal / totalTravelers) : grandTotal;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.75)),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Price Calculation',
            style: GoogleFonts.montserrat(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.heroDarkStart,
              letterSpacing: -0.2,
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: Divider(color: AppColors.borderLight, height: 1),
          ),

          // Total Travelers pill row
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
            decoration: BoxDecoration(
              color: AppColors.scaffoldBg,
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.person_outline_rounded, size: 15.sp, color: AppColors.textSecondary),
                    SizedBox(width: 7.w),
                    Text(
                      'Total Travelers',
                      style: GoogleFonts.montserrat(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                Text(
                  '$totalTravelers Pax',
                  style: GoogleFonts.montserrat(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.heroDarkStart,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),

          // Visa Fee breakdown (only shown when > 0)
          if (totalVisaFee > 0) ...[
            _buildBreakdownPriceRow(
              label: 'Visa Fee',
              amount: 'BDT ${amountFormatter(totalVisaFee)}',
              subLabel: '$totalTravelers × BDT ${amountFormatter(unitVisaFee)}',
            ),
            if (totalProcessingFee > 0) SizedBox(height: 10.h),
          ],

          // Processing Fee breakdown (only shown when > 0)
          if (totalProcessingFee > 0)
            _buildBreakdownPriceRow(
              label: 'Processing Fee',
              amount: 'BDT ${amountFormatter(totalProcessingFee)}',
              subLabel: '$totalTravelers × BDT ${amountFormatter(unitProcessingFee)}',
            ),

          if (totalVisaFee > 0 || totalProcessingFee > 0) ...[
            Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h),
              child: Divider(color: AppColors.borderLight, height: 1),
            ),

            // Subtotal (only shown when line items are present)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Subtotal',
                  style: GoogleFonts.montserrat(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  'BDT ${amountFormatter(grandTotal)}',
                  style: GoogleFonts.montserrat(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: 12.h),

          // Highlighted Total Amount Banner (Deep Navy to avoid stacked red blocks)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.heroDarkStart, AppColors.heroDarkEnd],
              ),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TOTAL AMOUNT',
                  style: GoogleFonts.montserrat(
                    fontSize: 9.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.surface.withValues(alpha: 0.88),
                    letterSpacing: 0.7,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'BDT ${amountFormatter(grandTotal)}',
                  style: GoogleFonts.montserrat(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.surface,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),

          // Per Traveler caption
          Center(
            child: Text(
              'BDT ${amountFormatter(perTravelerTotal)} PER TRAVELER',
              style: GoogleFonts.montserrat(
                fontSize: 9.5.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
                letterSpacing: 0.6,
              ),
            ),
          ),
          SizedBox(height: 14.h),

          SizedBox(
            width: double.infinity,
            height: 46.h,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                foregroundColor: AppColors.surface,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              ),
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.visaApplicationPdfPreview, arguments: data);
              },
              icon: Icon(Icons.download_rounded, size: 18.sp),
              label: Text(
                'Download PDF Summary',
                style: GoogleFonts.montserrat(fontSize: 13.sp, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownPriceRow({required String label, required String amount, String? subLabel}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.montserrat(
            fontSize: 12.sp,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              amount,
              style: GoogleFonts.montserrat(
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            if (subLabel != null && subLabel.isNotEmpty) ...[
              SizedBox(height: 1.5.h),
              Text(
                subLabel,
                style: GoogleFonts.montserrat(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary.withValues(alpha: 0.85),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  // -------------------------------------------------------------
  // DOWNLOAD PDF SUMMARY BUTTON
  // -------------------------------------------------------------
  // Widget _buildDownloadPdfButton(VisaApplicationDetailsResponseDataEntities data) {
  //   return Container(
  //     width: double.infinity,
  //     decoration: BoxDecoration(
  //       color: AppColors.seed,
  //       borderRadius: BorderRadius.circular(12.r),
  //       boxShadow: [BoxShadow(color: AppColors.seed.withValues(alpha: 0.25), blurRadius: 8, offset: const Offset(0, 3))],
  //     ),
  //     child: Material(
  //       color: Colors.transparent,
  //       child: InkWell(
  //         borderRadius: BorderRadius.circular(12.r),
  //         onTap: () {
  //           Navigator.pushNamed(context, AppRoutes.visaApplicationPdfPreview, arguments: data);
  //         },
  //         child: Padding(
  //           padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
  //           child: Row(
  //             mainAxisAlignment: MainAxisAlignment.center,
  //             children: [
  //               Icon(Icons.download_rounded, color: Colors.white, size: 20.sp),
  //               SizedBox(width: 8.w),
  //               Text(
  //                 'Download PDF Summary',
  //                 style: GoogleFonts.montserrat(fontSize: 13.5.sp, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 0.2),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  // -------------------------------------------------------------
  // 5. CONTACT INFORMATION CARD
  // -------------------------------------------------------------
  Widget _buildContactInfoCard(VisaApplicationDetailsResponseDataEntities data) {
    final nameParts = [if (_isValid(data.firstName)) data.firstName.toString().trim(), if (_isValid(data.lastName)) data.lastName.toString().trim()];
    final name = nameParts.join(' ');
    final displayName = _isValid(name) ? name : (_isValid(data.username) ? data.username.toString().trim() : '');

    final email = _isValid(data.contactEmail) ? data.contactEmail.toString().trim() : (_isValid(data.email) ? data.email.toString().trim() : '');
    final phone = _isValid(data.contactNumber) ? data.contactNumber.toString().trim() : '';
    final whatsapp = _isValid(data.whatsappNumber) ? data.whatsappNumber.toString().trim() : '';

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
              HugeIcon(icon: HugeIcons.strokeRoundedUserCheck01, color: AppColors.seed, size: 20.sp),
              SizedBox(width: 10.w),
              Text(
                'Contact Information',
                style: GoogleFonts.montserrat(fontSize: 15.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          if (_isValid(displayName)) _buildInfoRow('Contact Person', displayName),
          if (_isValid(email)) _buildInfoRow('Email Address', email),
          if (_isValid(phone)) _buildInfoRow('Phone Number', phone),
          if (_isValid(whatsapp)) _buildInfoRow('WhatsApp Number', whatsapp),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // 6. TRAVELERS LIST CARD
  // -------------------------------------------------------------
  Widget _buildTravelersListCard(List<TravelerDataEntities> travelers) {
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
              HugeIcon(icon: HugeIcons.strokeRoundedUserGroup, color: AppColors.seed, size: 20.sp),
              SizedBox(width: 10.w),
              Text(
                'Travelers (${travelers.length})',
                style: GoogleFonts.montserrat(fontSize: 15.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: travelers.length,
            separatorBuilder: (context, index) => Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h),
              child: Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
            ),
            itemBuilder: (context, index) {
              final traveler = travelers[index];
              return _buildTravelerTile(traveler, index + 1);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTravelerTile(TravelerDataEntities traveler, int index) {
    final nameParts = [
      if (_isValid(traveler.title)) traveler.title.toString().trim(),
      if (_isValid(traveler.firstName)) traveler.firstName.toString().trim(),
      if (_isValid(traveler.lastName)) traveler.lastName.toString().trim(),
    ];
    final fullName = nameParts.join(' ');
    final displayName = fullName.isNotEmpty ? fullName : 'Traveler $index';

    final dobStr = _formatDate(traveler.dateOfBirth);
    final passportExpiryStr = _formatDate(traveler.passportExpiryDate);

    final req = traveler.requiredFields;
    final hasPassportDoc = req?.passport != null && _isValid(req!.passport);
    final hasNidDoc = req?.nid != null && _isValid(req!.nid);
    final hasBirthCert = req?.birthCertificate != null && _isValid(req!.birthCertificate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 12.r,
                  backgroundColor: AppColors.seed.withValues(alpha: 0.12),
                  child: Text(
                    '$index',
                    style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: AppColors.seed),
                  ),
                ),
                SizedBox(width: 8.w),
                Text(
                  displayName,
                  style: GoogleFonts.montserrat(fontSize: 13.5.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
                ),
              ],
            ),
            if (_isValid(traveler.type))
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8.r)),
                child: Text(
                  traveler.type.toString().trim().toUpperCase(),
                  style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
                ),
              ),
          ],
        ),

        SizedBox(height: 8.h),

        // Dynamic Grid details
        Builder(
          builder: (context) {
            final List<Widget> miniDetails = [];
            final passportNo = traveler.passportNumber?.toString().trim();
            if (_isValid(passportNo)) {
              miniDetails.add(_buildMiniDetail('Passport No', passportNo!));
            }
            if (passportExpiryStr.isNotEmpty) {
              miniDetails.add(_buildMiniDetail('Passport Expiry', passportExpiryStr));
            }
            if (dobStr.isNotEmpty) {
              miniDetails.add(_buildMiniDetail('Date of Birth', dobStr));
            }
            final cityParts = [
              if (_isValid(traveler.city)) traveler.city.toString().trim(),
              if (_isValid(traveler.countryName)) traveler.countryName.toString().trim(),
            ];
            if (cityParts.isNotEmpty) {
              miniDetails.add(_buildMiniDetail('City / Country', cityParts.join(', ')));
            }

            if (miniDetails.isEmpty) return const SizedBox.shrink();

            final List<Widget> rows = [];
            for (var i = 0; i < miniDetails.length; i += 2) {
              final first = miniDetails[i];
              final hasSecond = i + 1 < miniDetails.length;
              rows.add(
                Row(
                  children: [
                    Expanded(child: first),
                    if (hasSecond) Expanded(child: miniDetails[i + 1]) else const Expanded(child: SizedBox()),
                  ],
                ),
              );
              if (i + 2 < miniDetails.length) {
                rows.add(SizedBox(height: 6.h));
              }
            }

            return Column(children: rows);
          },
        ),

        // Documents Attached Badges
        if (hasPassportDoc || hasNidDoc || hasBirthCert) ...[
          SizedBox(height: 10.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 6.h,
            children: [
              if (hasPassportDoc) _buildDocumentBadge(label: 'Passport Copy Attached', icon: Icons.check_circle_outline_rounded),
              if (hasNidDoc) _buildDocumentBadge(label: 'NID Attached', icon: Icons.check_circle_outline_rounded),
              if (hasBirthCert) _buildDocumentBadge(label: 'Birth Certificate Attached', icon: Icons.check_circle_outline_rounded),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildDocumentBadge({required String label, required IconData icon}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: AppColors.seed.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6.r),
        border: Border.all(color: AppColors.seed.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.sp, color: AppColors.seed),
          SizedBox(width: 4.w),
          Text(
            label,
            style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.w600, color: AppColors.seed),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniDetail(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 10.5.sp, color: Colors.grey.shade500),
        ),
        SizedBox(height: 2.h),
        Text(
          value,
          style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: const Color(0xFF334155)),
        ),
      ],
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
            decoration: BoxDecoration(color: const Color(0xFF2684FF).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12.r)),
            child: Icon(Icons.support_agent_rounded, color: const Color(0xFF2684FF), size: 24.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Need assistance with your visa?',
                  style: GoogleFonts.montserrat(fontSize: 13.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Our visa support specialists are here to help.',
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
              foregroundColor: const Color(0xFF2684FF),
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
                if (_applicationId != null && _applicationId!.isNotEmpty) {
                  context.read<VisaBloc>().add(VisaApplicationDetailsEvent(id: _applicationId!));
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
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
              'Application Not Found',
              style: GoogleFonts.montserrat(fontSize: 16.sp, fontWeight: FontWeight.w700, color: Colors.black87),
            ),
            SizedBox(height: 6.h),
            Text(
              'The requested visa application details could not be found.',
              style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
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
