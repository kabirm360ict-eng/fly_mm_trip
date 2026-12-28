import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../../../../core/constant/app_values.dart';
import '../../../../core/utilities/app_url_launcher.dart';
import '../../../../core/widgets/custom_app_bar.dart';

class CancellationRefundPolicyPage extends StatefulWidget {
  const CancellationRefundPolicyPage({super.key});

  @override
  State<CancellationRefundPolicyPage> createState() => _CancellationRefundPolicyPageState();
}

class _CancellationRefundPolicyPageState extends State<CancellationRefundPolicyPage> {
  static const String _supportEmail = AppValues.supportEmail;
  static const String _supportPhone = AppValues.supportPhone;

  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _showScrollTop = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _showScrollTop.dispose();
    super.dispose();
  }

  void _onScroll() {
    final shouldShow = _scrollController.hasClients && _scrollController.offset > 300;
    if (_showScrollTop.value != shouldShow) {
      _showScrollTop.value = shouldShow;
    }
  }

  void _scrollToTop() {
    HapticFeedback.selectionClick();
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const CustomAppBar(title: 'Refund & Reissue Policy'),
      floatingActionButton: ValueListenableBuilder<bool>(
        valueListenable: _showScrollTop,
        builder: (context, visible, _) {
          if (!visible) return const SizedBox.shrink();
          return FloatingActionButton.small(
            onPressed: _scrollToTop,
            backgroundColor: AppColors.seed,
            foregroundColor: AppColors.surface,
            elevation: 2,
            child: const Icon(Icons.keyboard_arrow_up_rounded),
          );
        },
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 36.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeroCard(),
            SizedBox(height: 14.h),

            // Quick Window Highlights
            Row(
              children: [
                Expanded(
                  child: _buildHighlightTile(
                    icon: Icons.schedule_rounded,
                    title: 'Refund & Change',
                    value: '72 hrs prior',
                    caption: 'before departure',
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: _buildHighlightTile(
                    icon: Icons.access_time_filled_rounded,
                    title: 'Void Cutoff',
                    value: '11:30 PM',
                    caption: 'on issuance day',
                  ),
                ),
              ],
            ),
            SizedBox(height: 14.h),

            _buildInfoCard(
              number: 1,
              title: 'Refund & Change Window',
              paragraphs: const [
                'All cancellation or date-change requests must be submitted at least 72 hours before flight departure.',
              ],
            ),
            SizedBox(height: 10.h),

            _buildInfoCard(
              number: 2,
              title: 'Ticket Void Policy',
              paragraphs: const [
                'Void requests are accepted until 11:30 PM on the day of issuance. Same-day travel tickets cannot be voided.',
              ],
            ),
            SizedBox(height: 10.h),

            _buildInfoCard(
              number: 3,
              title: 'Cancellation & Refund Guidelines',
              paragraphs: const [
                'All ticket cancellations and refunds are strictly subject to individual airline rules, fare conditions and applicable statutory penalties. Airline cancellation charges and administrative handling fees will be deducted from the final refund amount.',
                'To initiate a cancellation, date change or reissue, submit a request via our support portal or email us at ${AppValues.supportEmail}. No ticket modifications will be executed without formal customer authorization.',
              ],
            ),
            SizedBox(height: 10.h),

            _buildBulletCard(
              number: 4,
              title: 'Settlement Timeline',
              bullets: const [
                'Refund settlement usually completes within 7 to 10 working days after the refund is approved.',
                'Credit turnaround depends on issuing banks, payment gateways and airline approvals.',
                'Disbursed amounts reflect net balances after non-refundable taxes and penalty deductions.',
              ],
            ),
            SizedBox(height: 10.h),

            _buildBulletCard(
              number: 5,
              title: 'Fare Fluctuations & Non-Refundables',
              bullets: const [
                'If an airline raises fares before issuance, travelers can pay the difference or get a full refund.',
                'Tickets categorized as non-refundable by the carrier will not be eligible for a refund.',
                'Promotional or restricted cabin fares remain non-endorsable and non-creditable.',
              ],
            ),
            SizedBox(height: 10.h),

            _buildInfoCard(
              number: 6,
              title: 'Child to Adult Age Transition',
              paragraphs: const [
                'If a child passenger crosses the age threshold into adulthood according to airline rules before the revised travel date, the reissue fare will require paying the fare difference between child and adult rates, the adult reissue penalty and any airline administrative surcharges.',
              ],
            ),
            SizedBox(height: 10.h),

            _buildLccCard(),
            SizedBox(height: 10.h),

            _buildBulletCard(
              number: 8,
              title: 'Force Majeure & Boarding Advisory',
              bullets: const [
                'Standard cancellation terms may be suspended during force majeure events (e.g., strikes, political crises, natural disasters, epidemics or airspace closures). Carrier-mandated emergency rules will apply.',
                'Check-in counters close 90 minutes prior to departure for international flights and 30 minutes prior for domestic routes.',
              ],
            ),
            SizedBox(height: 16.h),

            _buildSupportCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.seed, AppColors.heroDarkEnd],
          stops: [0.0, 1.0],
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.08,
              child: Image.asset(AppImages.bg, fit: BoxFit.cover),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(18.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: AppColors.surface.withValues(alpha: 0.22), width: 1.0),
                  ),
                  child: Text(
                    'UPDATED BOOKING GUIDELINES',
                    style: GoogleFonts.montserrat(
                      color: AppColors.surface,
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  'Refund & Reissue Policy',
                  style: GoogleFonts.montserrat(
                    color: AppColors.surface,
                    fontSize: 21.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'Clear guidelines on ticket cancellations, date changes, carrier conditions and processing schedules.',
                  style: GoogleFonts.montserrat(
                    color: AppColors.surface.withValues(alpha: 0.84),
                    fontSize: 12.sp,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHighlightTile({
    required IconData icon,
    required String title,
    required String value,
    required String caption,
  }) {
    return Container(
      padding: EdgeInsets.all(13.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15.sp, color: AppColors.seed),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.montserrat(
                    color: AppColors.textSecondary,
                    fontSize: 10.5.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            value,
            style: GoogleFonts.montserrat(
              color: AppColors.textPrimary,
              fontSize: 15.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            caption,
            style: GoogleFonts.montserrat(
              color: AppColors.textSecondary,
              fontSize: 10.5.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardHeader(int number, String title) {
    return Row(
      children: [
        Container(
          width: 28.w,
          height: 28.w,
          decoration: BoxDecoration(
            color: AppColors.seedLight,
            borderRadius: BorderRadius.circular(8.r),
          ),
          alignment: Alignment.center,
          child: Text(
            number.toString().padLeft(2, '0'),
            style: GoogleFonts.montserrat(
              color: AppColors.seed,
              fontSize: 11.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.montserrat(
              color: AppColors.textPrimary,
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.1,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required int number,
    required String title,
    required List<String> paragraphs,
  }) {
    return Container(
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader(number, title),
          SizedBox(height: 10.h),
          ...paragraphs.asMap().entries.map(
                (e) => Padding(
                  padding: EdgeInsets.only(bottom: e.key == paragraphs.length - 1 ? 0 : 8.h),
                  child: Text(
                    e.value,
                    style: GoogleFonts.montserrat(
                      color: AppColors.textSecondary,
                      fontSize: 12.sp,
                      height: 1.48,
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildBulletCard({
    required int number,
    required String title,
    required List<String> bullets,
  }) {
    return Container(
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader(number, title),
          SizedBox(height: 10.h),
          ...bullets.map(
            (b) => Padding(
              padding: EdgeInsets.only(bottom: 5.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 6.h),
                    child: Container(
                      width: 5.w,
                      height: 5.w,
                      decoration: const BoxDecoration(color: AppColors.seed, shape: BoxShape.circle),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      b,
                      style: GoogleFonts.montserrat(
                        color: AppColors.textSecondary,
                        fontSize: 12.sp,
                        height: 1.44,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLccCard() {
    return Container(
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader(7, 'Low-Cost Carrier (LCC) Restrictions'),
          SizedBox(height: 10.h),
          Text(
            'Low-cost airlines operate under non-standard ticket rules and are not eligible for payment voiding:',
            style: GoogleFonts.montserrat(
              color: AppColors.textSecondary,
              fontSize: 12.sp,
              height: 1.45,
            ),
          ),
          SizedBox(height: 12.h),
          _buildAirlineRestrictionTile(
            'IndiGo',
            'Strictly non-refundable in the event of passenger no-shows or missed check-in windows.',
          ),
          SizedBox(height: 8.h),
          _buildAirlineRestrictionTile(
            'Air Arabia',
            'Tickets are completely non-refundable, non-changeable and non-reroutable once issued.',
          ),
        ],
      ),
    );
  }

  Widget _buildAirlineRestrictionTile(String carrier, String rule) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.seedLightest,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.seed.withValues(alpha: 0.25), width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            carrier,
            style: GoogleFonts.montserrat(
              color: AppColors.seed,
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            rule,
            style: GoogleFonts.montserrat(
              color: AppColors.textPrimary,
              fontSize: 11.5.sp,
              height: 1.42,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupportCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: AppColors.seedLight,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                alignment: Alignment.center,
                child: Icon(Icons.headset_mic_rounded, color: AppColors.seed, size: 20.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Need assistance with your booking?',
                      style: GoogleFonts.montserrat(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Our operations team assists with cancellations, queries and refunds.',
                      style: GoogleFonts.montserrat(
                        fontSize: 11.5.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          const Divider(height: 1, color: AppColors.borderLight),
          SizedBox(height: 12.h),
          _buildContactTile(
            icon: HugeIcons.strokeRoundedMail01,
            title: 'Support Email',
            value: _supportEmail,
            actionText: 'Send Mail',
            onTap: () => launchAppUrl(type: UrlLauncherType.email, value: _supportEmail),
          ),
          SizedBox(height: 8.h),
          _buildContactTile(
            icon: HugeIcons.strokeRoundedCall02,
            title: 'Support Hotline',
            value: _supportPhone,
            actionText: 'Call Now',
            onTap: () => launchAppUrl(type: UrlLauncherType.phone, value: _supportPhone),
          ),
        ],
      ),
    );
  }

  Widget _buildContactTile({
    required dynamic icon,
    required String title,
    required String value,
    required String actionText,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.scaffoldBg,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: AppColors.borderLight, width: 1.0),
          ),
          child: Row(
            children: [
              HugeIcon(icon: icon, color: AppColors.seed, size: 19.sp),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.montserrat(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.montserrat(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                actionText,
                style: GoogleFonts.montserrat(
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.seed,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
