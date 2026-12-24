import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';

class SupportCenterScreen extends StatefulWidget {
  const SupportCenterScreen({super.key});

  @override
  State<SupportCenterScreen> createState() => _SupportCenterScreenState();
}

class _SupportCenterScreenState extends State<SupportCenterScreen> {
  final ValueNotifier<int> _selectedTab = ValueNotifier<int>(0); // 0: Contact, 1: Office & Social

  @override
  void dispose() {
    _selectedTab.dispose();
    super.dispose();
  }

  // Official Fly MM Trip contact details
  static const String _hotline = '+8801329718450';
  static const String _hotlineDigits = '8801329718450';
  static const String _email = 'info@flymmtrip.com';
  static const String _iataLicense = '42348515';
  static const String _caabLicense = '0016384';
  static const String _officeHours = 'Sat – Thu: 9:30 AM – 7:00 PM';
  static const String _officeAddress = 'Mika Silverstone, House #03, Ring Road, Mohammadpur (Opposite Of Japan Garden City), 6th Floor (Lift-5), Dhaka-1207, Bangladesh.';
  static const String _mapQuery = 'Mika Silverstone, House 3, Ring Road, Mohammadpur, Dhaka 1207, Bangladesh';
  static const String _facebookUrl = 'https://www.facebook.com/mandmvisa';

  Future<void> _launchUri(BuildContext context, Uri uri, {String errorMessage = 'Could not open the requested app.'}) async {
    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && context.mounted) {
        _showSnackBar(context, errorMessage, isError: true);
      }
    } catch (_) {
      if (context.mounted) {
        _showSnackBar(context, errorMessage, isError: true);
      }
    }
  }

  Future<void> _callHotline(BuildContext context) async {
    HapticFeedback.lightImpact();
    await _launchUri(context, Uri(scheme: 'tel', path: _hotline), errorMessage: 'Unable to start phone call.');
  }

  Future<void> _openWhatsApp(BuildContext context) async {
    HapticFeedback.lightImpact();
    await _launchUri(context, Uri.parse('https://wa.me/$_hotlineDigits'), errorMessage: 'Unable to open WhatsApp.');
  }

  Future<void> _sendEmail(BuildContext context) async {
    HapticFeedback.lightImpact();
    await _launchUri(
      context,
      Uri(scheme: 'mailto', path: _email, queryParameters: {'subject': 'Fly MM Trip Support Request'}),
      errorMessage: 'Unable to open email app.',
    );
  }

  Future<void> _openMaps(BuildContext context) async {
    HapticFeedback.lightImpact();
    final encoded = Uri.encodeComponent(_mapQuery);
    await _launchUri(
      context,
      Uri.parse('https://www.google.com/maps/search/?api=1&query=$encoded'),
      errorMessage: 'Unable to open Google Maps.',
    );
  }

  Future<void> _openFacebook(BuildContext context) async {
    HapticFeedback.lightImpact();
    await _launchUri(
      context,
      Uri.parse(_facebookUrl),
      errorMessage: 'Unable to open Facebook.',
    );
  }

  Future<void> _copyToClipboard(BuildContext context, String value, String label) async {
    HapticFeedback.selectionClick();
    await Clipboard.setData(ClipboardData(text: value));
    if (context.mounted) {
      _showSnackBar(context, '$label copied to clipboard');
    }
  }

  void _showSnackBar(BuildContext context, String message, {bool isError = false}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                isError ? Icons.error_outline_rounded : Icons.check_circle_rounded,
                color: AppColors.surface,
                size: 18.sp,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  message,
                  style: GoogleFonts.montserrat(
                    color: AppColors.surface,
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: isError ? AppColors.seed : AppColors.success,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          duration: const Duration(milliseconds: 1800),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeroHeader(context),
            Expanded(
              child: ValueListenableBuilder<int>(
                valueListenable: _selectedTab,
                builder: (context, tabIndex, _) {
                  return AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    layoutBuilder: (currentChild, previousChildren) {
                      return Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          ...previousChildren,
                          if (currentChild != null) currentChild,
                        ],
                      );
                    },
                    transitionBuilder: (child, animation) {
                      return FadeTransition(opacity: animation, child: child);
                    },
                    child: tabIndex == 0
                        ? SingleChildScrollView(
                            key: const ValueKey('contact_tab'),
                            physics: const BouncingScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 36.h),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildActionCard(
                                  context,
                                  icon: Icons.call_rounded,
                                  iconColor: AppColors.seed,
                                  iconBg: AppColors.seedLight,
                                  title: '24/7 Hotline',
                                  subtitle: 'Instant booking support, changes, and urgent travel inquiries.',
                                  value: _hotline,
                                  onCopy: () => _copyToClipboard(context, _hotline, 'Hotline number'),
                                  primaryLabel: 'Call Now',
                                  primaryIcon: Icons.call_rounded,
                                  primaryColor: AppColors.seed,
                                  onPrimaryTap: () => _callHotline(context),
                                ),
                                SizedBox(height: 12.h),
                                _buildActionCard(
                                  context,
                                  icon: Icons.chat_rounded,
                                  iconColor: AppColors.success,
                                  iconBg: AppColors.success.withValues(alpha: 0.12),
                                  title: 'WhatsApp Support',
                                  subtitle: 'Fast chat assistance, document sharing, and quick ticket resolutions.',
                                  value: _hotline,
                                  statusBadge: 'ACTIVE',
                                  onCopy: () => _copyToClipboard(context, _hotline, 'WhatsApp number'),
                                  primaryLabel: 'Chat on WhatsApp',
                                  primaryIcon: Icons.chat_bubble_outline_rounded,
                                  primaryColor: AppColors.success,
                                  onPrimaryTap: () => _openWhatsApp(context),
                                ),
                                SizedBox(height: 12.h),
                                _buildActionCard(
                                  context,
                                  icon: Icons.email_outlined,
                                  iconColor: AppColors.heroDarkEnd,
                                  iconBg: AppColors.heroDarkEnd.withValues(alpha: 0.10),
                                  title: 'Email Support',
                                  subtitle: 'Detailed queries, feedback, and custom group quotation requests.',
                                  value: _email,
                                  onCopy: () => _copyToClipboard(context, _email, 'Email address'),
                                  primaryLabel: 'Write an Email',
                                  primaryIcon: Icons.mail_outline_rounded,
                                  primaryColor: AppColors.heroDarkEnd,
                                  onPrimaryTap: () => _sendEmail(context),
                                ),
                                SizedBox(height: 12.h),
                                _buildOperatingHoursCard(),
                              ],
                            ),
                          )
                        : SingleChildScrollView(
                            key: const ValueKey('office_social_tab'),
                            physics: const BouncingScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 36.h),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Center(
                                  child: Column(
                                    children: [
                                      Text(
                                        'OUR REGISTERED OFFICE',
                                        style: GoogleFonts.montserrat(
                                          color: AppColors.seed,
                                          fontSize: 10.sp,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.0,
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      Text(
                                        'Visit Our Office',
                                        style: GoogleFonts.montserrat(
                                          color: AppColors.textPrimary,
                                          fontSize: 20.sp,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.3,
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      Text(
                                        'Face-to-face consultation, visa file submission, or cash ticket booking.',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.montserrat(
                                          color: AppColors.textSecondary,
                                          fontSize: 12.sp,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 14.h),
                                _buildHeadOfficeCard(context),
                                SizedBox(height: 18.h),
                                _buildSocialChannelsCard(context),
                              ],
                            ),
                          ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroHeader(BuildContext context) {
    final canPop = Navigator.canPop(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.heroDarkStart, AppColors.heroDarkEnd],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(26.r)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.10,
              child: Image.asset(AppImages.bg, fit: BoxFit.cover),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.95, -0.9),
                  radius: 1.15,
                  colors: [
                    AppColors.seed.withValues(alpha: 0.25),
                    AppColors.seed.withValues(alpha: 0.05),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.45, 1.0],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(18.w, 8.h, 18.w, 22.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (canPop)
                        Material(
                          color: AppColors.surface.withValues(alpha: 0.14),
                          shape: CircleBorder(
                            side: BorderSide(color: AppColors.surface.withValues(alpha: 0.24), width: 1.0),
                          ),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => Navigator.pop(context),
                            child: SizedBox(
                              width: 36.w,
                              height: 36.w,
                              child: Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.surface, size: 15.sp),
                            ),
                          ),
                        ),
                      if (canPop) SizedBox(width: 12.w),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                        decoration: BoxDecoration(
                          color: AppColors.surface.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(color: AppColors.surface.withValues(alpha: 0.18), width: 1.0),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.headset_mic_rounded, color: AppColors.seed, size: 13.sp),
                            SizedBox(width: 6.w),
                            Text(
                              '24/7 Customer Support',
                              style: GoogleFonts.montserrat(
                                color: AppColors.surface,
                                fontSize: 10.5.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 18.h),
                  Text(
                    'Get in Touch with Us',
                    style: GoogleFonts.montserrat(
                      color: AppColors.surface,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      height: 1.15,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    'Questions about flights, visas, holiday packages, or Umrah? Our travel advisors are available 24/7.',
                    style: GoogleFonts.montserrat(
                      color: AppColors.surface.withValues(alpha: 0.80),
                      fontSize: 12.sp,
                      height: 1.45,
                    ),
                  ),
                  SizedBox(height: 14.h),
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children: [
                      _buildLicenseBadge(Icons.workspace_premium_outlined, 'IATA Agent: $_iataLicense'),
                      _buildLicenseBadge(Icons.verified_user_outlined, 'CAAB License: $_caabLicense'),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  _buildHeaderTabs(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderTabs() {
    return Container(
      height: 44.h,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(26.r),
        border: Border.all(color: AppColors.surface.withValues(alpha: 0.18), width: 1.0),
      ),
      child: ValueListenableBuilder<int>(
        valueListenable: _selectedTab,
        builder: (context, selectedIndex, _) {
          return Row(
            children: [
              _buildHeaderTabItem('Contact', Icons.support_agent_rounded, 0, selectedIndex),
              _buildHeaderTabItem('Office & Social', Icons.location_on_outlined, 1, selectedIndex),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeaderTabItem(String label, IconData icon, int index, int selectedIndex) {
    final isSelected = index == selectedIndex;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (selectedIndex == index) return;
          HapticFeedback.selectionClick();
          _selectedTab.value = index;
        },
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.seed : Colors.transparent,
            borderRadius: BorderRadius.circular(22.r),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15.sp,
                color: isSelected ? AppColors.surface : AppColors.surface.withValues(alpha: 0.78),
              ),
              SizedBox(width: 6.w),
              Text(
                label,
                style: GoogleFonts.montserrat(
                  fontSize: 12.sp,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? AppColors.surface : AppColors.surface.withValues(alpha: 0.80),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLicenseBadge(IconData icon, String label) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.surface.withValues(alpha: 0.18), width: 1.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.surface.withValues(alpha: 0.85), size: 13.sp),
          SizedBox(width: 5.w),
          Text(
            label,
            style: GoogleFonts.montserrat(
              color: AppColors.surface,
              fontSize: 10.5.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required String value,
    String? statusBadge,
    required VoidCallback onCopy,
    required String primaryLabel,
    required IconData primaryIcon,
    required Color primaryColor,
    required VoidCallback onPrimaryTap,
  }) {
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
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: iconColor, size: 20.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.montserrat(
                        color: AppColors.textPrimary,
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
                      style: GoogleFonts.montserrat(
                        color: AppColors.textSecondary,
                        fontSize: 11.5.sp,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          // Copyable value strip
          Material(
            color: AppColors.scaffoldBg,
            borderRadius: BorderRadius.circular(12.r),
            child: InkWell(
              onTap: onCopy,
              borderRadius: BorderRadius.circular(12.r),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: AppColors.borderLight, width: 1.0),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.montserrat(
                          color: AppColors.textPrimary,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (statusBadge != null) ...[
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 5.w,
                              height: 5.w,
                              decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              statusBadge,
                              style: GoogleFonts.montserrat(
                                color: AppColors.success,
                                fontSize: 9.sp,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),
                    ],
                    Icon(Icons.copy_rounded, size: 16.sp, color: AppColors.textSecondary),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: 10.h),
          SizedBox(
            width: double.infinity,
            height: 44.h,
            child: ElevatedButton.icon(
              onPressed: onPrimaryTap,
              icon: Icon(primaryIcon, size: 17.sp, color: AppColors.surface),
              label: Text(
                primaryLabel,
                style: GoogleFonts.montserrat(
                  color: AppColors.surface,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: AppColors.surface,
                elevation: 0,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOperatingHoursCard() {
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
                  color: AppColors.seedLightest,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                alignment: Alignment.center,
                child: Icon(Icons.schedule_rounded, color: AppColors.seed, size: 20.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Operating Hours',
                      style: GoogleFonts.montserrat(
                        color: AppColors.textPrimary,
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Customer care and physical office timings.',
                      style: GoogleFonts.montserrat(
                        color: AppColors.textSecondary,
                        fontSize: 11.5.sp,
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Online Support',
                style: GoogleFonts.montserrat(
                  color: AppColors.textSecondary,
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  '24/7',
                  style: GoogleFonts.montserrat(
                    color: AppColors.success,
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Office Desk',
                style: GoogleFonts.montserrat(
                  color: AppColors.textSecondary,
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                _officeHours,
                style: GoogleFonts.montserrat(
                  color: AppColors.textPrimary,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeadOfficeCard(BuildContext context) {
    final fullDetails = 'Fly MM Trip - Head Office\n$_officeAddress\nHotline: $_hotline\nHours: $_officeHours';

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
                width: 42.w,
                height: 42.w,
                decoration: BoxDecoration(
                  color: AppColors.seedLight,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                alignment: Alignment.center,
                child: Icon(Icons.business_rounded, color: AppColors.seed, size: 21.sp),
              ),
              SizedBox(width: 12.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: AppColors.seedLight,
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Text(
                      'HEADQUARTERS',
                      style: GoogleFonts.montserrat(
                        color: AppColors.seed,
                        fontSize: 8.5.sp,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    'Head Office',
                    style: GoogleFonts.montserrat(
                      color: AppColors.textPrimary,
                      fontSize: 15.5.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 14.h),
          _buildInfoRow(Icons.location_on_outlined, _officeAddress, isAccent: true),
          SizedBox(height: 10.h),
          _buildInfoRow(Icons.call_outlined, 'Hotline: $_hotline'),
          SizedBox(height: 8.h),
          _buildInfoRow(Icons.schedule_rounded, _officeHours),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: SizedBox(
                  height: 44.h,
                  child: ElevatedButton.icon(
                    onPressed: () => _openMaps(context),
                    icon: Icon(Icons.open_in_new_rounded, size: 16.sp, color: AppColors.surface),
                    label: Text(
                      'Open in Maps',
                      style: GoogleFonts.montserrat(
                        color: AppColors.surface,
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.heroDarkStart,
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
                flex: 2,
                child: SizedBox(
                  height: 44.h,
                  child: OutlinedButton.icon(
                    onPressed: () => _copyToClipboard(context, fullDetails, 'Office details'),
                    icon: Icon(Icons.copy_rounded, size: 15.sp, color: AppColors.textPrimary),
                    label: Text(
                      'Copy',
                      style: GoogleFonts.montserrat(
                        color: AppColors.textPrimary,
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w700,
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

  Widget _buildSocialChannelsCard(BuildContext context) {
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
              opacity: 0.08,
              child: Image.asset(AppImages.bg, fit: BoxFit.cover),
            ),
          ),
          // Soft crimson ambient glow on top-left matching reference
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.95, -0.9),
                  radius: 1.0,
                  colors: [
                    AppColors.seed.withValues(alpha: 0.28),
                    Colors.transparent,
                  ],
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
                    color: AppColors.surface.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: AppColors.surface.withValues(alpha: 0.22),
                      width: 1.0,
                    ),
                  ),
                  child: Text(
                    'OFFICIAL CHANNELS',
                    style: GoogleFonts.montserrat(
                      color: AppColors.surface.withValues(alpha: 0.90),
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.9,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  "Let's Connect Socially",
                  style: GoogleFonts.montserrat(
                    color: AppColors.surface,
                    fontSize: 19.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 5.h),
                Text(
                  'Follow us for exclusive flash flight deals, Umrah updates, visa tips, and travel inspiration.',
                  style: GoogleFonts.montserrat(
                    color: AppColors.surface.withValues(alpha: 0.78),
                    fontSize: 12.sp,
                    height: 1.42,
                  ),
                ),
                SizedBox(height: 16.h),
                Row(
                  children: [
                    _buildSocialButton(
                      icon: Icons.facebook_rounded,
                      label: 'Facebook',
                      backgroundColor: AppColors.surface.withValues(alpha: 0.14),
                      borderColor: AppColors.surface.withValues(alpha: 0.26),
                      onTap: () => _openFacebook(context),
                    ),
                    SizedBox(width: 10.w),
                    _buildSocialButton(
                      icon: Icons.chat_rounded,
                      label: 'WhatsApp',
                      backgroundColor: AppColors.success,
                      borderColor: AppColors.success,
                      onTap: () => _openWhatsApp(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialButton({
    required IconData icon,
    required String label,
    required Color backgroundColor,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14.r),
          child: Container(
            height: 44.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: borderColor, width: 1.0),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: AppColors.surface, size: 19.sp),
                SizedBox(width: 7.w),
                Text(
                  label,
                  style: GoogleFonts.montserrat(
                    color: AppColors.surface,
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text, {bool isAccent = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 1.h),
          child: Icon(
            icon,
            size: 16.sp,
            color: isAccent ? AppColors.seed : AppColors.textSecondary,
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.montserrat(
              color: isAccent ? AppColors.textPrimary : AppColors.textSecondary,
              fontSize: 12.sp,
              fontWeight: isAccent ? FontWeight.w500 : FontWeight.w600,
              height: 1.42,
            ),
          ),
        ),
      ],
    );
  }
}
