import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../../../../core/utilities/app_url_launcher.dart';
import '../../../../core/widgets/custom_app_bar.dart';

class BookingPolicyItem {
  final int number;
  final String title;
  final String description;
  final List<String> bullets;
  final String? example;

  const BookingPolicyItem({
    required this.number,
    required this.title,
    required this.description,
    this.bullets = const [],
    this.example,
  });
}

class BookingPolicyPage extends StatefulWidget {
  const BookingPolicyPage({super.key});

  @override
  State<BookingPolicyPage> createState() => _BookingPolicyPageState();
}

class _BookingPolicyPageState extends State<BookingPolicyPage> {
  static const String _supportEmail = 'info@flymmtrip.com';
  static const String _supportPhone = '+8801329718450';

  final ValueNotifier<String> _searchQuery = ValueNotifier<String>('');
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _showScrollTop = ValueNotifier<bool>(false);

  static const List<BookingPolicyItem> _policies = [
    BookingPolicyItem(
      number: 1,
      title: 'Churning',
      description:
          'Segments that are repeatedly cancelled and rebooked to circumvent ticketing time limits or to meet GDS productivity are considered churning bookings. The threshold for churning is three (3). ADM charges are applied as of the 4th instance.',
    ),
    BookingPolicyItem(
      number: 2,
      title: 'Ticketing Time Limits (TTL)',
      description:
          'A date and time deadline will be provided in the PNR. Customers should either issue a ticket or cancel the booking before the TTL. Un-ticketed bookings at the time limit will be cancelled by airlines. Please note that airlines may change or expire their fares at any time. Flymmtrip Travels will not be liable for such changes.',
    ),
    BookingPolicyItem(
      number: 3,
      title: 'Fake / Fictitious Names',
      description:
          'Bookings will be checked to determine whether they contain a genuine name or a fake/fictitious name. Airlines will cancel all bookings containing definite fake or fictitious names.',
    ),
    BookingPolicyItem(
      number: 4,
      title: 'High Cancellation',
      description:
          'A cancellation rate of more than 60% for international routes and 50% for domestic routes of bookings for flights departing within the month will be considered as high cancellation.',
    ),
    BookingPolicyItem(
      number: 5,
      title: 'Duplicate Booking',
      description:
          'Each PNR will be checked for duplicate bookings for the same passenger and/or same route and same date. Duplicate un-ticketed bookings will be cancelled by the airlines.',
    ),
    BookingPolicyItem(
      number: 6,
      title: 'Inadequate Contact Address',
      description:
          "The passenger's contact address is a mandatory element to create a PNR. All contact details such as phone number, mobile number, and email address for both ends must be available in the booking. If any important journey information cannot be communicated due to inadequate contact details, the concerned party will be held responsible.",
    ),
    BookingPolicyItem(
      number: 7,
      title: 'Impossible Journey',
      description:
          'Bookings will be checked for segments where the passenger is due for departure on the same date on a different route or destination. Airlines will cancel un-ticketed bookings and send a warning for ticketed bookings.',
    ),
    BookingPolicyItem(
      number: 8,
      title: 'Test / Training PNRs',
      description:
          'Bookings will be checked to determine if they were created purely for test or training purposes. Airlines will cancel all test/training bookings.',
    ),
    BookingPolicyItem(
      number: 9,
      title: 'No-Show',
      description:
          'A No-Show occurs when a passenger misses the flight or fails to cancel a booking (ticketed or un-ticketed) that is no longer required, leading to spoilage of inventory. Airlines will cancel all subsequent segments following the No-Show segment. Cancellation requirements may vary from 24 to 72 hours prior to departure — check with the specific airline.',
    ),
    BookingPolicyItem(
      number: 10,
      title: 'Waitlisted Bookings',
      description:
          'Customers must cancel and remove all WL/HL segments at least 72 hours before flight departure. Airlines will cancel all un-ticketed waitlisted bookings 72 hours prior to departure, including any confirmed segment following the waitlisted segment.',
    ),
    BookingPolicyItem(
      number: 11,
      title: 'Minimum Connecting Time (MCT)',
      description:
          'Customers must not create a booking that violates MCT requirements. Airlines will inspect and cancel all un-ticketed violations and send a warning for ticketed bookings.',
    ),
    BookingPolicyItem(
      number: 12,
      title: 'Duplicate Ticket',
      description:
          'Airlines will check for instances where the same ticket number has been used on more than one booking and will send a warning to the issuing customer.',
    ),
    BookingPolicyItem(
      number: 13,
      title: 'Scheduled Payment Ticketed PNRs',
      description:
          'Airlines will check for PNRs with multiple/group names and ticket numbers. If tickets have not been issued for all names, a warning will be sent; if no action is taken, airlines will split the PNR and cancel all unticketed passengers.',
    ),
    BookingPolicyItem(
      number: 14,
      title: 'Inactive Segments',
      description:
          'Customers must promptly remove all unwanted segments with status codes HX or UN. All inactive segments with those status codes not removed 72 hours prior to departure will be treated as violations.',
    ),
    BookingPolicyItem(
      number: 15,
      title: 'APIS Violation',
      description:
          'It is an IATA mandatory requirement that the following information be included in the PNR for international journeys. Airlines will send a warning for incomplete information and may cancel PNRs missing APIS data:',
      bullets: [
        'Form of Identification (FOID)',
        'Date of Birth (DOB)',
        'Gender',
        'Others',
      ],
    ),
    BookingPolicyItem(
      number: 16,
      title: 'Group Bookings',
      description:
          "Conditions specified in the airline's group contract/policy will be audited. If any violation is detected, action will be taken accordingly.",
    ),
    BookingPolicyItem(
      number: 17,
      title: 'Hidden Group',
      description:
          'Airlines will also check across multiple individual bookings for a large group from the same customer and will send a warning to the concerned agencies.',
    ),
    BookingPolicyItem(
      number: 18,
      title: 'Passive Bookings',
      description:
          'An acceptable passive segment is entered into a GDS solely for ticketing and must be cancelled immediately after ticket issuance. It must match an existing booking. GDS subscribers must use claim PNR functionality instead of passive segments. Airlines do not allow passive segments for other reasons, including:',
      bullets: [
        'To satisfy GDS productivity requirements',
        'To circumvent fare rules',
      ],
    ),
    BookingPolicyItem(
      number: 19,
      title: 'Invalid Name Changes',
      description:
          "Name changes are not permitted on reservations unless for correcting a misspelling of the passenger's name. Contact the Central Reservation Control of the airline for assistance with misspellings to avoid cancellation of space.",
    ),
    BookingPolicyItem(
      number: 20,
      title: 'Coupon Sequence',
      description:
          'The passenger must travel according to the sequence of coupons and itineraries shown in the ticket. Sequence break journeys are strongly prohibited by airlines.',
    ),
    BookingPolicyItem(
      number: 21,
      title: 'Proper Ticket',
      description:
          'Customers must not issue a single sector ticket against a return sector booking for a visit visa passenger.',
    ),
    BookingPolicyItem(
      number: 22,
      title: 'OD or POC Violation',
      description:
          'Booking and ticketing must follow the dedicated RBD assigned by the airline for the selected OD according to journey sequence. Manipulating segments to bypass OD availability and gain access to a lower booking class is considered an OD or POC violation.',
      example:
          'In Emirates Airlines, booking Dhaka (DAC) to Singapore (SIN) via Dubai (DXB) and cancelling the DXB–SIN segment will be treated as an OD/POC violation and an ADM will be issued.',
    ),
    BookingPolicyItem(
      number: 23,
      title: 'PNR Restriction',
      description:
          'Sharing a PNR from a foreign customer PCC to take advantage of fare or conversion rate differences, or for any other reason, is strictly prohibited. Any ADM resulting from such actions will be the sole responsibility of the customer.',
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
    _searchController.dispose();
    _searchQuery.dispose();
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
      appBar: const CustomAppBar(title: 'Booking Policy'),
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
      body: Column(
        children: [
          // Compact Search Bar
          Container(
            color: AppColors.surface,
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.scaffoldBg,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: AppColors.border, width: 1.0),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => _searchQuery.value = val,
                style: GoogleFonts.montserrat(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Search policy clauses...',
                  hintStyle: GoogleFonts.montserrat(fontSize: 12.5.sp, color: AppColors.textSecondary),
                  prefixIcon: Icon(Icons.search_rounded, size: 20.sp, color: AppColors.textSecondary),
                  suffixIcon: ValueListenableBuilder<String>(
                    valueListenable: _searchQuery,
                    builder: (context, query, _) {
                      if (query.isEmpty) return const SizedBox.shrink();
                      return IconButton(
                        icon: Icon(Icons.clear_rounded, size: 18.sp, color: AppColors.textSecondary),
                        onPressed: () {
                          _searchController.clear();
                          _searchQuery.value = '';
                        },
                      );
                    },
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                ),
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.borderLight),

          // Scrollable Policy Body
          Expanded(
            child: ValueListenableBuilder<String>(
              valueListenable: _searchQuery,
              builder: (context, query, _) {
                final q = query.trim().toLowerCase();
                final filtered = q.isEmpty
                    ? _policies
                    : _policies.where((item) {
                        final hay =
                            '${item.number} ${item.title} ${item.description} ${item.bullets.join(' ')} ${item.example ?? ''}'.toLowerCase();
                        return hay.contains(q);
                      }).toList();

                return SingleChildScrollView(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 36.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (q.isEmpty) ...[
                        _buildHeroIntroCard(),
                        SizedBox(height: 14.h),
                        _buildIntroductionCard(),
                        SizedBox(height: 20.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'COMMON AIRLINE POLICIES',
                                style: GoogleFonts.montserrat(
                                  fontSize: 10.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textSecondary,
                                  letterSpacing: 0.9,
                                ),
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                              decoration: BoxDecoration(
                                color: AppColors.seedLight,
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: Text(
                                '${_policies.length} clauses',
                                style: GoogleFonts.montserrat(
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.seed,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                      ] else ...[
                        Padding(
                          padding: EdgeInsets.only(bottom: 10.h),
                          child: Text(
                            '${filtered.length} result${filtered.length == 1 ? '' : 's'} found',
                            style: GoogleFonts.montserrat(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],

                      if (filtered.isEmpty)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 48.h),
                          child: Column(
                            children: [
                              Icon(Icons.search_off_rounded, size: 40.sp, color: AppColors.textSecondary),
                              SizedBox(height: 10.h),
                              Text(
                                'No matching policy found',
                                style: GoogleFonts.montserrat(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'Try searching with a different keyword.',
                                style: GoogleFonts.montserrat(
                                  fontSize: 12.sp,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ...filtered.map(
                          (item) => Padding(
                            padding: EdgeInsets.only(bottom: 10.h),
                            child: _buildPolicyCard(item),
                          ),
                        ),

                      if (q.isEmpty) ...[
                        SizedBox(height: 10.h),
                        _buildAdmNoticeCard(),
                        SizedBox(height: 16.h),
                        _buildSupportCard(),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroIntroCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.heroDarkStart, AppColors.heroDarkEnd],
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.09,
              child: Image.asset(AppImages.bg, fit: BoxFit.cover),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.95, -0.9),
                  radius: 1.1,
                  colors: [AppColors.seed.withValues(alpha: 0.25), Colors.transparent],
                ),
              ),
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
                    'IATA RESOLUTION 850m',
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
                  'Flymmtrip Travels\nGDS Booking Policy',
                  style: GoogleFonts.montserrat(
                    color: AppColors.surface,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w800,
                    height: 1.18,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'By initiating a payment on this platform, you agree to IATA Resolution 850m and the ADM Policy applied by airlines available on Flymmtrip Travels.',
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

  Widget _buildIntroductionCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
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
              Icon(Icons.info_outline_rounded, color: AppColors.seed, size: 18.sp),
              SizedBox(width: 8.w),
              Text(
                'INTRODUCTION',
                style: GoogleFonts.montserrat(
                  color: AppColors.textPrimary,
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            'A customer debit memo (ADM) is a way for an airline to collect money from a customer for a mistake or a difference in the ticket price. ADMs are also used to adjust or correct the money reported for tickets sold or requested, serving as a standard accounting tool to settle transactions. To reduce ADMs, please review the booking and ADM policies of the respective airlines.',
            style: GoogleFonts.montserrat(
              color: AppColors.textSecondary,
              fontSize: 12.sp,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPolicyCard(BookingPolicyItem item) {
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
            crossAxisAlignment: CrossAxisAlignment.center,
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
                  item.number.toString().padLeft(2, '0'),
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
                  item.title,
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
          SizedBox(height: 10.h),
          Text(
            item.description,
            style: GoogleFonts.montserrat(
              color: AppColors.textSecondary,
              fontSize: 12.sp,
              height: 1.48,
            ),
          ),
          if (item.bullets.isNotEmpty) ...[
            SizedBox(height: 8.h),
            ...item.bullets.map(
              (b) => Padding(
                padding: EdgeInsets.only(bottom: 4.h),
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
          if (item.example != null) ...[
            SizedBox(height: 10.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(11.w),
              decoration: BoxDecoration(
                color: AppColors.scaffoldBg,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: AppColors.borderLight, width: 1.0),
              ),
              child: RichText(
                text: TextSpan(
                  style: GoogleFonts.montserrat(
                    color: AppColors.textSecondary,
                    fontSize: 11.5.sp,
                    height: 1.42,
                  ),
                  children: [
                    TextSpan(
                      text: 'Example: ',
                      style: GoogleFonts.montserrat(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(text: item.example),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAdmNoticeCard() {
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
          Icon(Icons.warning_amber_rounded, color: AppColors.seed, size: 20.sp),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ADM Responsibility Notice',
                  style: GoogleFonts.montserrat(
                    color: AppColors.seed,
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Even outside the reasons specified above, an ADM may be issued by airlines in case of policy violations. Any ADM received by a customer is the sole responsibility of the customer. Flymmtrip Travels will not take responsibility for bookings made by customers.',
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
                      'Need Help With Policy?',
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
