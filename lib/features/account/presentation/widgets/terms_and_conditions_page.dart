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

class TermsAndConditionsPage extends StatefulWidget {
  const TermsAndConditionsPage({super.key});

  @override
  State<TermsAndConditionsPage> createState() => _TermsAndConditionsPageState();
}

class _TermsAndConditionsPageState extends State<TermsAndConditionsPage> {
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
      appBar: const CustomAppBar(title: 'Terms & Conditions'),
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
            SizedBox(height: 16.h),

            _buildParagraphCard(
              number: 1,
              title: 'Terms & Conditions',
              paragraphs: [
                'Before utilizing any travel service provided by FlymmTrip Travels, please read these Terms & Conditions carefully. FlymmTrip Travels reserves the right to modify, update or amend these terms at any time without prior notice.',
                'By accessing our platform, booking tickets or availing of any of our services, you acknowledge that you have read, understood and consented to comply with all stated provisions. If you do not accept these conditions, please refrain from using our platform or booking our services.',
              ],
            ),
            SizedBox(height: 10.h),

            _buildParagraphCard(
              number: 2,
              title: 'Our Role',
              paragraphs: [
                'FlymmTrip Travels operates as a travel facilitator connecting customers with verified airlines, hotels, tour operators, visa service suppliers and auxiliary travel partners.',
                'We do not own, control or operate airlines, hotels or third-party transportation systems. Consequently, FlymmTrip Travels shall not be held liable for schedule changes, flight delays, cancellations, overbookings or service deficiencies caused directly by third-party suppliers.',
              ],
            ),
            SizedBox(height: 10.h),

            _buildParagraphCard(
              number: 3,
              title: 'Booking Policy',
              paragraphs: [
                'Every booking created via FlymmTrip Travels is strictly governed by the individual policies of the respective carrier, hotel or service provider.',
                "Customers are exclusively accountable for providing precise passenger data including full legal names (exactly as shown on the passport), passport expiry dates, dates of birth and reachable contact details. Any monetary penalty or disruption arising from inaccurate details shall remain the customer's sole responsibility.",
              ],
              callout: 'Important: Bookings are finalized only upon verified settlement of the full fare and receipt of confirmation from the underlying supplier.',
            ),
            SizedBox(height: 10.h),

            _buildPaymentMethodsCard(),
            SizedBox(height: 10.h),

            _buildRefundCard(),
            SizedBox(height: 10.h),

            _buildIconListCard(
              number: 6,
              title: 'Customer Responsibilities',
              subtitle: 'Every traveler using our portal is strictly obliged to ensure:',
              icon: Icons.check_circle_outline_rounded,
              iconColor: AppColors.success,
              items: const [
                'Valid passport with minimum 6 months validity from travel date.',
                'Obtaining necessary transit visas and destination entry visas.',
                'Fulfilling destination immigration health & entry protocols.',
                'Checking flight reconfirmation and boarding times 24h prior.',
              ],
            ),
            SizedBox(height: 10.h),

            _buildIconListCard(
              number: 7,
              title: 'Limitation of Liability',
              subtitle: 'FlymmTrip Travels shall not be held legally or financially accountable for damages or costs resulting from:',
              icon: Icons.cancel_outlined,
              iconColor: AppColors.seed,
              items: const [
                'Visa rejection or delay',
                'Immigration denial at border',
                'Flight cancellation or rerouting',
                'Mishandled or lost baggage',
                'Missed connecting flights',
                'Political disruptions or strikes',
                'Natural calamities & Force Majeure',
                'Border closures or health advisories',
              ],
            ),
            SizedBox(height: 10.h),

            _buildParagraphCard(
              number: 8,
              title: 'Ticketing Guidelines & Baggage Policy',
              paragraphs: [
                'Passenger names cannot be altered or corrected once an e-ticket has been generated. Please double-check spelling before final checkout.',
                'Baggage limits differ per carrier, route and fare class. When transit journeys involve different ticket bookings or unpartnered airlines, passengers may have to clear customs, re-check baggage and settle independent check-in charges.',
              ],
            ),
            SizedBox(height: 10.h),

            _buildServiceFeesCard(),
            SizedBox(height: 10.h),

            _buildParagraphCard(
              number: 10,
              title: 'Account Security & Privacy',
              paragraphs: [
                'We implement industry-standard 2FA (Two-Factor Authentication) and encryption. Customers are personally responsible for protecting OTPs and login passwords. Personal information is processed exclusively for ticketing, hotel booking and regulatory reporting in adherence to applicable privacy regulations.',
              ],
            ),
            SizedBox(height: 10.h),

            _buildParagraphCard(
              number: 11,
              title: 'Governing Law & Jurisdiction',
              paragraphs: [
                "These Terms & Conditions are governed by and construed in accordance with the laws of the People's Republic of Bangladesh. Any legal disputes arising from our services are subject exclusively to the jurisdiction of competent courts situated in Dhaka, Bangladesh.",
              ],
            ),
            SizedBox(height: 14.h),

            _buildAcknowledgementCard(),
            SizedBox(height: 14.h),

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
                    'FLYMMTRIP TRAVELS',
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
                  'Terms & Conditions',
                  style: GoogleFonts.montserrat(
                    color: AppColors.surface,
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'Please review the standard terms and booking policies governing the use of services provided by FlymmTrip Travels.',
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

  Widget _buildParagraphCard({
    required int number,
    required String title,
    required List<String> paragraphs,
    String? callout,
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
          ...paragraphs.asMap().entries.map((e) {
            return Padding(
              padding: EdgeInsets.only(bottom: e.key == paragraphs.length - 1 ? 0 : 8.h),
              child: Text(
                e.value,
                style: GoogleFonts.montserrat(
                  color: AppColors.textSecondary,
                  fontSize: 12.sp,
                  height: 1.48,
                ),
              ),
            );
          }),
          if (callout != null) ...[
            SizedBox(height: 10.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(11.w),
              decoration: BoxDecoration(
                color: AppColors.seedLightest,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: AppColors.seed.withValues(alpha: 0.25), width: 1.0),
              ),
              child: Text(
                callout,
                style: GoogleFonts.montserrat(
                  color: AppColors.textPrimary,
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w600,
                  height: 1.42,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPaymentMethodsCard() {
    const methods = [
      'Bank Transfer / BEFTN',
      'Cash (Office Desk)',
      'bKash',
      'Nagad',
      'Upay / Rocket',
      'Visa / Mastercard / Amex',
    ];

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
          _buildCardHeader(4, 'Payment Policy & Accepted Channels'),
          SizedBox(height: 10.h),
          Text(
            'By initiating a payment through FlymmTrip Travels, you authorize us and our financial gateway partners to verify the payment credentials to prevent fraud and unauthorized billing.',
            style: GoogleFonts.montserrat(
              color: AppColors.textSecondary,
              fontSize: 12.sp,
              height: 1.48,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            'RECOGNIZED PAYMENT METHODS',
            style: GoogleFonts.montserrat(
              color: AppColors.textSecondary,
              fontSize: 10.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
            ),
          ),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: methods
                .map(
                  (m) => Container(
                    padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: AppColors.scaffoldBg,
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(color: AppColors.border, width: 1.0),
                    ),
                    child: Text(
                      m,
                      style: GoogleFonts.montserrat(
                        color: AppColors.textPrimary,
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildRefundCard() {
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
          _buildCardHeader(5, 'Refund & Cancellation Policies'),
          SizedBox(height: 12.h),
          _buildSubHeading('Refund Processing'),
          SizedBox(height: 6.h),
          _buildBullet('All refunds are processed strictly according to fare rules set by the respective airline, hotel or supplier.'),
          _buildBullet('Non-refundable tickets or promotional fares cannot be refunded under any circumstance.'),
          _buildBullet('Approved refunds are returned to the original source account and typically require 7 to 10 working days, depending upon bank clearance cycles.'),
          SizedBox(height: 12.h),
          _buildSubHeading('Cancellation & No-Show'),
          SizedBox(height: 6.h),
          _buildBullet("No-show passengers are not entitled to refunds unless expressly accommodated under the carrier's published policy."),
          _buildBullet('Standard operational fees and airline penalty charges are deducted from any final refundable balance.'),
        ],
      ),
    );
  }

  Widget _buildSubHeading(String text) {
    return Text(
      text,
      style: GoogleFonts.montserrat(
        color: AppColors.textPrimary,
        fontSize: 12.sp,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _buildBullet(String text) {
    return Padding(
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
              text,
              style: GoogleFonts.montserrat(
                color: AppColors.textSecondary,
                fontSize: 12.sp,
                height: 1.44,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconListCard({
    required int number,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required List<String> items,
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
          Text(
            subtitle,
            style: GoogleFonts.montserrat(
              color: AppColors.textSecondary,
              fontSize: 12.sp,
              height: 1.44,
            ),
          ),
          SizedBox(height: 10.h),
          ...items.map(
            (text) => Padding(
              padding: EdgeInsets.only(bottom: 6.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 1.h),
                    child: Icon(icon, size: 16.sp, color: iconColor),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      text,
                      style: GoogleFonts.montserrat(
                        color: AppColors.textPrimary,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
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

  Widget _buildServiceFeesCard() {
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
          _buildCardHeader(9, 'Standard Service Fees'),
          SizedBox(height: 10.h),
          Text(
            'In addition to airline penalty fees, FlymmTrip Travels applies minimal administrative charges for post-booking service requests:',
            style: GoogleFonts.montserrat(
              color: AppColors.textSecondary,
              fontSize: 12.sp,
              height: 1.45,
            ),
          ),
          SizedBox(height: 12.h),
          _buildFeeGroup('International Tickets', '300 BDT'),
          SizedBox(height: 10.h),
          _buildFeeGroup('Domestic Tickets', '100 BDT'),
          SizedBox(height: 10.h),
          Text(
            '* Note: Bank gateway charges and airline penalties are charged independently.',
            style: GoogleFonts.montserrat(
              color: AppColors.textSecondary,
              fontSize: 11.sp,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeeGroup(String title, String amount) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.borderLight, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.montserrat(
              color: AppColors.textPrimary,
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 8.h),
          _buildFeeRow('Ticket Void Charge', amount),
          SizedBox(height: 5.h),
          _buildFeeRow('Reissue Processing Fee', amount),
          SizedBox(height: 5.h),
          _buildFeeRow('Refund Processing Fee', amount),
        ],
      ),
    );
  }

  Widget _buildFeeRow(String label, String amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.montserrat(color: AppColors.textSecondary, fontSize: 11.5.sp),
        ),
        Text(
          amount,
          style: GoogleFonts.montserrat(
            color: AppColors.seed,
            fontSize: 12.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildAcknowledgementCard() {
    return Container(
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: AppColors.seedLightest,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.seed.withValues(alpha: 0.30), width: 1.0),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.verified_user_outlined, color: AppColors.seed, size: 20.sp),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Acknowledgement & Acceptance',
                  style: GoogleFonts.montserrat(
                    color: AppColors.seed,
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'By accessing, booking or using any service through FlymmTrip Travels, you confirm that you have read, understood and agreed to be bound by these Terms & Conditions in full.',
                  style: GoogleFonts.montserrat(
                    color: AppColors.textPrimary,
                    fontSize: 11.5.sp,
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
                      'Questions About These Terms?',
                      style: GoogleFonts.montserrat(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Our support team is available 24/7',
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
            icon: HugeIcons.strokeRoundedCall02,
            title: 'Support Hotline',
            value: _supportPhone,
            actionText: 'Call Now',
            onTap: () => launchAppUrl(type: UrlLauncherType.phone, value: _supportPhone),
          ),
          SizedBox(height: 8.h),
          _buildContactTile(
            icon: HugeIcons.strokeRoundedMail01,
            title: 'Support Email',
            value: _supportEmail,
            actionText: 'Send Mail',
            onTap: () => launchAppUrl(type: UrlLauncherType.email, value: _supportEmail),
          ),
          SizedBox(height: 8.h),
          _buildContactTile(
            icon: HugeIcons.strokeRoundedWhatsapp,
            title: 'WhatsApp',
            value: _supportPhone,
            actionText: 'Chat Now',
            accentColor: AppColors.success,
            onTap: () => launchAppUrl(type: UrlLauncherType.whatsapp, value: _supportPhone),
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
    Color accentColor = AppColors.seed,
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
              HugeIcon(icon: icon, color: accentColor, size: 19.sp),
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
                  color: accentColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
