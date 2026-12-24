import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../../../../core/utilities/app_url_launcher.dart';
import '../../../../core/widgets/custom_app_bar.dart';

class _PrivacySection {
  final int number;
  final String title;
  final String? description;
  final List<String> bullets;

  const _PrivacySection({
    required this.number,
    required this.title,
    this.description,
    this.bullets = const [],
  });
}

class PrivacyPolicyPage extends StatefulWidget {
  const PrivacyPolicyPage({super.key});

  @override
  State<PrivacyPolicyPage> createState() => _PrivacyPolicyPageState();
}

class _PrivacyPolicyPageState extends State<PrivacyPolicyPage> {
  static const String _email = 'info@flymmtrip.com';
  static const String _phone = '+8801329718450';
  static const String _address =
      'Mika Silverstone, House #03, Ring Road, Mohammadpur (Opposite Of Japan Garden City), 6th Floor (Lift-5), Dhaka-1207, Bangladesh.';

  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _showScrollTop = ValueNotifier<bool>(false);

  static const List<_PrivacySection> _sections = [
    _PrivacySection(
      number: 1,
      title: 'Information We Collect',
      description: 'To issue travel documents, process payments, and ensure border compliance, we collect essential traveler credentials:',
      bullets: [
        'Contact Details: Full names, verified email addresses, mobile numbers, and emergency contact points.',
        'Traveler & Identity Data: Date of birth, gender, nationality, passport details, visa documentation, and frequent flyer IDs.',
        'Reservation Records: Flight itineraries, hotel bookings, tour and Umrah packages, baggage selections, and fare classes.',
        'Billing & Payment Records: Transaction identifiers, gateway tokens, and verified payment statuses (we do not store raw card credentials).',
        'Account & Session Footprint: Login authentication records, OTP validations, customer service logs, and dispute histories.',
        'Telemetry & System Data: IP addresses, browser agents, operating systems, security tokens, and diagnostic cookie metrics.',
      ],
    ),
    _PrivacySection(
      number: 2,
      title: 'How We Utilize Your Data',
      description: 'Your data is processed strictly to execute booked services and meet regulatory air travel requirements:',
      bullets: [
        'Fulfilling bookings, issuing e-tickets, confirming hotel lodging, processing visas, and managing changes or cancellations.',
        'Validating customer identity, payment authorization, and mitigating fraudulent transactions.',
        'Dispatching vital journey communications, schedule alerts, gate revisions, and refund status notifications.',
        'Supplying round-the-clock emergency travel assistance and customer service escalation.',
        'Enhancing website reliability, core infrastructure performance, and risk management systems.',
        'Adhering to mandatory immigration manifests, civil aviation rules, and anti-money laundering (AML) frameworks.',
      ],
    ),
    _PrivacySection(
      number: 3,
      title: 'Third-Party Data Disclosures',
      description: 'FlymmTrip Travels does not sell, lease, or monetize customer data. Necessary disclosures are strictly restricted to:',
      bullets: [
        'Aviation & Hospitality Partners: Direct airlines, Global Distribution Systems (GDS like Amadeus/Sabre), hotels, and local ground handlers.',
        'Banking & Payment Gateways: Authorized financial switches, central clearinghouses, and payment processors to complete transactions.',
        'Service Infrastructure: Encrypted cloud infrastructure providers, SMS alert gateways, and automated customer desk services.',
        'Governmental & Law Enforcement: Immigration authorities, border security agencies, and judicial bodies when required by legal mandate.',
      ],
    ),
    _PrivacySection(
      number: 4,
      title: 'Payment Security & Encryption',
      bullets: [
        'All digital transactions are encrypted using enterprise-grade Secure Sockets Layer (SSL/TLS) channels directly with PCI-DSS certified payment gateways.',
        'Flymmtrip Travels does not store sensitive card numbers (PAN), CVV/CVC security codes, or PIN credentials on any internal storage systems.',
      ],
    ),
    _PrivacySection(
      number: 5,
      title: 'Cookies & Analytical Technologies',
      bullets: [
        'We utilize essential session tokens and analytics tracking to retain search parameters, secure logins, and analyze site performance.',
        'You can configure your browser preferences to reject non-essential cookies; however, certain portal functions and stored searches may become unavailable.',
      ],
    ),
    _PrivacySection(
      number: 6,
      title: 'Data Retention Period',
      bullets: [
        'We retain customer personal information only for the duration necessary to deliver contracted travel services and resolve post-journey requirements.',
        'Statutory accounting records, tax invoices, and ticket purchase audits are held in encrypted archives as mandated by aviation laws and tax authorities.',
      ],
    ),
    _PrivacySection(
      number: 7,
      title: 'Organizational Data Protection',
      bullets: [
        'We enforce role-based access management, internal firewall protections, and regular vulnerability scanning to prevent data compromise or intrusion.',
        'Travelers remain responsible for protecting their account login details and one-time verification passwords (OTPs) from unauthorized third parties.',
      ],
    ),
    _PrivacySection(
      number: 8,
      title: 'Traveler Responsibilities',
      bullets: [
        'Ensure all passenger spellings, birth dates, and passport expiration dates precisely match national travel documents prior to issuance.',
        'Maintain active safeguards around OTP notifications and booking reference numbers (PNRs).',
        'Alert our compliance team immediately if you suspect unauthorized access or modification to your itinerary.',
      ],
    ),
    _PrivacySection(
      number: 9,
      title: 'Your Rights & Choices',
      bullets: [
        'Travelers have the right to inspect, correct, or request the purging of their stored personal profiles, subject to active ticket obligations and statutory record requirements.',
        'Marketing newsletter opt-outs can be triggered anytime via the unsubscribe link, though core booking transactional notices will continue uninterrupted.',
      ],
    ),
    _PrivacySection(
      number: 10,
      title: "Children's Privacy",
      description:
          'Our booking engines are intended for adults of legal contracting age. Information concerning minor travelers (infants/children) is collected exclusively via parents or authorized adult guardians for flight ticketing purposes.',
    ),
    _PrivacySection(
      number: 11,
      title: 'External & Third-Party Links',
      description:
          'Our website may link out to airline check-in engines, consular portals, or external partner sites. Flymmtrip Travels is not responsible for the privacy frameworks or content maintained by outside web services.',
    ),
    _PrivacySection(
      number: 12,
      title: 'Policy Revisions & Updates',
      description:
          'We reserve the right to amend this Privacy Policy to align with new aviation regulations, statutory directives, or operational updates. All revisions take effect instantly upon publication.',
    ),
  ];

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
      appBar: const CustomAppBar(title: 'Privacy Policy'),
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
            SizedBox(height: 18.h),
            ..._sections.map(
              (section) => Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: _buildSectionCard(section),
              ),
            ),
            SizedBox(height: 12.h),
            _buildContactCard(context),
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
                    color: AppColors.surface.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: AppColors.surface.withValues(alpha: 0.20), width: 1.0),
                  ),
                  child: Text(
                    'TRUST & DATA GOVERNANCE',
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
                  'Privacy Policy',
                  style: GoogleFonts.montserrat(
                    color: AppColors.surface,
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'Learn how FlymmTrip Travels collects, stores, and protects personal information across our booking platforms and operational services.',
                  style: GoogleFonts.montserrat(
                    color: AppColors.surface.withValues(alpha: 0.80),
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

  Widget _buildSectionCard(_PrivacySection section) {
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
          Row(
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
                  section.number.toString().padLeft(2, '0'),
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
                  section.title,
                  style: GoogleFonts.montserrat(
                    color: AppColors.textPrimary,
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
            ],
          ),
          if (section.description != null) ...[
            SizedBox(height: 10.h),
            Text(
              section.description!,
              style: GoogleFonts.montserrat(
                color: AppColors.textSecondary,
                fontSize: 12.sp,
                height: 1.48,
              ),
            ),
          ],
          if (section.bullets.isNotEmpty) ...[
            SizedBox(height: section.description != null ? 8.h : 10.h),
            ...section.bullets.map(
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
        ],
      ),
    );
  }

  Widget _buildContactCard(BuildContext context) {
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
                child: Icon(Icons.shield_outlined, color: AppColors.seed, size: 20.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Contact Privacy & Data Operations',
                      style: GoogleFonts.montserrat(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Inquiries regarding this policy or your data rights',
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
            title: 'Email Inquiries',
            value: _email,
            actionText: 'Send Mail',
            onTap: () => launchAppUrl(type: UrlLauncherType.email, value: _email),
          ),
          SizedBox(height: 8.h),
          _buildContactTile(
            icon: HugeIcons.strokeRoundedCall02,
            title: 'Direct Telephony',
            value: _phone,
            actionText: 'Call Now',
            onTap: () => launchAppUrl(type: UrlLauncherType.phone, value: _phone),
          ),
          SizedBox(height: 10.h),
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColors.scaffoldBg,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.borderLight, width: 1.0),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.location_on_outlined, size: 17.sp, color: AppColors.seed),
                SizedBox(width: 8.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Headquarters',
                        style: GoogleFonts.montserrat(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        _address,
                        style: GoogleFonts.montserrat(
                          fontSize: 11.5.sp,
                          color: AppColors.textPrimary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 14.h),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44.h,
                  child: ElevatedButton.icon(
                    onPressed: () => launchAppUrl(type: UrlLauncherType.email, value: _email),
                    icon: Icon(Icons.mail_outline_rounded, size: 16.sp, color: AppColors.surface),
                    label: Text(
                      'Privacy Notice',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.montserrat(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.surface,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.seed,
                      foregroundColor: AppColors.surface,
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: SizedBox(
                  height: 44.h,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.supportCenterPage),
                    icon: Icon(Icons.headset_mic_outlined, size: 16.sp, color: AppColors.textPrimary),
                    label: Text(
                      'Support',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.montserrat(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border, width: 1.2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
                    ),
                  ),
                ),
              ),
            ],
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
