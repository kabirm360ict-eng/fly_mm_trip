import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/utilities/app_url_launcher.dart';
import '../../../../core/widgets/custom_app_bar.dart';

class ServiceFeeRow {
  final String category;
  final String voidFee;
  final String reissueFee;
  final String refundFee;

  const ServiceFeeRow({
    required this.category,
    required this.voidFee,
    required this.reissueFee,
    required this.refundFee,
  });
}

class CancellationRefundSection {
  final int number;
  final String title;
  final dynamic icon;
  final String? intro;
  final List<String> paragraphs;
  final List<String> bullets;
  final String? note;
  final bool isAlert;
  final bool isTable;
  final bool isContact;

  const CancellationRefundSection({
    required this.number,
    required this.title,
    this.icon,
    this.intro,
    this.paragraphs = const [],
    this.bullets = const [],
    this.note,
    this.isAlert = false,
    this.isTable = false,
    this.isContact = false,
  });
}

class CancellationRefundPolicyPage extends StatefulWidget {
  const CancellationRefundPolicyPage({super.key});

  @override
  State<CancellationRefundPolicyPage> createState() => _CancellationRefundPolicyPageState();
}

class _CancellationRefundPolicyPageState extends State<CancellationRefundPolicyPage> {
  final ValueNotifier<String> _searchQuery = ValueNotifier<String>('');
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _showScrollTop = ValueNotifier<bool>(false);

  final Map<int, GlobalKey> _sectionKeys = {};

  static const List<ServiceFeeRow> _serviceFees = [
    ServiceFeeRow(category: "International Tickets", voidFee: "300 Taka", reissueFee: "300 Taka", refundFee: "300 Taka"),
    ServiceFeeRow(category: "Domestic Tickets", voidFee: "100 Taka", reissueFee: "100 Taka", refundFee: "100 Taka"),
  ];

  static const List<CancellationRefundSection> _sections = [
    CancellationRefundSection(
      number: 1,
      title: "Cancellation and Refund Policy",
      icon: HugeIcons.strokeRoundedCancel01,
      bullets: [
        "Cancellation and refund are subject to the specific airline's refund policy, including applicable penalties, cancellation charges, or fees, which will be deducted from the customer balance. Airlines retain the right to amend their policies at any time.",
        "For any refund/cancellation/date change-related queries kindly email us at support@aabrootravels.com. Or you can raise your query directly on the support option on your portal. Any service of the following will only be processed after receiving approval from the customer.",
        "Refund requests must be submitted at least 72 hours before the scheduled departure if any customer wishes to cancel or reissue. Void requests must be submitted by 11:30 PM on the day of ticket issuance. Requests after this time will not qualify for voiding. Flights on the same calendar date will not be subject to the payment void policy.",
      ],
    ),
    CancellationRefundSection(
      number: 2,
      title: "Refund Processing Timeline",
      icon: HugeIcons.strokeRoundedClock01,
      bullets: [
        "Refund disbursement may take 3-4 weeks for completion.",
        "Refund amounts may vary depending on the type of fare, class, and terms set by the airline.",
      ],
    ),
    CancellationRefundSection(
      number: 3,
      title: "Fare Changes and Refunds",
      icon: HugeIcons.strokeRoundedMoney01,
      paragraphs: [
        "If airlines increase the fare during the booking period, the customer must pay the additional amount. If not, the paid amount will be refunded without any cancellation or void charges.",
        "Non-refundable flights, as defined by the airline, will not qualify for a refund.",
        "In case of a date change/re-issue of the ticket for a child who will be crossing the child age to adult (as per airline policy) on the new travel date, a new charge of the ticket will be the difference of airfare, plus a date change fee of an adult along with any other charges applicable as per airline policy.",
      ],
    ),
    CancellationRefundSection(
      number: 4,
      title: "LCC Carriers Policy",
      icon: HugeIcons.strokeRoundedAirplane01,
      intro: "Flights such as Indigo and Air Arabia are not subject to refunds or void.",
      bullets: [
        "Indigo Flights: No refunds will be applicable in case of passenger no-show.",
        "Air Arabia Tickets: Non-refundable and non-changeable.",
      ],
    ),
    CancellationRefundSection(
      number: 5,
      title: "Important Note",
      icon: HugeIcons.strokeRoundedAlert02,
      isAlert: true,
      bullets: [
        "In case of national emergencies, lockdowns, political unrest, natural disasters, etc., the standard refund policy may not be applicable.",
        "International check-in counters close 1.5 hours before flight time, and domestic check-in counters close 30 minutes before flight time.",
      ],
    ),
    CancellationRefundSection(
      number: 6,
      title: "Service Charges",
      icon: HugeIcons.strokeRoundedCreditCard,
      intro: "Additional service charges applied by Fly MM Trip for administrative processing:",
      isTable: true,
      note: "Applicable fees will be communicated at the time of service and may be revised without prior notice.",
    ),
    CancellationRefundSection(
      number: 7,
      title: "Need Help?",
      icon: HugeIcons.strokeRoundedCustomerService,
      intro: "For queries regarding cancellations, refunds, reissues, or date changes, our support team is ready to help:",
      isContact: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    for (var s in _sections) {
      _sectionKeys[s.number] = GlobalKey();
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
      appBar: const CustomAppBar(title: "Cancellation & Refund Policy"),
      body: SafeArea(
        child: ValueListenableBuilder<String>(
          valueListenable: _searchQuery,
          builder: (context, query, _) {
            final filteredList = _sections.where((s) {
              if (query.trim().isEmpty) return true;
              final q = query.toLowerCase();
              final title = s.title.toLowerCase();
              final intro = s.intro?.toLowerCase() ?? '';
              final paras = s.paragraphs.join(' ').toLowerCase();
              final bullets = s.bullets.join(' ').toLowerCase();
              final note = s.note?.toLowerCase() ?? '';
              return title.contains(q) || intro.contains(q) || paras.contains(q) || bullets.contains(q) || note.contains(q);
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
                        SizedBox(height: 8.h),
                      ],
                    ),
                  ),
                ),
                if (filteredList.isEmpty)
                  SliverFillRemaining(hasScrollBody: false, child: _buildEmptySearchState())
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 32.h),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final section = filteredList[index];
                        return Padding(
                          key: _sectionKeys[section.number],
                          padding: EdgeInsets.only(bottom: 12.h),
                          child: _buildSectionCard(section),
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
        boxShadow: [
          BoxShadow(color: AppColors.seed.withValues(alpha: 0.25), blurRadius: 10, offset: const Offset(0, 4)),
        ],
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
                  "Fly MM Trip Policy",
                  style: TextStyle(color: Colors.white, fontSize: 11.sp, fontWeight: FontWeight.w600, letterSpacing: 0.2),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            "Refund & Reissue Policy",
            style: TextStyle(color: Colors.white, fontSize: 20.sp, fontWeight: FontWeight.w800, height: 1.2),
          ),
          SizedBox(height: 8.h),
          Text(
            "Understanding our refund, reissue, and cancellation policies to help you make informed decisions about your bookings.",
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
          hintText: "Search refund & cancellation rules...",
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

  Widget _buildSectionCard(CancellationRefundSection section) {
    if (section.isAlert) {
      return Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFFDE68A), width: 1.2),
          boxShadow: [BoxShadow(color: const Color(0xFFD97706).withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        padding: EdgeInsets.all(15.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(8.r)),
                  child: Icon(Icons.warning_amber_rounded, size: 20.sp, color: const Color(0xFFD97706)),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    section.title,
                    style: TextStyle(fontSize: 14.5.sp, fontWeight: FontWeight.w800, color: const Color(0xFF92400E)),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            ...section.bullets.map((b) => _buildAlertBullet(b)),
          ],
        ),
      );
    }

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
                    section.number.toString().padLeft(2, '0'),
                    style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w800, color: AppColors.seed),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  section.title,
                  style: TextStyle(fontSize: 14.5.sp, fontWeight: FontWeight.w700, color: Colors.black87, height: 1.25),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Divider(height: 1, color: Colors.grey.shade100),
          SizedBox(height: 10.h),
          if (section.intro != null) ...[
            Text(
              section.intro!,
              style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade800, height: 1.45),
            ),
            SizedBox(height: 8.h),
          ],
          if (section.paragraphs.isNotEmpty)
            ...section.paragraphs.map(
              (p) => Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: Text(
                  p,
                  style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade800, height: 1.45),
                ),
              ),
            ),
          if (section.bullets.isNotEmpty) ...section.bullets.map((b) => _buildBulletPoint(b)),
          if (section.isTable) _buildServiceChargeTable(),
          if (section.note != null) ...[
            SizedBox(height: 8.h),
            _buildNoteBox(section.note!),
          ],
          if (section.isContact) ...[
            SizedBox(height: 10.h),
            _buildContactGrid(),
          ],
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

  Widget _buildAlertBullet(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(top: 6.h),
            width: 5.w,
            height: 5.w,
            decoration: const BoxDecoration(color: Color(0xFFD97706), shape: BoxShape.circle),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 12.sp, color: const Color(0xFF78350F), height: 1.45, fontWeight: FontWeight.w500),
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

  Widget _buildServiceChargeTable() {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8.h),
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
            ..._serviceFees.asMap().entries.map((entry) {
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

  Widget _buildContactGrid() {
    return Column(
      children: [
        _buildContactTile(
          icon: HugeIcons.strokeRoundedMail01,
          title: "Email Support",
          value: "support@aabrootravels.com",
          actionText: "Send Mail",
          onTap: () => launchAppUrl(type: UrlLauncherType.email, value: "support@aabrootravels.com"),
        ),
        SizedBox(height: 8.h),
        _buildContactTile(
          icon: HugeIcons.strokeRoundedCall02,
          title: "Hotline",
          value: "+8809643557788",
          actionText: "Call Now",
          onTap: () => launchAppUrl(type: UrlLauncherType.phone, value: "+8809643557788"),
        ),
        SizedBox(height: 8.h),
        _buildContactTile(
          icon: HugeIcons.strokeRoundedWhatsapp,
          title: "Mobile / WhatsApp",
          value: "01901929600",
          actionText: "Chat Now",
          accentColor: const Color(0xFF25D366),
          onTap: () => launchAppUrl(type: UrlLauncherType.whatsapp, value: "01901929600"),
        ),
      ],
    );
  }

  Widget _buildContactTile({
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
                Text(title, style: TextStyle(fontSize: 10.5.sp, color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
                SizedBox(height: 2.h),
                Text(value, style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w700, color: Colors.black87)),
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
              child: Text(actionText, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w700, color: Colors.white)),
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
