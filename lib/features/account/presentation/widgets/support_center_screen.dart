import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/widgets/custom_app_bar.dart';

class SupportCenterScreen extends StatefulWidget {
  const SupportCenterScreen({super.key});

  @override
  State<SupportCenterScreen> createState() => _SupportCenterScreenState();
}

class _SupportCenterScreenState extends State<SupportCenterScreen> {
  final ValueNotifier<int> _selectedTab = ValueNotifier(0); // 0: Hotlines & Mail, 1: Our Branches

  @override
  void dispose() {
    _selectedTab.dispose();
    super.dispose();
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      } else {
        _showToast('Could not launch phone dialer for $phoneNumber');
      }
    } catch (_) {
      _showToast('Error opening dialer');
    }
  }

  Future<void> _openWhatsApp(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final internationalPhone = cleanPhone.startsWith('0') && cleanPhone.length == 11 ? '88$cleanPhone' : cleanPhone;
    final Uri nativeWhatsAppUri = Uri.parse('whatsapp://send?phone=$internationalPhone');
    final Uri webWhatsAppUri = Uri.parse('https://wa.me/$internationalPhone');

    try {
      if (await canLaunchUrl(nativeWhatsAppUri)) {
        final bool launched = await launchUrl(nativeWhatsAppUri, mode: LaunchMode.externalApplication);
        if (launched) return;
      }

      if (await canLaunchUrl(webWhatsAppUri)) {
        final bool launched = await launchUrl(webWhatsAppUri, mode: LaunchMode.externalApplication);
        if (launched) return;
      }

      final bool launched = await launchUrl(webWhatsAppUri, mode: LaunchMode.externalApplication);
      if (!launched) {
        _showToast('Could not open WhatsApp. Please check if WhatsApp is installed.');
      }
    } catch (_) {
      try {
        await launchUrl(webWhatsAppUri, mode: LaunchMode.externalApplication);
      } catch (_) {
        _showToast('Could not open WhatsApp. Please check if WhatsApp is installed.');
      }
    }
  }

  Future<void> _sendEmail(String email) async {
    final Uri launchUri = Uri(scheme: 'mailto', path: email);
    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      } else {
        _showToast('Could not launch email client');
      }
    } catch (_) {
      _showToast('Error opening email client');
    }
  }

  Future<void> _openGoogleMaps({required String query, required String title}) async {
    final String encodedQuery = Uri.encodeComponent(query);
    final Uri googleMapsUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=$encodedQuery');

    try {
      final bool launched = await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
      if (!launched) {
        await launchUrl(googleMapsUrl);
      }
    } catch (_) {
      _showToast('Could not open Google Maps for $title');
    }
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    _showToast('$label copied to clipboard', isSuccess: true);
  }

  void _showToast(String message, {bool isSuccess = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(isSuccess ? Icons.check_circle_rounded : Icons.info_outline_rounded, color: Colors.white, size: 18.sp),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.montserrat(fontSize: 12.sp, color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: isSuccess ? const Color(0xFF0F172A) : AppColors.seed,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Contact & Support', backgroundColor: AppColors.seed, isDarkTheme: true),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.seed, AppColors.seedLightest, Colors.white],
            stops: [0.0, 0.4, 0.7],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 40.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Hero Card with Lottie & Quick Badges
                _buildHeroCard(),

                SizedBox(height: 16.h),

                // Pill Tab Selector (Matches Flight Search Trip Type Selector)
                _buildTabSelector(),

                SizedBox(height: 18.h),

                // Active Tab Content
                ValueListenableBuilder<int>(
                  valueListenable: _selectedTab,
                  builder: (context, activeTab, _) {
                    return AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: activeTab == 0
                          ? KeyedSubtree(key: const ValueKey(0), child: _buildHotlinesAndMailTab())
                          : KeyedSubtree(key: const ValueKey(1), child: _buildBranchLocationsTab()),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // TAB SELECTOR (FLIGHT SEARCH FORM PAGE STYLE)
  // -------------------------------------------------------------
  Widget _buildTabSelector() {
    return Container(
      height: 48.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30.r),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: ValueListenableBuilder<int>(
        valueListenable: _selectedTab,
        builder: (context, activeTab, _) {
          return Row(
            children: [
              _buildTabItem("Hotlines & Mail", 0, Icons.phone_in_talk_rounded, activeTab),
              _buildTabItem("Our Branches", 1, Icons.location_on_rounded, activeTab),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTabItem(String title, int index, IconData icon, int activeTab) {
    final bool isSelected = activeTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          _selectedTab.value = index;
        },
        child: Container(
          margin: EdgeInsets.all(4.w),
          decoration: BoxDecoration(color: isSelected ? AppColors.seed : Colors.transparent, borderRadius: BorderRadius.circular(30.r)),
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 15.sp, color: isSelected ? Colors.white : const Color(0xFF64748B)),
                SizedBox(width: 6.w),
                Text(
                  title,
                  style: GoogleFonts.montserrat(
                    color: isSelected ? Colors.white : const Color(0xFF475569),
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    fontSize: 12.5.sp,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =============================================================
  // TAB 1: HOTLINES & EMAIL
  // =============================================================
  Widget _buildHotlinesAndMailTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Title
        _buildSectionHeader(
          title: "Direct Hotlines",
          subtitle: "Call directly for instant booking support & queries",
          icon: Icons.support_agent_rounded,
        ),
        SizedBox(height: 12.h),

        // Hotline Card 1: IP Phone
        _buildHotlineCard(
          title: "Toll-Free IP Hotline",
          phone: "09617881182",
          subtitle: "General Inquiries & Flight Reschedules",
          badge: "24/7 Priority",
          badgeColor: const Color(0xFF10B981),
          icon: Icons.headset_mic_rounded,
          onCall: () => _makePhoneCall('09617881182'),
          onCopy: () => _copyToClipboard('09617881182', 'Hotline number'),
        ),
        SizedBox(height: 12.h),

        // Hotline Card 2: Head Office Desk
        _buildHotlineCard(
          title: "Head Office Landline",
          phone: "02223311882",
          subtitle: "Corporate Inquiries & Office Support",
          badge: "Desk Line",
          badgeColor: const Color(0xFF3B82F6),
          icon: Icons.phone_in_talk_rounded,
          onCall: () => _makePhoneCall('02223311882'),
          onCopy: () => _copyToClipboard('02223311882', 'Telephone number'),
        ),
        SizedBox(height: 12.h),

        // Hotline Card 3: Mobile & WhatsApp
        _buildHotlineCard(
          title: "Mobile & WhatsApp Desk",
          phone: "01901929600",
          subtitle: "Instant WhatsApp Chat & Ticket Inquiries",
          badge: "WhatsApp Active",
          badgeColor: const Color(0xFF059669),
          icon: Icons.phone_iphone_rounded,
          isWhatsAppAvailable: true,
          onCall: () => _makePhoneCall('01901929600'),
          onWhatsApp: () => _openWhatsApp('01901929600'),
          onCopy: () => _copyToClipboard('01901929600', 'Mobile number'),
        ),

        SizedBox(height: 22.h),

        // Section Title
        _buildSectionHeader(title: "Email Assistance", subtitle: "Send us flight or package details for quotation", icon: Icons.mail_outline_rounded),
        SizedBox(height: 12.h),

        // Email Card
        _buildEmailCard(),

        SizedBox(height: 16.h),
        _buildCertificationCard(),
        SizedBox(height: 16.h),
        // Quick FAQ / Working hours card
        _buildWorkingHoursCard(),
      ],
    );
  }

  // =============================================================
  // TAB 2: WORKABLE BRANCH LOCATIONS
  // =============================================================
  Widget _buildBranchLocationsTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header info
        _buildSectionHeader(
          title: "Visit Our Branches",
          subtitle: "Tap any branch card or 'Open in Google Maps' for exact GPS navigation",
          icon: Icons.storefront_rounded,
        ),
        SizedBox(height: 14.h),

        // Branch 1: Head Office
        _buildOfficeLocationCard(
          branchName: "Head Office",
          buildingName: "Modina Shopping Complex",
          tag: "MAIN HEADQUARTERS",
          tagColor: AppColors.seed,
          address: "House-3, Block-B, Road-1, Level-4, Shop-13, Modina Shopping Complex, Bosila Road, Mohammadpur, Dhaka-1207, Bangladesh.",
          mapQuery: "Modina Shopping Complex, Bosila Road, Mohammadpur, Dhaka 1207",
          phone: "09617881182",
          hours: "Sat – Thu: 10:00 AM – 07:00 PM",
        ),
        SizedBox(height: 16.h),

        // Branch 2: Mohammadpur Branch
        _buildOfficeLocationCard(
          branchName: "Mohammadpur Branch",
          buildingName: "Washmiyum Tower",
          tag: "BRANCH OFFICE",
          tagColor: const Color(0xFF2563EB),
          address: "Washmiyum Tower, 1/1, Block-E, Shatmasjid Road, 7th Floor, Mohammadpur, Dhaka-1207, Bangladesh.",
          mapQuery: "Washmiyum Tower, 1/1 Block-E, Shatmasjid Road, Mohammadpur, Dhaka 1207",
          phone: "01901929600",
          hours: "Sat – Thu: 10:00 AM – 07:00 PM",
        ),
        SizedBox(height: 16.h),

        // Branch 3: Banani Branch
        _buildOfficeLocationCard(
          branchName: "Banani Branch",
          buildingName: "Colibri Apartment",
          tag: "BRANCH OFFICE",
          tagColor: const Color(0xFF0D9488),
          address: "Colibri Apartment, House No-60, Road No-08, Block-C, Banani, Dhaka-1213, Bangladesh.",
          mapQuery: "Colibri Apartment, House 60, Road 8, Block C, Banani, Dhaka 1213",
          phone: "02223311882",
          hours: "Sat – Thu: 10:00 AM – 07:00 PM",
        ),

        SizedBox(height: 16.h),
        _buildCertificationCard(),
        SizedBox(height: 16.h),
        _buildWorkingHoursCard(),
      ],
    );
  }

  // -------------------------------------------------------------
  // HERO BANNER
  // -------------------------------------------------------------
  Widget _buildHeroCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 14.h),
            child: Row(
              children: [
                // Left Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status Badge
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.5.h),
                        decoration: BoxDecoration(color: const Color(0xFF10B981).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(16.r)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6.w,
                              height: 6.w,
                              decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle),
                            ),
                            SizedBox(width: 5.w),
                            Text(
                              "24/7 Support Online",
                              style: GoogleFonts.montserrat(fontSize: 10.5.sp, fontWeight: FontWeight.w700, color: const Color(0xFF047857)),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 8.h),

                      Text(
                        "We're Ready to Help",
                        style: GoogleFonts.montserrat(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0F172A),
                          letterSpacing: -0.4,
                        ),
                      ),
                      SizedBox(height: 4.h),

                      Text(
                        "Connect with our travel experts for instant ticket booking, visas, and holiday support.",
                        style: GoogleFonts.montserrat(fontSize: 10.sp, color: const Color(0xFF64748B), height: 1.4),
                      ),
                    ],
                  ),
                ),

                SizedBox(width: 10.w),

                // Right Lottie Animation
                SizedBox(
                  width: 90.w,
                  height: 90.w,
                  child: Lottie.asset('assets/lottie/connect_with_us.json', fit: BoxFit.contain),
                ),
              ],
            ),
          ),

          // Bottom Quick Stats Strip - Completely Responsive with FittedBox & Expanded
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
              border: Border(top: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.center,
                    child: _buildStatPill(
                      Icons.flight_takeoff_rounded,
                      "IATA: 42346544",
                      onTap: () => _copyToClipboard('42346544', 'IATA code (42346544)'),
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  height: 14.h,
                  color: Colors.grey.shade300,
                  margin: EdgeInsets.symmetric(horizontal: 2.w),
                ),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.center,
                    child: _buildStatPill(
                      Icons.verified_user_rounded,
                      "CAAB: 0015226",
                      onTap: () => _copyToClipboard('0015226', 'CAAB code (0015226)'),
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  height: 14.h,
                  color: Colors.grey.shade300,
                  margin: EdgeInsets.symmetric(horizontal: 2.w),
                ),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.center,
                    child: _buildStatPill(Icons.location_city_rounded, "3 Offices in BD"),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatPill(IconData icon, String label, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 2.w),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 11.sp, color: AppColors.seed),
            SizedBox(width: 3.5.w),
            Text(
              label,
              style: GoogleFonts.montserrat(fontSize: 10.sp, fontWeight: FontWeight.w700, color: const Color(0xFF334155)),
            ),
            if (onTap != null) ...[SizedBox(width: 3.w), Icon(Icons.copy_rounded, size: 9.sp, color: const Color(0xFF94A3B8))],
          ],
        ),
      ),
    );
  }

  Widget _buildCertificationCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8.r)),
                child: Icon(Icons.verified_rounded, color: AppColors.seed, size: 18.sp),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Government Approved & Certified OTA",
                      style: GoogleFonts.montserrat(fontSize: 12.5.sp, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A)),
                    ),
                    Text(
                      "Official Agency Accreditation & Licensing (Tap to copy)",
                      style: GoogleFonts.montserrat(fontSize: 10.5.sp, color: const Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              // IATA Accredited Card with Copy Button
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _copyToClipboard('42346544', 'IATA code (42346544)'),
                    borderRadius: BorderRadius.circular(10.r),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.flight_takeoff_rounded, size: 16.sp, color: const Color(0xFF1D4ED8)),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "IATA ACCREDITED",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.montserrat(
                                    fontSize: 8.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E40AF),
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    "42346544",
                                    style: GoogleFonts.montserrat(fontSize: 13.sp, fontWeight: FontWeight.w800, color: const Color(0xFF1E3A8A)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.copy_rounded, size: 14.sp, color: const Color(0xFF3B82F6)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              // CAAB Approved Card with Copy Button
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _copyToClipboard('0015226', 'CAAB code (0015226)'),
                    borderRadius: BorderRadius.circular(10.r),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        color: AppColors.seedLight,
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(color: AppColors.seed.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.shield_rounded, size: 16.sp, color: AppColors.seed),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "CAAB APPROVED",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.montserrat(
                                    fontSize: 8.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.seed,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    "0015226",
                                    style: GoogleFonts.montserrat(fontSize: 13.sp, fontWeight: FontWeight.w800, color: AppColors.seed),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.copy_rounded, size: 14.sp, color: AppColors.seed),
                        ],
                      ),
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

  // -------------------------------------------------------------
  // SECTION HEADER
  // -------------------------------------------------------------
  Widget _buildSectionHeader({required String title, required String subtitle, required IconData icon}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.all(7.w),
          decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(10.r)),
          child: Icon(icon, color: AppColors.seed, size: 18.sp),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.montserrat(fontSize: 14.sp, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A), letterSpacing: -0.2),
              ),
              SizedBox(height: 1.h),
              Text(
                subtitle,
                style: GoogleFonts.montserrat(fontSize: 11.sp, color: const Color(0xFF64748B)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------
  // HOTLINE CARD
  // -------------------------------------------------------------
  Widget _buildHotlineCard({
    required String title,
    required String phone,
    required String subtitle,
    required String badge,
    required Color badgeColor,
    required IconData icon,
    bool isWhatsAppAvailable = false,
    required VoidCallback onCall,
    VoidCallback? onWhatsApp,
    required VoidCallback onCopy,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(14.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon Box
                Container(
                  width: 44.w,
                  height: 44.w,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.seed.withValues(alpha: 0.12), AppColors.seed.withValues(alpha: 0.04)],
                    ),
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(color: AppColors.seed.withValues(alpha: 0.15)),
                  ),
                  child: Icon(icon, color: AppColors.seed, size: 22.sp),
                ),
                SizedBox(width: 12.w),

                // Info Area
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.montserrat(fontSize: 11.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B)),
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                            decoration: BoxDecoration(color: badgeColor.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(6.r)),
                            child: Text(
                              badge,
                              style: GoogleFonts.montserrat(fontSize: 9.5.sp, fontWeight: FontWeight.w700, color: badgeColor),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 3.h),

                      // Phone Number with Copy Icon
                      Row(
                        children: [
                          Text(
                            phone,
                            style: GoogleFonts.montserrat(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0F172A),
                              letterSpacing: 0.5,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          GestureDetector(
                            onTap: onCopy,
                            child: Icon(Icons.copy_rounded, size: 15.sp, color: const Color(0xFF94A3B8)),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),

                      Text(
                        subtitle,
                        style: GoogleFonts.montserrat(fontSize: 10.5.sp, color: const Color(0xFF94A3B8)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Action Buttons Bar
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
              border: Border(top: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
            ),
            child: Row(
              children: [
                // Call Action Button
                Expanded(
                  child: GestureDetector(
                    onTap: onCall,
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 8.h),
                      decoration: BoxDecoration(
                        color: AppColors.seed,
                        borderRadius: BorderRadius.circular(10.r),
                        boxShadow: [BoxShadow(color: AppColors.seed.withValues(alpha: 0.30), blurRadius: 6, offset: const Offset(0, 2))],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.call_rounded, color: Colors.white, size: 14.sp),
                          SizedBox(width: 6.w),
                          Text(
                            "Call Now",
                            style: GoogleFonts.montserrat(fontSize: 12.sp, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                if (isWhatsAppAvailable && onWhatsApp != null) ...[
                  SizedBox(width: 10.w),
                  Expanded(
                    child: GestureDetector(
                      onTap: onWhatsApp,
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981),
                          borderRadius: BorderRadius.circular(10.r),
                          boxShadow: [BoxShadow(color: const Color(0xFF10B981).withValues(alpha: 0.28), blurRadius: 6, offset: const Offset(0, 2))],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.chat_bubble_rounded, color: Colors.white, size: 13.sp),
                            SizedBox(width: 6.w),
                            Text(
                              "WhatsApp",
                              style: GoogleFonts.montserrat(fontSize: 12.sp, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // EMAIL CARD
  // -------------------------------------------------------------
  Widget _buildEmailCard() {
    const String email = "support@aabrootravels.com";
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Row(
        children: [
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(color: const Color(0xFFEA580C).withValues(alpha: 0.10), borderRadius: BorderRadius.circular(14.r)),
            child: Icon(Icons.mark_email_read_rounded, color: const Color(0xFFEA580C), size: 22.sp),
          ),
          SizedBox(width: 12.w),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Official Support Desk",
                  style: GoogleFonts.montserrat(fontSize: 11.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B)),
                ),
                SizedBox(height: 2.h),
                Text(
                  email,
                  style: GoogleFonts.montserrat(fontSize: 13.5.sp, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2.h),
                Text(
                  "Typical response within 2 hours",
                  style: GoogleFonts.montserrat(fontSize: 10.5.sp, color: const Color(0xFF94A3B8)),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),

          // Send Email Button
          GestureDetector(
            onTap: () => _sendEmail(email),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
              decoration: BoxDecoration(
                color: const Color(0xFFEA580C),
                borderRadius: BorderRadius.circular(10.r),
                boxShadow: [BoxShadow(color: const Color(0xFFEA580C).withValues(alpha: 0.30), blurRadius: 6, offset: const Offset(0, 2))],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.send_rounded, color: Colors.white, size: 12.sp),
                  SizedBox(width: 5.w),
                  Text(
                    "Email",
                    style: GoogleFonts.montserrat(fontSize: 12.sp, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // WORKABLE OFFICE LOCATION CARD WITH GOOGLE MAPS
  // -------------------------------------------------------------
  Widget _buildOfficeLocationCard({
    required String branchName,
    required String buildingName,
    required String tag,
    required Color tagColor,
    required String address,
    required String mapQuery,
    required String phone,
    required String hours,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 12.h),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
              border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
            ),
            child: Row(
              children: [
                // Location Pin Icon
                Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    color: AppColors.seed,
                    borderRadius: BorderRadius.circular(12.r),
                    boxShadow: [BoxShadow(color: AppColors.seed.withValues(alpha: 0.28), blurRadius: 8, offset: const Offset(0, 2))],
                  ),
                  child: Icon(Icons.location_on_rounded, color: Colors.white, size: 20.sp),
                ),
                SizedBox(width: 12.w),

                // Branch & Building
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        branchName,
                        style: GoogleFonts.montserrat(fontSize: 15.sp, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        buildingName,
                        style: GoogleFonts.montserrat(fontSize: 11.5.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),

                // Badge
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.5.h),
                  decoration: BoxDecoration(
                    color: tagColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: tagColor.withValues(alpha: 0.25), width: 0.8),
                  ),
                  child: Text(
                    tag,
                    style: GoogleFonts.montserrat(fontSize: 9.5.sp, fontWeight: FontWeight.w800, color: tagColor, letterSpacing: 0.4),
                  ),
                ),
              ],
            ),
          ),

          // Address Body
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Address Box
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.apartment_rounded, color: const Color(0xFF94A3B8), size: 16.sp),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          address,
                          style: GoogleFonts.montserrat(fontSize: 12.sp, color: const Color(0xFF334155), height: 1.45, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.h),

                // Hours & Phone Row
                Row(
                  children: [
                    Icon(Icons.schedule_rounded, size: 13.sp, color: const Color(0xFF64748B)),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        hours,
                        style: GoogleFonts.montserrat(fontSize: 11.sp, color: const Color(0xFF64748B), fontWeight: FontWeight.w500),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _makePhoneCall(phone),
                      child: Row(
                        children: [
                          Icon(Icons.phone_in_talk_rounded, size: 13.sp, color: AppColors.seed),
                          SizedBox(width: 4.w),
                          Text(
                            phone,
                            style: GoogleFonts.montserrat(fontSize: 11.sp, color: AppColors.seed, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 14.h),

                // Action Buttons Row: Google Maps (Primary) + Copy (Secondary)
                Row(
                  children: [
                    // Open in Google Maps Button
                    Expanded(
                      flex: 3,
                      child: GestureDetector(
                        onTap: () => _openGoogleMaps(query: mapQuery, title: branchName),
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 10.h),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F172A),
                            borderRadius: BorderRadius.circular(10.r),
                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.14), blurRadius: 6, offset: const Offset(0, 2))],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.directions_rounded, color: Colors.white, size: 16.sp),
                              SizedBox(width: 6.w),
                              Text(
                                "Open in Google Maps",
                                style: GoogleFonts.montserrat(color: Colors.white, fontSize: 12.sp, fontWeight: FontWeight.w700, letterSpacing: 0.2),
                              ),
                              SizedBox(width: 4.w),
                              Icon(Icons.arrow_forward_rounded, color: Colors.white70, size: 13.sp),
                            ],
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 8.w),

                    // Copy Address Button
                    GestureDetector(
                      onTap: () => _copyToClipboard(address, "$branchName address"),
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                        ),
                        child: Icon(Icons.copy_rounded, size: 16.sp, color: const Color(0xFF475569)),
                      ),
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

  // -------------------------------------------------------------
  // BUSINESS HOURS & NOTE
  // -------------------------------------------------------------
  Widget _buildWorkingHoursCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.seed.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.seed.withValues(alpha: 0.18), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(7.w),
            decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.12), shape: BoxShape.circle),
            child: Icon(Icons.info_outline_rounded, color: AppColors.seed, size: 16.sp),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Physical Office & Visitation Hours",
                  style: GoogleFonts.montserrat(fontSize: 12.5.sp, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A)),
                ),
                SizedBox(height: 3.h),
                Text(
                  "Saturday to Thursday: 10:00 AM – 07:00 PM\nFriday: Branch closed for in-person visits. Emergency phone support and online WhatsApp remain active 24/7.",
                  style: GoogleFonts.montserrat(fontSize: 11.sp, color: const Color(0xFF475569), height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
