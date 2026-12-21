import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/utilities/app_url_launcher.dart';
import '../../../../core/widgets/custom_app_bar.dart';

class ServiceChargeRow {
  final String category;
  final String voidFee;
  final String reissueFee;
  final String refundFee;

  const ServiceChargeRow({
    required this.category,
    required this.voidFee,
    required this.reissueFee,
    required this.refundFee,
  });
}

class TermSection {
  final int number;
  final String title;
  final dynamic icon;
  final String? intro;
  final List<String> bullets;
  final String? note;
  final List<ServiceChargeRow>? feeTable;
  final bool isContact;

  const TermSection({
    required this.number,
    required this.title,
    this.icon,
    this.intro,
    this.bullets = const [],
    this.note,
    this.feeTable,
    this.isContact = false,
  });
}

class TermsAndConditionsPage extends StatefulWidget {
  const TermsAndConditionsPage({super.key});

  @override
  State<TermsAndConditionsPage> createState() => _TermsAndConditionsPageState();
}

class _TermsAndConditionsPageState extends State<TermsAndConditionsPage> {
  final ValueNotifier<String> _searchQuery = ValueNotifier<String>('');
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _showScrollTop = ValueNotifier<bool>(false);

  final Map<int, GlobalKey> _sectionKeys = {};

  static const List<ServiceChargeRow> _serviceCharges = [
    ServiceChargeRow(category: "International Tickets", voidFee: "300 Taka", reissueFee: "300 Taka", refundFee: "300 Taka"),
    ServiceChargeRow(category: "Domestic Tickets", voidFee: "100 Taka", reissueFee: "100 Taka", refundFee: "100 Taka"),
  ];

  static const List<TermSection> _termsList = [
    TermSection(
      number: 1,
      title: "Terms & Conditions",
      icon: HugeIcons.strokeRoundedShield01,
      intro:
          "Before using any services provided by Fly MM Trip, please read these Terms & Conditions carefully. Fly MM Trip reserves the right to modify, update, or amend these Terms & Conditions at any time without prior notice. By accessing our website or using any of our products or services, you acknowledge that you have read, understood, and agreed to comply with these Terms & Conditions. If you do not agree with any part of these Terms & Conditions, you should not use our website or purchase our services.",
    ),
    TermSection(
      number: 2,
      title: "Our Role",
      icon: HugeIcons.strokeRoundedGlobe02,
      intro:
          "Fly MM Trip acts as a travel service facilitator, connecting customers with airlines, hotels, tour operators, visa service providers, and other travel suppliers. We do not own or operate airlines, hotels, or other third-party travel services. Therefore, Fly MM Trip shall not be held responsible for any errors, omissions, schedule changes, cancellations, service deficiencies, or operational issues caused by third-party suppliers.",
    ),
    TermSection(
      number: 3,
      title: "Booking Policy",
      icon: HugeIcons.strokeRoundedTicket01,
      intro:
          "All bookings are subject to the terms and conditions of the respective airline, hotel, tour operator, or travel supplier. Customers are responsible for providing accurate personal information, including names, passport details, dates of birth, and contact information. Any loss, additional charges, or travel disruption resulting from incorrect information provided by the customer shall be the sole responsibility of the customer.",
      note: "Bookings are considered confirmed only after full payment and confirmation from the respective supplier.",
    ),
    TermSection(
      number: 4,
      title: "Payment Policy",
      icon: HugeIcons.strokeRoundedCreditCard,
      intro:
          "By making a payment through Fly MM Trip, you authorize us to verify your identity and payment information to prevent unauthorized transactions. Your payment information may be shared with authorized payment gateways, banks, or financial institutions solely for transaction verification and processing.\n\nAccepted Payment Methods:",
      bullets: [
        "Bank Transfer",
        "Cash Payment (Office)",
        "bKash",
        "Nagad",
        "Credit / Debit Cards",
        "Other approved online payment gateways",
      ],
    ),
    TermSection(
      number: 5,
      title: "Refund Policy",
      icon: HugeIcons.strokeRoundedMoney01,
      intro: "Refund guidelines and reimbursement procedures:",
      bullets: [
        "Refunds are processed strictly according to the policies of the respective airline, hotel, or travel supplier.",
        "Approved refunds will be returned using the original payment method whenever possible.",
        "Refund processing generally takes between 15-30 working days, depending on the airline, supplier, bank, or payment gateway.",
        "Service charges and supplier-imposed penalties may be deducted from the refundable amount.",
      ],
    ),
    TermSection(
      number: 6,
      title: "Cancellation Policy",
      icon: HugeIcons.strokeRoundedCancel01,
      intro: "Cancellation terms and conditions:",
      bullets: [
        "Cancellation requests are subject to the applicable airline, hotel, or supplier policies.",
        "Non-refundable bookings cannot be refunded.",
        "No refunds will be provided for No-Show passengers unless permitted by the supplier's policy.",
        "Cancellation processing fees may apply.",
      ],
    ),
    TermSection(
      number: 7,
      title: "Customer Responsibility",
      icon: HugeIcons.strokeRoundedUserCheck01,
      intro: "Customers are solely responsible for:",
      bullets: [
        "Obtaining the required visas.",
        "Meeting immigration and entry requirements.",
        "Reviewing airline fare rules before purchasing tickets.",
        "Ensuring all travel information is accurate before ticket issuance.",
      ],
      note: "Fly MM Trip shall not be responsible for losses arising from incorrect or incomplete information provided by customers.",
    ),
    TermSection(
      number: 8,
      title: "No Liability",
      icon: HugeIcons.strokeRoundedAlert02,
      intro: "Fly MM Trip shall not be liable for:",
      bullets: [
        "Visa refusal or rejection",
        "Immigration denial",
        "Passport-related issues",
        "Incorrect or fraudulent documentation",
        "Flight delays or cancellations",
        "Airline schedule changes",
        "Lost baggage",
        "Missed connections",
        "Natural disasters",
        "Political unrest",
        "Government travel restrictions",
        "Force majeure events beyond our control",
      ],
    ),
    TermSection(
      number: 9,
      title: "Important Ticketing Guidelines",
      icon: HugeIcons.strokeRoundedPassport,
      intro: "Customers must ensure that:",
      bullets: [
        "The name on the booking exactly matches the passport.",
        "Name corrections after ticket issuance may not be permitted.",
        "Passport validity complies with the destination country's requirements (generally at least six months from the travel date where applicable).",
        "Airline fare rules regarding refunds, changes, baggage, and penalties are reviewed before purchase.",
        "Passport and visa copies are submitted when requested.",
      ],
      note: "Fly MM Trip is not responsible for ticketing issues resulting from incorrect customer information.",
    ),
    TermSection(
      number: 10,
      title: "Baggage Policy",
      icon: HugeIcons.strokeRoundedLuggage01,
      intro: "Baggage regulations and airline limits:",
      bullets: [
        "Baggage allowance varies by airline and ticket type.",
        "Excess baggage charges are determined by the respective airline.",
        "For connecting flights involving different airlines, passengers may need to collect and recheck baggage and pay any applicable excess baggage fees.",
      ],
    ),
    TermSection(
      number: 11,
      title: "Flight Schedule Changes",
      icon: HugeIcons.strokeRoundedAirplane01,
      intro:
          "Airlines may modify flight schedules, routes, aircraft, or departure times without prior notice.",
      note:
          "Fly MM Trip is not responsible for losses resulting from such changes but will make reasonable efforts to inform customers once notified by the airline or supplier.",
    ),
    TermSection(
      number: 12,
      title: "Service Delivery",
      icon: HugeIcons.strokeRoundedCheckmarkBadge01,
      intro:
          "Flight tickets are generally issued immediately after booking confirmation and successful payment. Hotel vouchers are issued after supplier confirmation. Visa processing timelines depend entirely on the respective embassy or consulate.",
    ),
    TermSection(
      number: 13,
      title: "After-Sales Support",
      icon: HugeIcons.strokeRoundedCustomerSupport,
      intro: "Fly MM Trip provides assistance with:",
      bullets: [
        "Customer support",
        "Ticket reissue requests",
        "Refund requests",
        "Flight changes",
        "Travel documentation guidance",
        "Emergency travel assistance",
        "Travel updates and notifications",
        "Promotional offers and travel deals",
      ],
    ),
    TermSection(
      number: 14,
      title: "Two-Factor Authentication (2FA)",
      icon: HugeIcons.strokeRoundedLockPassword,
      intro:
          "To improve account security, Fly MM Trip may offer or require Two-Factor Authentication (2FA). Customers are responsible for:",
      bullets: [
        "Verifying their registered email address.",
        "Protecting their login credentials and OTP codes.",
        "Maintaining the security of their account.",
      ],
      note: "Fly MM Trip shall not be liable for any loss resulting from a customer's failure to maintain account security.",
    ),
    TermSection(
      number: 15,
      title: "Privacy",
      icon: HugeIcons.strokeRoundedShield01,
      intro: "Customer information is collected solely for:",
      bullets: [
        "Booking and reservation purposes",
        "Payment processing",
        "Customer support",
        "Legal and regulatory compliance",
      ],
      note:
          "We do not sell or share personal information with third parties except where required to provide our services or comply with applicable laws.",
    ),
    TermSection(
      number: 16,
      title: "Service Charges",
      icon: HugeIcons.strokeRoundedCoins01,
      intro:
          "Additional service charges may apply for administrative services, including but not limited to:",
      feeTable: _serviceCharges,
      note: "Applicable fees will be communicated at the time of service and may be revised without prior notice.",
    ),
    TermSection(
      number: 17,
      title: "Governing Law",
      icon: HugeIcons.strokeRoundedDocumentCode,
      intro:
          "These Terms & Conditions shall be governed by and interpreted in accordance with the laws of the People's Republic of Bangladesh. Any disputes arising from the use of our services shall be subject to the exclusive jurisdiction of the competent courts of Bangladesh.",
    ),
    TermSection(
      number: 18,
      title: "Changes to These Terms",
      icon: HugeIcons.strokeRoundedEdit01,
      intro:
          "Fly MM Trip reserves the right to revise, amend, or update these Terms & Conditions at any time. Updated versions will be published on our platform.",
    ),
    TermSection(
      number: 19,
      title: "Acceptance",
      icon: HugeIcons.strokeRoundedCheckmarkCircle02,
      intro:
          "By booking, purchasing, or using any services provided by Fly MM Trip, you acknowledge that you have read, understood, and agreed to these Terms & Conditions in their entirety.",
      note: "Fly MM Trip - Terms & Conditions (v1.0)",
    ),
    TermSection(
      number: 20,
      title: "Need Assistance?",
      icon: HugeIcons.strokeRoundedCustomerService,
      intro:
          "If you have any questions regarding our Terms & Conditions, bookings, refunds, or travel policies, please contact our support team.",
      isContact: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    for (var term in _termsList) {
      _sectionKeys[term.number] = GlobalKey();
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
    return Icon(Icons.description_outlined, color: color, size: size);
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
      appBar: const CustomAppBar(title: "Terms & Conditions"),
      body: SafeArea(
        child: ValueListenableBuilder<String>(
          valueListenable: _searchQuery,
          builder: (context, query, _) {
            final filteredList = _termsList.where((term) {
              if (query.trim().isEmpty) return true;
              final q = query.toLowerCase();
              final title = term.title.toLowerCase();
              final intro = term.intro?.toLowerCase() ?? '';
              final bullets = term.bullets.join(' ').toLowerCase();
              final note = term.note?.toLowerCase() ?? '';
              return title.contains(q) || intro.contains(q) || bullets.contains(q) || note.contains(q);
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
                        SizedBox(height: 12.h),
                        _buildSearchBar(),
                        SizedBox(height: 6.h),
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
                        final term = filteredList[index];
                        return Padding(
                          key: _sectionKeys[term.number],
                          padding: EdgeInsets.only(bottom: 12.h),
                          child: _buildTermCard(term),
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
          colors: [
            AppColors.seed,
            AppColors.seed.withValues(alpha: 0.90),
            const Color(0xFFB91C1C),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [BoxShadow(color: AppColors.seed.withValues(alpha: 0.25), blurRadius: 10, offset: const Offset(0, 4))],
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
                  "Fly MM Trip - Terms & Conditions (v1.0)",
                  style: TextStyle(color: Colors.white, fontSize: 11.sp, fontWeight: FontWeight.w600, letterSpacing: 0.2),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            "Terms & Conditions",
            style: TextStyle(color: Colors.white, fontSize: 20.sp, fontWeight: FontWeight.w800, height: 1.2),
          ),
          SizedBox(height: 8.h),
          Text(
            "Before using any services provided by Fly MM Trip, please read these Terms & Conditions carefully. By accessing our platform, you agree to comply with these terms.",
            style: TextStyle(color: Colors.white.withValues(alpha: 0.95), fontSize: 12.5.sp, height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) => _searchQuery.value = val,
        decoration: InputDecoration(
          hintText: "Search Terms & Conditions...",
          hintStyle: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade400),
          prefixIcon: Icon(Icons.search_rounded, size: 20.sp, color: AppColors.seed),
          suffixIcon: ValueListenableBuilder<String>(
            valueListenable: _searchQuery,
            builder: (context, query, _) {
              if (query.isEmpty) return const SizedBox.shrink();
              return IconButton(
                icon: Icon(Icons.clear_rounded, size: 18.sp, color: Colors.grey.shade500),
                onPressed: () {
                  _searchController.clear();
                  _searchQuery.value = '';
                },
              );
            },
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        ),
      ),
    );
  }

  Widget _buildTermCard(TermSection term) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      padding: EdgeInsets.all(15.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 32.w,
                height: 32.w,
                decoration: BoxDecoration(
                  color: AppColors.seedLight,
                  borderRadius: BorderRadius.circular(9.r),
                  border: Border.all(color: AppColors.seed.withValues(alpha: 0.2)),
                ),
                child: Center(
                  child: Text(
                    term.number.toString().padLeft(2, '0'),
                    style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w800, color: AppColors.seed),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  term.title,
                  style: TextStyle(fontSize: 14.5.sp, fontWeight: FontWeight.w700, color: Colors.black87, height: 1.25),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Divider(height: 1, color: Colors.grey.shade100),
          SizedBox(height: 10.h),
          if (term.intro != null && term.intro!.isNotEmpty)
            Text(
              term.intro!,
              style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade800, height: 1.45),
            ),
          if (term.feeTable != null && term.feeTable!.isNotEmpty) _buildFeeTable(term.feeTable!),
          if (term.bullets.isNotEmpty) ...[
            SizedBox(height: 8.h),
            ...term.bullets.map((bullet) => _buildBulletPoint(bullet)),
          ],
          if (term.note != null && term.note!.isNotEmpty) ...[
            SizedBox(height: 10.h),
            _buildNoteBox(term.note!),
          ],
          if (term.isContact) ...[
            SizedBox(height: 12.h),
            _buildContactGrid(),
          ],
        ],
      ),
    );
  }

  Widget _buildFeeTable(List<ServiceChargeRow> rows) {
    return Container(
      margin: EdgeInsets.only(top: 10.h, bottom: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: Column(
          children: [
            Container(
              color: const Color(0xFFF1F5F9),
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Text(
                      "Ticket Category",
                      style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      "Void Fee",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      "Reissue Fee",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      "Refund Fee",
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            ...rows.asMap().entries.map((entry) {
              final idx = entry.key;
              final row = entry.value;
              return Container(
                color: idx.isEven ? Colors.white : const Color(0xFFF8FAFC),
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Text(
                        row.category,
                        style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w600, color: Colors.black87),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        row.voidFee,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w700, color: AppColors.seed),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        row.reissueFee,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w700, color: const Color(0xFF2563EB)),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        row.refundFee,
                        textAlign: TextAlign.right,
                        style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w700, color: const Color(0xFFDC2626)),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 7.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(top: 5.h),
            width: 5.w,
            height: 5.w,
            decoration: const BoxDecoration(color: AppColors.seed, shape: BoxShape.circle),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade800, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteBox(String note) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(11.w),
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
              style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w500, color: const Color(0xFF15803D), height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactGrid() {
    return Column(
      children: [
        _buildContactActionTile(
          icon: HugeIcons.strokeRoundedSmartPhone01,
          title: "Phone / Call",
          value: "01711343087",
          actionText: "Call Now",
          onTap: () => launchAppUrl(type: UrlLauncherType.phone, value: "01711343087"),
        ),
        SizedBox(height: 8.h),
        _buildContactActionTile(
          icon: HugeIcons.strokeRoundedCall02,
          title: "Hotline",
          value: "09617881182",
          actionText: "Call Now",
          onTap: () => launchAppUrl(type: UrlLauncherType.phone, value: "09617881182"),
        ),
        SizedBox(height: 8.h),
        _buildContactActionTile(
          icon: HugeIcons.strokeRoundedMail01,
          title: "Email",
          value: "support@aabrootravels.com",
          actionText: "Send Mail",
          onTap: () => launchAppUrl(type: UrlLauncherType.email, value: "support@aabrootravels.com"),
        ),
        SizedBox(height: 8.h),
        _buildContactActionTile(
          icon: HugeIcons.strokeRoundedWhatsapp,
          title: "WhatsApp",
          value: "01901929600",
          actionText: "Chat Now",
          accentColor: const Color(0xFF25D366),
          onTap: () => launchAppUrl(type: UrlLauncherType.whatsapp, value: "01901929600"),
        ),
      ],
    );
  }

  Widget _buildContactActionTile({
    required dynamic icon,
    required String title,
    required String value,
    required String actionText,
    required VoidCallback onTap,
    Color? accentColor,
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
            padding: EdgeInsets.all(7.w),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8.r)),
            child: _renderIcon(icon, size: 16.sp, color: color),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 10.5.sp, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 2.h),
                Text(
                  value,
                  style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w700, color: Colors.black87),
                ),
              ],
            ),
          ),
          _AnimatedCopyButton(text: value),
          SizedBox(width: 8.w),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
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
              "No Matching Terms Found",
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
              child: const Text("View All Terms"),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedCopyButton extends StatefulWidget {
  final String text;

  const _AnimatedCopyButton({required this.text});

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
