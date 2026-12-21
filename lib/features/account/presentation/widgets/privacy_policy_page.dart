import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/utilities/app_url_launcher.dart';
import '../../../../core/widgets/custom_app_bar.dart';

class PolicySubItem {
  final String title;
  final String? description;

  const PolicySubItem({required this.title, this.description});
}

class PolicySection {
  final int number;
  final String title;
  final dynamic icon;
  final String? intro;
  final List<PolicySubItem> subItems;
  final List<String> bullets;
  final String? note;
  final bool isContact;

  const PolicySection({
    required this.number,
    required this.title,
    this.icon,
    this.intro,
    this.subItems = const [],
    this.bullets = const [],
    this.note,
    this.isContact = false,
  });
}

class PrivacyPolicyPage extends StatefulWidget {
  const PrivacyPolicyPage({super.key});

  @override
  State<PrivacyPolicyPage> createState() => _PrivacyPolicyPageState();
}

class _PrivacyPolicyPageState extends State<PrivacyPolicyPage> {
  final ValueNotifier<String> _searchQuery = ValueNotifier<String>('');
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _showScrollTop = ValueNotifier<bool>(false);

  final Map<int, GlobalKey> _sectionKeys = {};

  static const List<PolicySection> _policyList = [
    // PolicySection(
    //   number: 1,
    //   title: "Introduction",
    //   icon: HugeIcons.strokeRoundedInformationCircle,
    //   intro:
    //       "We value the trust our customers place in us. This Privacy Policy explains how personal information is collected, stored, used, and protected when you use our website and services. Our goal is to ensure transparency, security, and confidence in every interaction you have with our platform.",
    // ),
    PolicySection(
      number: 1,
      title: "Information We Collect",
      icon: HugeIcons.strokeRoundedUserCheck01,
      intro:
          "We may collect personal information that you provide when you search, book, purchase, request support, create an account, subscribe to updates, or contact Fly MM Trip.",
      subItems: [
        PolicySubItem(
          title: "Contact information, such as name, email address, phone number, address, and emergency contact details.",
          // description:
          //     "We may automatically collect information such as browser type, IP address, device information, time zone, browsing activity, and website interaction data to improve user experience and platform security.",
        ),
        PolicySubItem(
          title:
              "Passenger and traveler information, such as full name, gender, date of birth, nationality, passport details, visa information, frequent flyer details, and other travel document information.",
          // description:
          //     "When making bookings or using our services, we may collect personal details including your name, email address, phone number, billing information, and payment-related details.",
        ),
      ],
    ),
    // PolicySection(
    //   number: 3,
    //   title: "Technologies We Use",
    //   icon: HugeIcons.strokeRoundedSettings02,
    //   intro: "We utilize modern technologies to enhance your experience and secure our platform:",
    //   subItems: [
    //     PolicySubItem(
    //       title: "Cookies",
    //       description: "Cookies help us enhance your browsing experience, remember preferences, and improve website functionality.",
    //     ),
    //     PolicySubItem(
    //       title: "Log Files",
    //       description: "Log files collect technical data such as browser type, IP address, and usage patterns for analytics and security purposes.",
    //     ),
    //     PolicySubItem(
    //       title: "Analytics Tools",
    //       description: "Analytics technologies help us understand user behavior and continuously improve our services and platform performance.",
    //     ),
    //   ],
    // ),
    PolicySection(
      number: 2,
      title: "How We Use Your Information",
      icon: HugeIcons.strokeRoundedDatabase,
      // intro: "Your information is used strictly for legitimate business and operational purposes, including:",
      bullets: [
        "To process searches, bookings, ticket issuance, hotel reservations, visa services, tour packages, Umrah services, refunds, cancellations, and reissues.",
        "To verify passenger identity, payment information, booking eligibility, and transaction security.",
        "To communicate booking confirmations, payment updates, schedule changes, travel alerts, refund updates, and customer support responses.",
        "To provide after-sales support, emergency travel assistance, documentation guidance, promotional offers, and service notifications.",
        "To improve our website, services, customer experience, fraud prevention, and internal operations.",
        "To comply with airline, hotel, supplier, immigration, regulatory, legal, tax, accounting, and law enforcement requirements.",
      ],
    ),
    PolicySection(
      number: 3,
      title: "Sharing Your Information",
      icon: HugeIcons.strokeRoundedShare01,
      bullets: [
        "Airlines, hotels, tour operators, visa service providers, GDS providers, insurance providers, and other travel suppliers.",
        "Payment gateways, banks, mobile financial service providers, card processors, and fraud prevention partners.",
        "Technology, hosting, analytics, customer support, communication, SMS, email, and operational service providers.",
        "Government authorities, immigration bodies, courts, law enforcement agencies, regulators, or other parties where disclosure is required by law.",
        "Business successors or partners in the event of merger, restructuring, transfer, or sale of all or part of our business.",
      ],
      intro:
          "Fly MM Trip does not sell customer personal information. We may share information only when required to provide our services, process payments, protect our business, or comply with applicable laws.",
    ),
    PolicySection(
      number: 4,
      title: "Payment Security",
      icon: HugeIcons.strokeRoundedChartBarLine,

      intro:
          "Payments made through Fly MM Trip may be processed by authorized payment gateways, banks, mobile financial service providers, or card processors. We may verify payment information to prevent unauthorized transactions and fraud.\n\nSensitive card information is processed by authorized payment partners according to their own security standards. Fly MM Trip does not intentionally store full card numbers, CVV codes, or card PIN information on our website.",
    ),
    PolicySection(
      number: 5,
      title: "Cookies and Tracking",
      icon: HugeIcons.strokeRoundedFolderSecurity,
      intro:
          "We may use cookies, analytics tools, pixels, and similar technologies to operate the website, remember preferences, understand website traffic, improve performance, prevent fraud, and support marketing activities.\n\nYou may disable cookies from your browser settings. Some website features may not work properly if cookies are disabled.",
    ),
    PolicySection(
      number: 6,
      title: "Data Retention",
      icon: HugeIcons.strokeRoundedFolderSecurity,
      intro:
          "We retain personal information for as long as necessary to provide services, complete bookings, process refunds, maintain records, comply with legal or regulatory requirements, resolve disputes, prevent fraud, and enforce our policies.\n\nSome booking, payment, invoice, tax, and compliance records may be retained for longer periods where required by airlines, suppliers, financial institutions, regulators, or applicable laws.",
    ),
    PolicySection(
      number: 7,
      title: "Data Protection",
      icon: HugeIcons.strokeRoundedRefresh,
      intro:
          "We take reasonable administrative, technical, and organizational measures to protect personal information from unauthorized access, loss, misuse, alteration, or disclosure.\n\nNo online platform, transmission method, or storage system is fully secure. Customers are responsible for keeping account credentials, passwords, and OTP codes confidential.",
    ),
    PolicySection(
      number: 8,
      title: "Customer Responsibilities",
      bullets: [
        "Provide accurate and complete information for yourself and any traveler on whose behalf you make a booking.",
        "Ensure passport, visa, date of birth, passenger name, nationality, and contact details are correct before ticket issuance or service confirmation.",
        "Keep login credentials, passwords, OTP codes, and account access secure.",
        "Notify Fly MM Trip immediately if you suspect unauthorized use of your account or booking information.",
      ],
      icon: HugeIcons.strokeRoundedRefresh,
    ),
    PolicySection(
      number: 9,
      title: "Your Choices and Rights",
      icon: HugeIcons.strokeRoundedRefresh,
      intro:
          "You may contact us to request access, correction, update, or deletion of your personal information, subject to booking, supplier, legal, regulatory, accounting, and fraud prevention requirements.\n\nYou may unsubscribe from promotional communications where an unsubscribe option is provided. We may still send service-related communications about bookings, payments, refunds, reissues, account security, or legal notices.",
    ),
    PolicySection(
      number: 10,
      title: "Third-Party Websites",
      icon: HugeIcons.strokeRoundedRefresh,
      intro:
          "Our website may contain links to third-party websites, payment pages, airline websites, supplier portals, or social media platforms. Fly MM Trip is not responsible for the privacy practices, content, or security of third-party websites.",
    ),
    PolicySection(
      number: 11,
      title: "Children's Privacy",
      icon: HugeIcons.strokeRoundedRefresh,
      intro:
          "Our services are intended for customers who can legally make travel bookings. Information about children may be collected only when required for a booking and provided by a parent, guardian, or authorized traveler.",
    ),
    PolicySection(
      number: 12,
      title: "Changes to This Privacy Policy",
      icon: HugeIcons.strokeRoundedRefresh,
      intro:
          "Fly MM Trip may revise, amend, or update this Privacy Policy from time to time. Updated versions will be published on our website and become effective immediately upon publication unless otherwise stated.",
    ),
    PolicySection(
      number: 13,
      title: "Contact Us",
      icon: HugeIcons.strokeRoundedCustomerService,
      intro: "If you have any questions about this Privacy Policy or how your information is handled, you may contact Fly MM Trip.",
      isContact: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    for (var policy in _policyList) {
      _sectionKeys[policy.number] = GlobalKey();
    }
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.offset > 300 && !_showScrollTop.value) {
      _showScrollTop.value = true;
    } else if (_scrollController.offset <= 300 && _showScrollTop.value) {
      _showScrollTop.value = false;
    }
  }

  Widget _renderIcon(dynamic iconData, {required Color color, required double size}) {
    if (iconData is List<List<dynamic>>) {
      return HugeIcon(icon: iconData, color: color, size: size);
    } else if (iconData is IconData) {
      return Icon(iconData, color: color, size: size);
    }
    return Icon(Icons.shield_outlined, color: color, size: size);
  }

  @override
  void dispose() {
    _searchQuery.dispose();
    _showScrollTop.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: "Privacy Policy"),
      body: SafeArea(
        child: ValueListenableBuilder<String>(
          valueListenable: _searchQuery,
          builder: (context, query, _) {
            final filteredList = _policyList.where((policy) {
              if (query.trim().isEmpty) return true;
              final q = query.toLowerCase();
              final title = policy.title.toLowerCase();
              final intro = policy.intro?.toLowerCase() ?? '';
              final bullets = policy.bullets.join(' ').toLowerCase();
              final subItems = policy.subItems.map((s) => '${s.title} ${s.description}').join(' ').toLowerCase();
              final contactMatches =
                  policy.isContact &&
                  ('support@aabrootravels.com 09617881182 02223311882 01901929600 head office mohammadpur banani bosila shatmasjid modina'.contains(
                    q,
                  ));
              return title.contains(q) || intro.contains(q) || bullets.contains(q) || subItems.contains(q) || contactMatches;
            }).toList();

            return CustomScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeroBanner(),
                        SizedBox(height: 8.h),
                      ],
                    ),
                  ),
                ),
                if (filteredList.isEmpty)
                  SliverFillRemaining(hasScrollBody: false, child: _buildEmptySearchState())
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 32.h),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final policy = filteredList[index];
                        return Padding(
                          key: _sectionKeys[policy.number],
                          padding: EdgeInsets.only(bottom: 14.h),
                          child: _buildPolicyCard(policy),
                        );
                      }, childCount: filteredList.length),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: ValueListenableBuilder<bool>(
        valueListenable: _showScrollTop,
        builder: (context, show, _) {
          if (!show) return const SizedBox.shrink();
          return FloatingActionButton.small(
            backgroundColor: AppColors.seed,
            foregroundColor: Colors.white,
            elevation: 3,
            shape: const CircleBorder(),
            onPressed: () {
              _scrollController.animateTo(0, duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic);
            },
            child: Icon(Icons.arrow_upward_rounded, size: 20.sp),
          );
        },
      ),
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.seed, AppColors.seed.withValues(alpha: 0.7), const Color(0xFF1D3557)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [BoxShadow(color: AppColors.seed.withValues(alpha: 0.25), blurRadius: 6, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20.r)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _renderIcon(HugeIcons.strokeRoundedShield01, color: Colors.white, size: 14.sp),
                SizedBox(width: 5.w),
                Text(
                  "Fly MM Trip",
                  style: TextStyle(color: Colors.white, fontSize: 11.sp, fontWeight: FontWeight.w600, letterSpacing: 0.2),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            "Privacy Policy",
            style: TextStyle(color: Colors.white, fontSize: 20.sp, fontWeight: FontWeight.w800, height: 1.2),
          ),
          SizedBox(height: 6.h),
          Text(
            "Your privacy is important to us. This Privacy Policy explains how Fly MM Trip collects, uses, shares, stores, and protects personal information when you use our website, booking services, customer support, payment services, or any travel-related services provided by us.",
            style: TextStyle(color: Colors.white.withValues(alpha: 0.92), fontSize: 12.5.sp, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildPolicyCard(PolicySection policy) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 36.w,
                height: 36.w,
                decoration: BoxDecoration(
                  color: AppColors.seedLight,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: AppColors.seed.withValues(alpha: 0.2)),
                ),
                child: Center(
                  child: Text(
                    policy.number.toString().padLeft(2, '0'),
                    style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800, color: AppColors.seed),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  policy.title,
                  style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w700, color: Colors.black87, height: 1.25),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(height: 1, color: Colors.grey.shade100),
          if (policy.intro != null && policy.intro!.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Text(
              policy.intro ?? '',
              style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade800, height: 1.45),
            ),
          ],
          if (policy.subItems.isNotEmpty) ...policy.subItems.map((item) => _buildSubItem(item)),
          if (policy.bullets.isNotEmpty) ...[SizedBox(height: 10.h), ...policy.bullets.map((bullet) => _buildBulletPoint(bullet))],
          if (policy.note != null && policy.note!.isNotEmpty) ...[SizedBox(height: 12.h), _buildNoteBox(policy.note!)],
          if (policy.isContact) ...[SizedBox(height: 14.h), _buildContactGrid()],
        ],
      ),
    );
  }

  Widget _buildSubItem(PolicySubItem item) {
    return Container(
      margin: EdgeInsets.only(top: 10.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 6.w,
                height: 6.w,
                decoration: const BoxDecoration(color: AppColors.seed, shape: BoxShape.circle),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  item.title,
                  style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w500, color: const Color(0xFF0F172A)),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            item.description ?? '',
            style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade700, height: 1.42),
          ),
        ],
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(top: 4.h),
            width: 6.w,
            height: 6.w,
            decoration: const BoxDecoration(color: AppColors.seed, shape: BoxShape.circle),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade800, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteBox(String note) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: const Color(0xFFBBF7D0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _renderIcon(HugeIcons.strokeRoundedAlert02, size: 16.sp, color: const Color(0xFF16A34A)),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              note,
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w500, color: const Color(0xFF15803D), height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Email Tile
        _buildContactActionTile(
          icon: HugeIcons.strokeRoundedMail01,
          title: "Email Support",
          value: "support@aabrootravels.com",
          actionText: "Send Mail",
          onTap: () => launchAppUrl(type: UrlLauncherType.email, value: "support@aabrootravels.com"),
        ),
        SizedBox(height: 8.h),

        // 2. Phone Numbers
        _buildContactActionTile(
          icon: HugeIcons.strokeRoundedCall02,
          title: "Hotline",
          value: "09617881182",
          actionText: "Call Now",
          onTap: () => launchAppUrl(type: UrlLauncherType.phone, value: "09617881182"),
        ),
        SizedBox(height: 8.h),
        _buildContactActionTile(
          icon: HugeIcons.strokeRoundedSmartPhone01,
          title: "Telephone / Landline",
          value: "02223311882",
          actionText: "Call Now",
          onTap: () => launchAppUrl(type: UrlLauncherType.phone, value: "02223311882"),
        ),
        SizedBox(height: 8.h),
        _buildContactActionTile(
          icon: HugeIcons.strokeRoundedWhatsapp,
          title: "Mobile / WhatsApp",
          value: "01901929600",
          actionText: "Chat Now",
          accentColor: const Color(0xFF25D366),
          onTap: () => launchAppUrl(type: UrlLauncherType.whatsapp, value: "01901929600"),
          secondaryActionText: "Call",
          secondaryAccentColor: AppColors.seed,
          onSecondaryTap: () => launchAppUrl(type: UrlLauncherType.phone, value: "01901929600"),
        ),

        SizedBox(height: 18.h),

        // 3. Office Locations Header
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(5.w),
              decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6.r)),
              child: _renderIcon(HugeIcons.strokeRoundedLocation01, size: 15.sp, color: AppColors.seed),
            ),
            SizedBox(width: 8.w),
            Text(
              "Our Office Locations",
              style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w700, color: Colors.black87),
            ),
          ],
        ),
        SizedBox(height: 10.h),

        // Head Office
        _buildOfficeAddressCard(
          branchName: "Head Office",
          tag: "HEADQUARTERS",
          tagColor: AppColors.seed,
          address: "House-3, Block-B, Road-1, Level-4, Shop-13, Modina Shopping Complex, Bosila Road, Mohammadpur, Dhaka-1207, Bangladesh.",
          mapQuery: "Modina Shopping Complex, Bosila Road, Mohammadpur, Dhaka 1207",
        ),

        // Mohammadpur Branch
        _buildOfficeAddressCard(
          branchName: "Mohammadpur Branch",
          tag: "BRANCH OFFICE",
          tagColor: const Color(0xFF2563EB),
          address: "Washmiyum Tower, 1/1, Block-E, Shatmasjid Road, 7th Floor, Mohammadpur, Dhaka-1207, Bangladesh.",
          mapQuery: "Washmiyum Tower, 1/1 Block-E, Shatmasjid Road, Mohammadpur, Dhaka 1207",
        ),

        // Banani Branch
        _buildOfficeAddressCard(
          branchName: "Banani Branch",
          tag: "BRANCH OFFICE",
          tagColor: const Color(0xFF0D9488),
          address: "Colibri Apartment, House No-60, Road No-08, Block-C, Banani, Dhaka-1213.",
          mapQuery: "Colibri Apartment, House 60, Road 8, Block C, Banani, Dhaka 1213",
        ),
      ],
    );
  }

  Widget _buildOfficeAddressCard({
    required String branchName,
    required String tag,
    required Color tagColor,
    required String address,
    required String mapQuery,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(color: tagColor.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: Icon(Icons.location_on_rounded, size: 15.sp, color: tagColor),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  branchName,
                  style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w700, color: Colors.black87),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(color: tagColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6.r)),
                child: Text(
                  tag,
                  style: TextStyle(fontSize: 9.5.sp, fontWeight: FontWeight.w800, color: tagColor, letterSpacing: 0.3),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          SelectableText(
            address,
            style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade700, height: 1.45),
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              _AnimatedCopyButton(text: address, label: "Copy Address"),
              const Spacer(),
              InkWell(
                onTap: () {
                  final encoded = Uri.encodeComponent(mapQuery);
                  launchAppUrl(type: UrlLauncherType.url, value: "https://www.google.com/maps/search/?api=1&query=$encoded");
                },
                borderRadius: BorderRadius.circular(8.r),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: AppColors.seed.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.map_outlined, size: 13.sp, color: AppColors.seed),
                      SizedBox(width: 4.w),
                      Text(
                        "Open Map",
                        style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w700, color: AppColors.seed),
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

  Widget _buildContactActionTile({
    required dynamic icon,
    required String title,
    required String value,
    required String actionText,
    required VoidCallback onTap,
    Color? accentColor,
    String? secondaryActionText,
    VoidCallback? onSecondaryTap,
    Color? secondaryAccentColor,
  }) {
    final color = accentColor ?? AppColors.seed;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10.r)),
            child: _renderIcon(icon, size: 18.sp, color: color),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 2.h),
                Text(
                  value,
                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700, color: Colors.black87),
                ),
              ],
            ),
          ),
          _AnimatedCopyButton(text: value),
          SizedBox(width: 8.w),
          if (secondaryActionText != null && onSecondaryTap != null) ...[
            InkWell(
              onTap: onSecondaryTap,
              borderRadius: BorderRadius.circular(8.r),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: (secondaryAccentColor ?? AppColors.seed).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  secondaryActionText,
                  style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w700, color: secondaryAccentColor ?? AppColors.seed),
                ),
              ),
            ),
            SizedBox(width: 6.w),
          ],
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8.r)),
              child: Text(
                actionText,
                style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptySearchState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(18.w),
              decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
              child: Icon(Icons.search_off_rounded, size: 40.sp, color: Colors.grey.shade400),
            ),
            SizedBox(height: 16.h),
            Text(
              "No Matching Policies Found",
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700, color: Colors.black87),
            ),
            SizedBox(height: 6.h),
            Text(
              "Try searching with a different keyword or clear the search.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade600),
            ),
            SizedBox(height: 14.h),
            ElevatedButton(
              onPressed: () {
                _searchController.clear();
                _searchQuery.value = '';
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
              ),
              child: const Text("View All Policies"),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedCopyButton extends StatefulWidget {
  final String text;
  final String? label;

  const _AnimatedCopyButton({required this.text, this.label});

  @override
  State<_AnimatedCopyButton> createState() => _AnimatedCopyButtonState();
}

class _AnimatedCopyButtonState extends State<_AnimatedCopyButton> {
  bool _isCopied = false;
  Timer? _timer;

  void _handleCopy() {
    if (_isCopied) return;
    Clipboard.setData(ClipboardData(text: widget.text));
    HapticFeedback.lightImpact();
    setState(() => _isCopied = true);
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) {
        setState(() => _isCopied = false);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.label != null) {
      return GestureDetector(
        onTap: _handleCopy,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
          decoration: BoxDecoration(
            color: _isCopied ? const Color(0xFFDCFCE7) : Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: _isCopied ? const Color(0xFF16A34A) : Colors.grey.shade300),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _isCopied ? Icons.check_rounded : Icons.copy_rounded,
                size: 13.sp,
                color: _isCopied ? const Color(0xFF16A34A) : Colors.grey.shade700,
              ),
              SizedBox(width: 4.w),
              Text(
                _isCopied ? "Copied!" : widget.label!,
                style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: _isCopied ? const Color(0xFF16A34A) : Colors.grey.shade700),
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: _handleCopy,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.all(7.w),
        decoration: BoxDecoration(color: _isCopied ? const Color(0xFFDCFCE7) : Colors.grey.shade100, shape: BoxShape.circle),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, animation) {
            return ScaleTransition(scale: animation, child: child);
          },
          child: _isCopied
              ? Icon(Icons.check_rounded, key: const ValueKey('check'), size: 14.sp, color: const Color(0xFF16A34A))
              : Icon(Icons.copy_rounded, key: const ValueKey('copy'), size: 14.sp, color: Colors.grey.shade600),
        ),
      ),
    );
  }
}
