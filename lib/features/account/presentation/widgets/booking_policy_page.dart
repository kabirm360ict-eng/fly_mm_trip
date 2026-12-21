import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/utilities/app_url_launcher.dart';
import '../../../../core/widgets/custom_app_bar.dart';

class BookingPolicyItem {
  final int number;
  final String title;
  final dynamic icon;
  final String description;
  final List<String> bullets;
  final String? note;
  final String? example;
  final bool isWarning;

  const BookingPolicyItem({
    required this.number,
    required this.title,
    this.icon,
    required this.description,
    this.bullets = const [],
    this.note,
    this.example,
    this.isWarning = false,
  });
}

class BookingPolicyPage extends StatefulWidget {
  const BookingPolicyPage({super.key});

  @override
  State<BookingPolicyPage> createState() => _BookingPolicyPageState();
}

class _BookingPolicyPageState extends State<BookingPolicyPage> {
  final ValueNotifier<String> _searchQuery = ValueNotifier<String>('');
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _showScrollTop = ValueNotifier<bool>(false);

  final Map<int, GlobalKey> _sectionKeys = {};

  static const List<BookingPolicyItem> _policyItems = [
    BookingPolicyItem(
      number: 1,
      title: "Churning",
      icon: HugeIcons.strokeRoundedRefresh,
      description:
          "Segments that are repeatedly cancelled and rebooked to circumvent ticketing time limits or to meet GDS productivity are considered churning bookings. The threshold for churning (repeatedly cancelled and rebooked) is three (3). So, ADM charges are applied as of the 04th.",
      isWarning: true,
    ),
    BookingPolicyItem(
      number: 2,
      title: "Ticketing Time Limits (TTL)",
      icon: HugeIcons.strokeRoundedClock01,
      description:
          "A date and time deadline will be provided in the PNR. Customer should either issue a ticket or cancel the booking before the TTL. Un-ticketed bookings at the time limit will be cancelled by Airlines. Please note that airlines may change or expire their fares at any time. Fly MM Trip will not be liable for such changes.",
    ),
    BookingPolicyItem(
      number: 3,
      title: "Fake / Fictitious Names",
      icon: HugeIcons.strokeRoundedUserBlock01,
      description:
          "Booking will be checked to determine if it is with a genuine name or a fake/fictitious name. Airlines will cancel all bookings containing definite fake/fictitious names.",
      isWarning: true,
    ),
    BookingPolicyItem(
      number: 4,
      title: "High Cancellation",
      icon: HugeIcons.strokeRoundedCancel01,
      description:
          "A cancellation rate of more than 60% for international routes and 50% for domestic route of the bookings for flights departing within the month will be considered as high cancellation.",
    ),
    BookingPolicyItem(
      number: 5,
      title: "Duplicate Booking",
      icon: HugeIcons.strokeRoundedCopy01,
      description:
          "Each PNR will be checked for duplicate booking for the same passenger and/or same route and same date. Duplicate un-ticketed bookings will be cancelled by the airlines.",
      isWarning: true,
    ),
    BookingPolicyItem(
      number: 6,
      title: "Inadequate Contact Address",
      icon: HugeIcons.strokeRoundedSmartPhone01,
      description:
          "Passenger's contact address is a mandatory element to create a PNR. So, all sorts of contact like Phone no, Mobile no, e-mail address etc. of a customer as well as a passenger for both ends are to be available in the booking. If any important information related to the journey could not be communicated with the passenger due to inadequacy of contact information, the concerned agencies will be held responsible for that.",
    ),
    BookingPolicyItem(
      number: 7,
      title: "Impossible Journey",
      icon: HugeIcons.strokeRoundedAirplane01,
      description:
          "Bookings will be checked for segments where the passenger is due for departure on the same date but on a different route/destination. Airlines will cancel un-ticketed bookings and send a warning for ticketed bookings.",
      isWarning: true,
    ),
    BookingPolicyItem(
      number: 8,
      title: "Test / Training PNRs",
      icon: HugeIcons.strokeRoundedSettings02,
      description:
          "Booking will be checked to determine if it is a booking created by a Customer purely for test/training purposes. Airlines will cancel all test/training bookings.",
    ),
    BookingPolicyItem(
      number: 9,
      title: "No-Show",
      icon: HugeIcons.strokeRoundedAlertCircle,
      description:
          "A No-Show occurs when a passenger misses the flight or when a travel customer fails to cancel a booking either ticketed or un-ticketed but not required by the passenger which eventually leads to spoilage of inventory. Airlines will cancel all subsequent segments followed by the No Show segment. Requirement of cancelling the No-show passenger may vary from 24 to 72 hours prior to flight, check with the specific airlines for specifications.",
      note: "Requirement of cancelling the No-show passenger may vary from 24 to 72 hours prior to flight. Always check airline specific rules.",
    ),
    BookingPolicyItem(
      number: 10,
      title: "Waitlisted Bookings",
      icon: HugeIcons.strokeRoundedHourglass,
      description:
          "Customer must cancel and remove all WL/HL segments at least 72 hours before flight departure. Airlines will cancel all un-ticketed waitlisted booking 72 hours prior to departure including any confirmed segment followed by the waitlisted segment.",
    ),
    BookingPolicyItem(
      number: 11,
      title: "Minimum Connecting Time (MCT)",
      icon: HugeIcons.strokeRoundedClock02,
      description:
          "Customers must not create a booking that violates the MCT requirements. Airlines will inspect and cancel all un-ticketed violations detected bookings and send a warning for ticketed bookings.",
    ),
    BookingPolicyItem(
      number: 12,
      title: "Duplicate Ticket",
      icon: HugeIcons.strokeRoundedTicket02,
      description:
          "Airlines will check for instances where the same ticket number has been used on more than one booking and will send a warning to the issuing customer.",
    ),
    BookingPolicyItem(
      number: 13,
      title: "Scheduled Payment Ticketed PNRs",
      icon: HugeIcons.strokeRoundedCreditCard,
      description:
          "Airlines will check for PNRs with multiple/group names and ticket numbers. If tickets have not been issued for all names, a warning will be sent to the customer and if no action is observed, then airlines will split the PNR and cancel all unticketed passengers.",
    ),
    BookingPolicyItem(
      number: 14,
      title: "Inactive Segments",
      icon: HugeIcons.strokeRoundedDelete02,
      description:
          "Customers must promptly remove all unwanted segments with status codes HX, UN. All inactive segments with the above status codes that are not removed 72 hours prior to departure will be treated as violations.",
    ),
    BookingPolicyItem(
      number: 15,
      title: "APIS Violation",
      icon: HugeIcons.strokeRoundedPassport,
      description: "It is an IATA mandatory requirement that the following information must be included in the PNR for the international journey:",
      bullets: ["Form of Identification (FOID)", "Date of Birth (DOB)", "Gender", "Others (Contact, Passport validity)"],
      note: "Airlines will inspect and send a warning for booking with incomplete information and finally missing APIS PNR may also be cancelled.",
      isWarning: true,
    ),
    BookingPolicyItem(
      number: 16,
      title: "Group Bookings",
      icon: HugeIcons.strokeRoundedUserGroup,
      description:
          "Conditions specified in the airline's group contract/policy will be audited, if any violation is detected action will be taken accordingly.",
    ),
    BookingPolicyItem(
      number: 17,
      title: "Hidden Group",
      icon: HugeIcons.strokeRoundedViewOffSlash,
      description:
          "Airlines will also check across multiple individual bookings for a large group from the same customer and a warning will be sent to the concerned agencies.",
    ),
    BookingPolicyItem(
      number: 18,
      title: "Passive Bookings",
      icon: HugeIcons.strokeRoundedLayers01,
      description:
          "An acceptable passive segment is a segment entered into a GDS for the purpose of ticketing and must be cancelled immediately after the issuance of a ticket. It must match with an existing booking. GDS subscribers must use claim PNR functionality instead of passive segments. So, the creation of passive segments is not permitted. Industry standards require that passive segments be used \"for the purpose of ticketing\" only after a booking has been made in an airline's inventory system. Airlines do not allow passive segments to be used for other reasons, including the following:",
      bullets: ["To satisfy GDS productivity requirements", "To circumvent fare rules"],
    ),
    BookingPolicyItem(
      number: 19,
      title: "Invalid Name Changes",
      icon: HugeIcons.strokeRoundedEdit02,
      description:
          "Name changes are not permitted on reservations unless for the purpose of correcting a misspelling of the passenger's name. Contact the Central Reservation Control of Airlines for assistance with misspellings to avoid cancellation of space.",
    ),
    BookingPolicyItem(
      number: 20,
      title: "Coupon Sequence",
      icon: HugeIcons.strokeRoundedRoute01,
      description:
          "The passenger must travel as per sequence of coupon and itineraries shown in his ticket. Sequence break journey is strongly prohibited by Airlines.",
      isWarning: true,
    ),
    BookingPolicyItem(
      number: 21,
      title: "Proper Ticket",
      icon: HugeIcons.strokeRoundedTicket01,
      description: "Customers must not issue a single sector ticket against a return sector booking for a visit visa passenger.",
    ),
    BookingPolicyItem(
      number: 22,
      title: "OD or POC Violation",
      icon: HugeIcons.strokeRoundedAlert02,
      description:
          "Booking and ticketing will be as per the available dedicated RBD that has been assigned by the airline for a selected OD according to the sequence of the journey. However, any manipulation of the segments in a booking to bypass the OD availability to gain access to a lower booking class is considered an OD or POC violation.",
      example:
          "In Emirates Airlines: A flight from Dhaka (DAC) to Singapore (SIN) via Dubai (DXB) is booked and the DXB-SIN segment is cancelled will be treated as OD or POC violation and the customer will be sent an ADM by the airlines.",
      isWarning: true,
    ),
    BookingPolicyItem(
      number: 23,
      title: "PNR Restriction",
      icon: HugeIcons.strokeRoundedShield01,
      description:
          "Sharing PNR from foreign customer PCC to take advantage of the difference of fare or conversion rate or any other reason is strictly prohibited. Any ADM resulting from such actions will be the sole responsibility of customer.",
      isWarning: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    for (var policy in _policyItems) {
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
    return Icon(Icons.bookmark_outline_rounded, color: color, size: size);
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
      appBar: const CustomAppBar(title: "Booking Policy"),
      body: SafeArea(
        child: ValueListenableBuilder<String>(
          valueListenable: _searchQuery,
          builder: (context, query, _) {
            final filteredList = _policyItems.where((policy) {
              if (query.trim().isEmpty) return true;
              final q = query.toLowerCase();
              final title = policy.title.toLowerCase();
              final desc = policy.description.toLowerCase();
              final bullets = policy.bullets.join(' ').toLowerCase();
              final note = policy.note?.toLowerCase() ?? '';
              final ex = policy.example?.toLowerCase() ?? '';
              return title.contains(q) || desc.contains(q) || bullets.contains(q) || note.contains(q) || ex.contains(q);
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
                        SizedBox(height: 12.h),
                        _buildIntroCard(),
                        SizedBox(height: 14.h),
                        Row(
                          children: [
                            Container(
                              width: 4.w,
                              height: 16.h,
                              decoration: BoxDecoration(color: AppColors.seed, borderRadius: BorderRadius.circular(2.r)),
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              "Common Booking Policies Practised By Airlines",
                              style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w700, color: Colors.black87),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                      ],
                    ),
                  ),
                ),
                if (filteredList.isEmpty)
                  SliverFillRemaining(hasScrollBody: false, child: _buildEmptySearchState())
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 16.h),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final policy = filteredList[index];
                        return Padding(
                          key: _sectionKeys[policy.number],
                          padding: EdgeInsets.only(bottom: 12.h),
                          child: _buildPolicyCard(policy),
                        );
                      }, childCount: filteredList.length),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildNoticeBox(),
                        SizedBox(height: 16.h),
                        _buildContactCard(),
                      ],
                    ),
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
          colors: [AppColors.seed, AppColors.seed.withValues(alpha: 0.90), const Color(0xFFB91C1C)],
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
                  "IATA 850m Compliant",
                  style: TextStyle(color: Colors.white, fontSize: 11.sp, fontWeight: FontWeight.w600, letterSpacing: 0.2),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            "Fly MM Trip GDS Booking Policy",
            style: TextStyle(color: Colors.white, fontSize: 19.sp, fontWeight: FontWeight.w800, height: 1.25),
          ),
          SizedBox(height: 8.h),
          Text(
            "By initiating a payment on this site, you are explicitly in accordance with IATA resolution 850m (Passenger customer Conference Resolutions Manual). Given below is the ADM Policy which shall be applied by the airlines available on Fly MM Trip.",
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
          hintText: "Search policies (e.g. Churning, TTL, No-Show...)",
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

  Widget _buildIntroCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(7.w),
                decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(8.r)),
                child: _renderIcon(HugeIcons.strokeRoundedInformationCircle, size: 18.sp, color: const Color(0xFF2563EB)),
              ),
              SizedBox(width: 10.w),
              Text(
                "INTRODUCTION",
                style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w800, color: const Color(0xFF1E293B)),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            "An customer debit memo (ADM) is a way for an airline to collect money from a customer for a mistake or a difference in the ticket price. ADMs are also used to adjust or correct the money that customers report for the tickets they sell or request. ADMs are a common accounting tool for airlines and customers to settle their transactions. To reduce the amount of ADM, it is recommended that agencies go through the booking policies and the ADM policies of the airlines they are ticketing from.",
            style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade800, height: 1.48),
          ),
        ],
      ),
    );
  }

  Widget _buildPolicyCard(BookingPolicyItem policy) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: policy.isWarning ? const Color(0xFFFEE2E2) : Colors.grey.shade200, width: policy.isWarning ? 1.2 : 1),
        boxShadow: [
          BoxShadow(
            color: policy.isWarning ? const Color(0xFFEF4444).withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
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
                  color: policy.isWarning ? const Color(0xFFFEF2F2) : AppColors.seedLight,
                  borderRadius: BorderRadius.circular(9.r),
                  border: Border.all(
                    color: policy.isWarning ? const Color(0xFFF87171).withValues(alpha: 0.3) : AppColors.seed.withValues(alpha: 0.2),
                  ),
                ),
                child: Center(
                  child: Text(
                    policy.number.toString().padLeft(2, '0'),
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w800,
                      color: policy.isWarning ? const Color(0xFFDC2626) : AppColors.seed,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  policy.title,
                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700, color: Colors.black87, height: 1.25),
                ),
              ),
              if (policy.isWarning)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                  decoration: BoxDecoration(color: const Color(0xFFFEF2F2), borderRadius: BorderRadius.circular(6.r)),
                  child: Text(
                    "STRICT",
                    style: TextStyle(fontSize: 9.5.sp, fontWeight: FontWeight.w800, color: const Color(0xFFDC2626)),
                  ),
                ),
            ],
          ),
          SizedBox(height: 10.h),
          Divider(height: 1, color: Colors.grey.shade100),
          SizedBox(height: 10.h),
          Text(
            policy.description,
            style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade800, height: 1.45),
          ),
          if (policy.bullets.isNotEmpty) ...[SizedBox(height: 8.h), ...policy.bullets.map((b) => _buildBulletPoint(b))],
          if (policy.example != null) ...[SizedBox(height: 10.h), _buildExampleBox(policy.example!)],
          if (policy.note != null) ...[SizedBox(height: 10.h), _buildNoteBox(policy.note!)],
        ],
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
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
              style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade800, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExampleBox(String example) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(11.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline_rounded, size: 16.sp, color: const Color(0xFFD97706)),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              example,
              style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w500, color: const Color(0xFF92400E), height: 1.42),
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

  Widget _buildNoticeBox() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFFED7AA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: const Color(0xFFEA580C), size: 20.sp),
              SizedBox(width: 8.w),
              Text(
                "Important ADM Liability Notice",
                style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w700, color: const Color(0xFF9A3412)),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            "Even without the reasons specified above, an Customer debit memo (ADM) can be issued by airlines in case of policy violations by the customer. Please adhere to the specific airline booking policy to avoid ADMs.\n\nANY ADM received by a customer is the sole responsibility of the customer. Fly MM Trip will not take any responsibility for any bookings made by the customers.",
            style: TextStyle(fontSize: 12.sp, color: const Color(0xFF7C2D12), height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10.r)),
                child: _renderIcon(HugeIcons.strokeRoundedCustomerService, size: 20.sp, color: AppColors.seed),
              ),
              SizedBox(width: 12.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Need Assistance with GDS Policies?",
                    style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700, color: Colors.black87),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    "Our support team is available 24/7",
                    style: TextStyle(fontSize: 11.5.sp, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 14.h),
          Divider(height: 1, color: Colors.grey.shade100),
          SizedBox(height: 14.h),
          _buildContactTile(
            icon: HugeIcons.strokeRoundedMail01,
            title: "Support Email",
            value: "support@aabrootravels.com",
            actionText: "Send Mail",
            onTap: () => launchAppUrl(type: UrlLauncherType.email, value: "support@aabrootravels.com"),
          ),
          SizedBox(height: 8.h),
          _buildContactTile(
            icon: HugeIcons.strokeRoundedCall02,
            title: "Support Hotline",
            value: "09617881182",
            actionText: "Call Now",
            onTap: () => launchAppUrl(type: UrlLauncherType.phone, value: "09617881182"),
          ),
          SizedBox(height: 8.h),
          _buildContactTile(
            icon: HugeIcons.strokeRoundedWhatsapp,
            title: "WhatsApp",
            value: "01901929600",
            actionText: "Chat Now",
            accentColor: const Color(0xFF25D366),
            onTap: () => launchAppUrl(type: UrlLauncherType.whatsapp, value: "01901929600"),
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
