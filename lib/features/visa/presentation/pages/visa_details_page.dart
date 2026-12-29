import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:fly_mm_trip/core/constant/app_urls.dart';
import 'package:fly_mm_trip/core/utilities/amount_formatter.dart';
import 'package:fly_mm_trip/core/widgets/custom_app_bar.dart';
import 'package:fly_mm_trip/features/visa/domain/entities/single_visa_response_entities.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/custom_bottom_booking_bar.dart';
import '../../../../core/widgets/navigation_service.dart';
import '../../../auth/presentation/pages/sign_in_page.dart';
import '../bloc/visa_bloc.dart';
import 'passenger_details_page.dart';

class VisaDetailsPageArgs {
  final String visaId;
  final String countryName;
  final int adultsCount;
  final int childrenCount;
  final int infantsCount;

  VisaDetailsPageArgs({required this.visaId, required this.countryName, this.adultsCount = 1, this.childrenCount = 0, this.infantsCount = 0});
}

class VisaDetailsPage extends StatefulWidget {
  final VisaDetailsPageArgs args;

  const VisaDetailsPage({super.key, required this.args});

  @override
  State<VisaDetailsPage> createState() => _VisaDetailsPageState();
}

class _VisaDetailsPageState extends State<VisaDetailsPage> {
  @override
  void initState() {
    super.initState();
    context.read<VisaBloc>().add(GetSingleVisaEvent(id: widget.args.visaId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: CustomAppBar(title: "Visa Details"),
      body: BlocBuilder<VisaBloc, VisaState>(
        buildWhen: (previous, current) {
          return current is SingleVisaLoadingState || current is SingleVisaFailureState || current is SingleVisaSuccessState;
        },
        builder: (context, state) {
          if (state is SingleVisaLoadingState) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is SingleVisaFailureState) {
            return Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 48.sp, color: Colors.red.shade400),
                    SizedBox(height: 12.h),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.red.shade700, fontSize: 14.sp),
                    ),
                    SizedBox(height: 16.h),
                    ElevatedButton(
                      onPressed: () => context.read<VisaBloc>().add(GetSingleVisaEvent(id: widget.args.visaId)),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.seed),
                      child: const Text("Retry", style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            );
          } else if (state is SingleVisaSuccessState) {
            final visa = state.singleVisaResponseEntities.data;
            if (visa == null) {
              return const Center(child: Text("Visa details not found."));
            }

            return _buildContent(visa);
          }
          return const SizedBox.shrink();
        },
      ),
      bottomNavigationBar: BlocBuilder<VisaBloc, VisaState>(
        builder: (context, state) {
          if (state is SingleVisaSuccessState && state.singleVisaResponseEntities.data != null) {
            final visa = state.singleVisaResponseEntities.data!;
            final int totalTravelers = _totalTravelers;
            final double visaFee = double.tryParse(visa.visaFee?.toString() ?? '0') ?? 0;
            final double processingFee = double.tryParse(visa.processingFee?.toString() ?? '0') ?? 0;
            final double grandTotal = (visaFee + processingFee) * totalTravelers;

            return CustomBottomBookingBar(
              title: "Total ($totalTravelers Pax)",
              price: "BDT ${amountFormatter(grandTotal)}",
              buttonText: "Add Passenger",
              onButtonPressed: () {
                final String targetCountry = (widget.args.countryName.isNotEmpty && widget.args.countryName != "All Country")
                    ? widget.args.countryName
                    : (visa.countryName?.toString() ?? 'Selected Country');

                final targetArgs = PassengerDetailsPageArgs(
                  visaId: widget.args.visaId,
                  countryName: targetCountry,
                  adultsCount: widget.args.adultsCount,
                  childrenCount: widget.args.childrenCount,
                  infantsCount: widget.args.infantsCount,
                );

                if (!AuthService.isLoggedIn) {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.signIn,
                    arguments: SignInPageArgs(targetRoute: AppRoutes.passengerDetailsPage, targetArguments: targetArgs),
                  );
                  return;
                }

                Navigator.pushNamed(context, AppRoutes.passengerDetailsPage, arguments: targetArgs);
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  bool _isValid(dynamic val) {
    if (val == null) return false;
    final str = val.toString().trim();
    if (str.isEmpty) return false;
    final lower = str.toLowerCase();
    return lower != 'null' && lower != 'undefined' && lower != 'n/a' && lower != '--' && lower != '-';
  }

  bool _hasHighlights(SingleVisaListResponseDataEntities visa) {
    return _isValid(visa.maxValidity) || _isValid(visa.stayValidity) || _isValid(visa.processingType) || _isValid(visa.type);
  }

  int get _totalTravelers {
    final sum = widget.args.adultsCount + widget.args.childrenCount + widget.args.infantsCount;
    return sum > 0 ? sum : 1;
  }

  Widget _buildContent(SingleVisaListResponseDataEntities visa) {
    final double visaFee = double.tryParse(visa.visaFee?.toString() ?? '0') ?? 0;
    final double processingFee = double.tryParse(visa.processingFee?.toString() ?? '0') ?? 0;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeroHeader(visa),
          if (_hasHighlights(visa)) ...[SizedBox(height: 16.h), _buildHighlightsGrid(visa)],
          SizedBox(height: 16.h),
          _buildPriceBreakdownCard(visaFee, processingFee, _totalTravelers),
          SizedBox(height: 16.h),
          _buildDisclaimerBanner(),
          if (_isValid(visa.description)) ...[
            SizedBox(height: 16.h),
            _buildExpandableSection(
              title: "Embassy & Submission Guidelines",
              icon: Icons.account_balance_outlined,
              content: visa.description,
              initiallyExpanded: true,
            ),
          ],
          if (_isValid(visa.documentsDetails)) ...[
            SizedBox(height: 12.h),
            _buildExpandableSection(
              title: "Document Requirements",
              icon: Icons.fact_check_outlined,
              content: visa.documentsDetails,
              initiallyExpanded: false,
            ),
          ],
          SizedBox(height: 32.h),
        ],
      ),
    );
  }

  Widget _buildHeroHeader(SingleVisaListResponseDataEntities visa) {
    final rawFile = visa.file?.toString().trim() ?? '';
    final String imageUrl;
    if (rawFile.isEmpty) {
      imageUrl = '';
    } else if (rawFile.startsWith('http://') || rawFile.startsWith('https://')) {
      imageUrl = rawFile;
    } else {
      final base = AppUrls.imageBaseUrl.endsWith('/') ? AppUrls.imageBaseUrl.substring(0, AppUrls.imageBaseUrl.length - 1) : AppUrls.imageBaseUrl;
      final path = rawFile.startsWith('/') ? rawFile.substring(1) : rawFile;
      imageUrl = '$base/$path';
    }

    final String displayCountry = (widget.args.countryName.isNotEmpty && widget.args.countryName != "All Country")
        ? widget.args.countryName
        : (visa.countryName?.toString() ?? 'Selected Country');

    final String iso = visa.iso?.toString().toLowerCase().trim() ?? '';
    final String flagUrl = iso.isNotEmpty ? "https://flagcdn.com/w80/$iso.png" : "";

    return Container(
      height: 190.h,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background Image or Gradient
            if (imageUrl.isNotEmpty)
              CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(color: AppColors.seed.withValues(alpha: 0.1)),
                errorWidget: (context, url, error) => _buildHeaderGradient(),
              )
            else
              _buildHeaderGradient(),

            // Gradient Overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black.withValues(alpha: 0.35), Colors.black.withValues(alpha: 0.8)],
                  stops: const [0.1, 0.95],
                ),
              ),
            ),

            // Content
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top Row: Country Badge & Visa Type Tag
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (flagUrl.isNotEmpty) ...[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(3.r),
                                child: CachedNetworkImage(
                                  imageUrl: flagUrl,
                                  width: 20.w,
                                  height: 14.h,
                                  fit: BoxFit.cover,
                                  errorWidget: (context, url, error) => const SizedBox.shrink(),
                                ),
                              ),
                              SizedBox(width: 6.w),
                            ],
                            Text(
                              displayCountry.toUpperCase(),
                              style: TextStyle(color: Colors.white, fontSize: 11.sp, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                        decoration: BoxDecoration(
                          color: AppColors.seed,
                          borderRadius: BorderRadius.circular(20.r),
                          boxShadow: [BoxShadow(color: AppColors.seed.withValues(alpha: 0.4), blurRadius: 6)],
                        ),
                        child: Text(
                          _isValid(visa.type) ? visa.type.toString() : 'Visa',
                          style: TextStyle(color: Colors.white, fontSize: 11.sp, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),

                  // Bottom: Title & Trust Badge
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${_isValid(visa.maxValidity) ? '${visa.maxValidity} Days ' : ''}${_isValid(visa.type) ? visa.type : 'Visa'} Application",
                        style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w800, color: Colors.white, height: 1.2, letterSpacing: -0.2),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 6.h),
                      Row(
                        children: [
                          Icon(Icons.verified, color: Colors.greenAccent, size: 14.sp),
                          SizedBox(width: 6.w),
                          Expanded(
                            child: Text(
                              "Embassy Verified${_isValid(visa.processingType) ? ' • ${visa.processingType} Processing' : ''}",
                              style: TextStyle(fontSize: 11.5.sp, color: Colors.white.withValues(alpha: 0.9), fontWeight: FontWeight.w500),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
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

  Widget _buildHeaderGradient() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.seed, AppColors.seed.withValues(alpha: 0.75)],
        ),
      ),
    );
  }

  Widget _buildHighlightsGrid(SingleVisaListResponseDataEntities visa) {
    final List<Widget> items = [];
    final maxValidity = visa.maxValidity?.toString().trim();
    if (_isValid(maxValidity)) {
      items.add(
        _buildHighlightCard(icon: HugeIcons.strokeRoundedCalendar03, label: "Max Validity", value: "$maxValidity Days", iconColor: AppColors.seed),
      );
    }
    final stayValidity = visa.stayValidity?.toString().trim();
    if (_isValid(stayValidity)) {
      items.add(
        _buildHighlightCard(icon: HugeIcons.strokeRoundedClock01, label: "Max Stay", value: "$stayValidity Days", iconColor: const Color(0xFFE67E22)),
      );
    }
    final processingType = visa.processingType?.toString().trim();
    if (_isValid(processingType)) {
      items.add(
        _buildHighlightCard(icon: HugeIcons.strokeRoundedHourglass, label: "Processing", value: processingType!, iconColor: const Color(0xFF27AE60)),
      );
    }
    final category = visa.type?.toString().trim();
    if (_isValid(category)) {
      items.add(_buildHighlightCard(icon: HugeIcons.strokeRoundedPassport, label: "Category", value: category!, iconColor: const Color(0xFF8E44AD)));
    }

    if (items.isEmpty) return const SizedBox.shrink();

    final List<Widget> rows = [];
    for (var i = 0; i < items.length; i += 2) {
      final first = items[i];
      final hasSecond = i + 1 < items.length;
      rows.add(
        Row(
          children: [
            Expanded(child: first),
            SizedBox(width: 12.w),
            if (hasSecond) Expanded(child: items[i + 1]) else const Expanded(child: SizedBox()),
          ],
        ),
      );
      if (i + 2 < items.length) {
        rows.add(SizedBox(height: 12.h));
      }
    }

    return Column(children: rows);
  }

  Widget _buildHighlightCard({required dynamic icon, required String label, required String value, required Color iconColor}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10.r)),
            child: HugeIcon(icon: icon, color: iconColor, size: 20.sp),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 2.h),
                Text(
                  value,
                  style: TextStyle(fontSize: 13.sp, color: Colors.black87, fontWeight: FontWeight.bold),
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

  Widget _buildPriceBreakdownCard(double unitVisaFee, double unitProcessingFee, int totalTravelers) {
    final double totalVisaFee = unitVisaFee * totalTravelers;
    final double totalProcessingFee = unitProcessingFee * totalTravelers;
    final double perTravelerTotal = unitVisaFee + unitProcessingFee;
    final double grandTotal = totalVisaFee + totalProcessingFee;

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

          // Visa Fee breakdown
          _buildPriceRow(
            label: 'Visa Fee',
            amount: 'BDT ${amountFormatter(totalVisaFee)}',
            subLabel: '$totalTravelers × BDT ${amountFormatter(unitVisaFee)}',
          ),
          SizedBox(height: 10.h),

          // Processing Fee breakdown
          _buildPriceRow(
            label: 'Processing Fee',
            amount: 'BDT ${amountFormatter(totalProcessingFee)}',
            subLabel: '$totalTravelers × BDT ${amountFormatter(unitProcessingFee)}',
          ),

          Padding(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: Divider(color: AppColors.borderLight, height: 1),
          ),

          // Subtotal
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
          SizedBox(height: 12.h),

          // Highlighted Total Amount Banner
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.seed, Color(0xFFD61F2C)],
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
        ],
      ),
    );
  }

  Widget _buildPriceRow({required String label, required String amount, String? subLabel}) {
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

  Widget _buildDisclaimerBanner() {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: const Color(0xFFD97706), size: 18.sp),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              "Visa issuance authority and processing times are strictly reserved by the embassy upon document submission.",
              style: TextStyle(fontSize: 11.5.sp, color: const Color(0xFF92400E), height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandableSection({required String title, required IconData icon, required dynamic content, bool initiallyExpanded = false}) {
    if (content == null || content.toString().trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          tilePadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
          childrenPadding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 16.h),
          leading: Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10.r)),
            child: Icon(icon, color: AppColors.seed, size: 20.sp),
          ),
          title: Text(
            title,
            style: TextStyle(fontSize: 14.5.sp, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          children: [
            Divider(color: Colors.grey.shade100, height: 1),
            SizedBox(height: 10.h),
            Html(
              data: content.toString().replaceAll('&nbsp;', ' ').replaceAll(RegExp(r'<p[^>]*>(?:\s|<br[^>]*>|<span[^>]*>\s*</span>)*</p>'), ''),
              style: {
                "body": Style(
                  fontSize: FontSize(13.sp),
                  color: Colors.black87,
                  lineHeight: LineHeight.number(1.5),
                  margin: Margins.zero,
                  padding: HtmlPaddings.zero,
                ),
                "h1": Style(fontSize: FontSize(15.sp), fontWeight: FontWeight.bold, margin: Margins.only(top: 8, bottom: 4)),
                "h2": Style(fontSize: FontSize(14.sp), fontWeight: FontWeight.bold, margin: Margins.only(top: 8, bottom: 4)),
                "h3": Style(fontSize: FontSize(13.5.sp), fontWeight: FontWeight.w700, margin: Margins.only(top: 6, bottom: 4)),
                "p": Style(lineHeight: LineHeight.number(1.5), margin: Margins.only(bottom: 6), padding: HtmlPaddings.zero),
                "li": Style(lineHeight: LineHeight.number(1.5), margin: Margins.only(bottom: 4)),
                "ol": Style(margin: Margins.only(left: 4, bottom: 6)),
                "ul": Style(margin: Margins.only(left: 4, bottom: 6)),
                "strong": Style(fontWeight: FontWeight.bold, color: Colors.black87),
                "hr": Style(margin: Margins.symmetric(vertical: 8)),
              },
            ),
          ],
        ),
      ),
    );
  }
}
