import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/widgets/app_html_view.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/entities/special_offer_details_response_entities.dart';
import '../../domain/entities/special_offer_entities.dart';
import '../bloc/special_offer/special_offer_bloc.dart';

class ExclusiveDealsDetailsPage extends StatelessWidget {
  final dynamic id;
  final SpecialOfferDataEntities? initialData;

  const ExclusiveDealsDetailsPage({super.key, this.id, this.initialData});

  @override
  Widget build(BuildContext context) {
    final effectiveId = id ?? initialData?.id;

    return BlocProvider<SpecialOfferBloc>(
      create: (_) {
        final bloc = getIt<SpecialOfferBloc>();
        if (effectiveId != null) {
          bloc.add(GetSpecialOfferDetailsEvent(id: effectiveId));
        }
        return bloc;
      },
      child: _ExclusiveDealsDetailsView(id: effectiveId, initialData: initialData),
    );
  }
}

class _ExclusiveDealsDetailsView extends StatefulWidget {
  final dynamic id;
  final SpecialOfferDataEntities? initialData;

  const _ExclusiveDealsDetailsView({this.id, this.initialData});

  @override
  State<_ExclusiveDealsDetailsView> createState() => _ExclusiveDealsDetailsViewState();
}

class _ExclusiveDealsDetailsViewState extends State<_ExclusiveDealsDetailsView> {
  String _resolveImageUrl(dynamic banner) {
    if (banner == null || banner.toString().trim().isEmpty) return '';
    var bannerStr = banner.toString().trim();
    if (bannerStr.toLowerCase() == 'null' || bannerStr.toLowerCase() == 'undefined') return '';
    if (bannerStr.startsWith('http')) return bannerStr;
    bannerStr = bannerStr.replaceFirst(RegExp(r'^/?public/'), '');
    final base = AppUrls.imageBaseUrl.endsWith('/') ? AppUrls.imageBaseUrl.substring(0, AppUrls.imageBaseUrl.length - 1) : AppUrls.imageBaseUrl;
    final path = bannerStr.startsWith('/') ? bannerStr : '/$bannerStr';
    return '$base$path';
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }

  String _formatShortDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('dd MMM yyyy').format(date);
  }

  Future<void> _launchVideoUrl(String? videoUrl) async {
    if (videoUrl == null || videoUrl.trim().isEmpty) return;
    final uri = Uri.tryParse(videoUrl.trim());
    if (uri != null) {
      try {
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          return;
        }
      } catch (_) {}
    }
    _showToast('Could not open video URL: $videoUrl');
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
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const CustomAppBar(title: 'Exclusive Deals Details'),
      body: BlocBuilder<SpecialOfferBloc, SpecialOfferState>(
        builder: (context, state) {
          if (state is SpecialOfferDetailsLoadingState && widget.initialData == null) {
            return _buildLoadingShimmer();
          }

          if (state is SpecialOfferDetailsFailureState && widget.initialData == null) {
            return _buildErrorState(state.message);
          }

          // If we have detailed data from API
          SpecialOfferDetailsResponseDataEntities? apiData;
          if (state is SpecialOfferDetailsSuccessState) {
            apiData = state.specialOfferDetailsResponseEntities.data;
          }

          // Fallback or blend with initialData
          final displayTitle = apiData?.title ?? widget.initialData?.title ?? 'Exclusive Promotional Offer';
          final displayDescription = apiData?.description ?? widget.initialData?.description;
          final displayPhoto = apiData?.photo ?? widget.initialData?.photo;
          final displayType = apiData?.type ?? widget.initialData?.type;
          final displayStatus = apiData?.status ?? widget.initialData?.status;
          final displayVideo = apiData?.video ?? widget.initialData?.video;
          final displayPanel = apiData?.panel ?? widget.initialData?.panel;
          final displayCreatedByName = apiData?.createdByName ?? widget.initialData?.createdByName;
          final displayCreatedAt = apiData?.createdAt ?? widget.initialData?.createdAt;
          final displayId = apiData?.id ?? widget.initialData?.id ?? widget.id;

          final imageUrl = _resolveImageUrl(displayPhoto);
          final bool isLoading = state is SpecialOfferDetailsLoadingState;

          return RefreshIndicator(
            color: AppColors.seed,
            onRefresh: () async {
              if (widget.id != null) {
                context.read<SpecialOfferBloc>().add(GetSpecialOfferDetailsEvent(id: widget.id));
              }
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 40.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top loading indicator when refreshing/fetching in background with initialData
                  if (isLoading) ...[
                    LinearProgressIndicator(
                      backgroundColor: AppColors.seed.withValues(alpha: 0.1),
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.seed),
                      minHeight: 3.h,
                    ),
                    SizedBox(height: 10.h),
                  ],

                  // 1. Hero Banner Section
                  _buildHeroBanner(imageUrl, displayType, displayStatus),

                  SizedBox(height: 16.h),

                  // 2. Title & Key Metadata Card
                  _buildTitleCard(
                    title: displayTitle.toString(),
                    id: displayId,
                    createdAt: displayCreatedAt,
                    type: displayType,
                    status: displayStatus,
                    createdByName: displayCreatedByName,
                    panel: displayPanel,
                  ),

                  SizedBox(height: 16.h),

                  // 3. Video Box (if available)
                  if (displayVideo != null && displayVideo.toString().trim().isNotEmpty) ...[
                    _buildVideoSection(displayVideo.toString().trim()),
                    SizedBox(height: 16.h),
                  ],

                  // 4. Offer Description & Conditions
                  _buildDescriptionCard(displayDescription),

                  SizedBox(height: 16.h),

                  // 5. Deal Specifications & Info Card (all 10 fields)
                  _buildSpecificationsCard(
                    id: displayId,
                    type: displayType,
                    status: displayStatus,
                    panel: displayPanel,
                    createdByName: displayCreatedByName,
                    createdAt: displayCreatedAt,
                    video: displayVideo,
                  ),

                  SizedBox(height: 20.h),

                  // 6. Action Bottom Bar
                  _buildActionButtons(displayTitle.toString(), displayId),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // -------------------------------------------------------------
  // HERO BANNER SECTION
  // -------------------------------------------------------------
  Widget _buildHeroBanner(String imageUrl, dynamic type, dynamic status) {
    final typeText = type?.toString().trim();
    final statusText = status?.toString().trim();

    return Container(
      width: double.infinity,
      height: 200.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Image or Fallback
            if (imageUrl.isNotEmpty)
              CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: const Color(0xFFF1F5F9),
                  child: Center(
                    child: SizedBox(
                      width: 28.w,
                      height: 28.w,
                      child: const CircularProgressIndicator(strokeWidth: 2, color: AppColors.seed),
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => _buildBannerFallback(),
              )
            else
              _buildBannerFallback(),

            // Gradient Overlay for readability
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black.withValues(alpha: 0.40), Colors.transparent, Colors.black.withValues(alpha: 0.65)],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
            ),

            // Top Badges Row (Type + Status)
            Positioned(
              top: 14.h,
              left: 14.w,
              right: 14.w,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Type Badge
                  if (typeText != null && typeText.isNotEmpty)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                      decoration: BoxDecoration(
                        color: AppColors.seed,
                        borderRadius: BorderRadius.circular(8.r),
                        boxShadow: [BoxShadow(color: AppColors.seed.withValues(alpha: 0.35), blurRadius: 6, offset: const Offset(0, 2))],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.local_fire_department_rounded, size: 14.sp, color: Colors.white),
                          SizedBox(width: 4.w),
                          Text(
                            typeText.toUpperCase(),
                            style: GoogleFonts.montserrat(fontSize: 10.5.sp, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 0.4),
                          ),
                        ],
                      ),
                    )
                  else
                    const SizedBox.shrink(),

                  // Status Badge
                  if (statusText != null && statusText.isNotEmpty)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.5.h),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(8.r)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7.w,
                            height: 7.w,
                            decoration: BoxDecoration(
                              color: statusText.toLowerCase() == 'active' ? const Color(0xFF10B981) : Colors.orange,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 5.w),
                          Text(
                            statusText.toUpperCase(),
                            style: GoogleFonts.montserrat(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w800,
                              color: statusText.toLowerCase() == 'active' ? const Color(0xFF047857) : const Color(0xFFB45309),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBannerFallback() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [AppColors.seed, Color(0xFF1E293B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.card_giftcard_rounded, color: Colors.white.withValues(alpha: 0.8), size: 44.sp),
            SizedBox(height: 6.h),
            Text(
              "Exclusive Promotional Deal",
              style: GoogleFonts.montserrat(fontSize: 14.sp, fontWeight: FontWeight.w700, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // TITLE & KEY METADATA CARD
  // -------------------------------------------------------------
  Widget _buildTitleCard({
    required String title,
    required dynamic id,
    required DateTime? createdAt,
    required dynamic type,
    required dynamic status,
    required dynamic createdByName,
    required dynamic panel,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Deal Tag & ID
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(6.r)),
                child: Text(
                  "SPECIAL OFFER",
                  style: GoogleFonts.montserrat(fontSize: 10.sp, fontWeight: FontWeight.w800, color: AppColors.seed, letterSpacing: 0.5),
                ),
              ),
              if (id != null)
                GestureDetector(
                  onTap: () => _copyToClipboard(id.toString(), "Deal ID"),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(6.r)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "ID: #$id",
                          style: GoogleFonts.montserrat(fontSize: 10.5.sp, fontWeight: FontWeight.w700, color: const Color(0xFF64748B)),
                        ),
                        SizedBox(width: 4.w),
                        Icon(Icons.copy_rounded, size: 11.sp, color: const Color(0xFF94A3B8)),
                      ],
                    ),
                  ),
                ),
            ],
          ),

          SizedBox(height: 10.h),

          // Title
          Text(
            title,
            style: GoogleFonts.montserrat(
              fontSize: 18.sp,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F172A),
              height: 1.35,
              letterSpacing: -0.3,
            ),
          ),

          SizedBox(height: 14.h),

          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          SizedBox(height: 12.h),

          // Metadata Pills (Date, Creator, Channel)
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              if (createdAt != null)
                _buildInfoPill(
                  icon: Icons.calendar_today_outlined,
                  label: _formatShortDate(createdAt),
                  iconColor: const Color(0xFF059669),
                  bgColor: const Color(0xFFF0FDF4),
                ),
              if (createdByName != null && createdByName.toString().trim().isNotEmpty)
                _buildInfoPill(
                  icon: Icons.verified_user_outlined,
                  label: createdByName.toString(),
                  iconColor: const Color(0xFF2563EB),
                  bgColor: const Color(0xFFEFF6FF),
                ),
              if (panel != null && panel.toString().trim().isNotEmpty)
                _buildInfoPill(
                  icon: Icons.public_rounded,
                  label: "Panel: ${panel.toString().toUpperCase()}",
                  iconColor: const Color(0xFF7C3AED),
                  bgColor: const Color(0xFFF5F3FF),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoPill({required IconData icon, required String label, required Color iconColor, required Color bgColor}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.5.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: iconColor.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.sp, color: iconColor),
          SizedBox(width: 5.w),
          Text(
            label,
            style: GoogleFonts.montserrat(fontSize: 11.sp, fontWeight: FontWeight.w600, color: const Color(0xFF334155)),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // VIDEO SECTION
  // -------------------------------------------------------------
  Widget _buildVideoSection(String videoUrl) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Row(
        children: [
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Icon(Icons.play_circle_fill_rounded, color: Colors.red.shade600, size: 26.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Promo Video Available",
                  style: GoogleFonts.montserrat(fontSize: 13.sp, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A)),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Watch promotional clip on official channel",
                  style: GoogleFonts.montserrat(fontSize: 11.sp, color: const Color(0xFF64748B)),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          GestureDetector(
            onTap: () => _launchVideoUrl(videoUrl),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: Colors.red.shade600,
                borderRadius: BorderRadius.circular(8.r),
                boxShadow: [BoxShadow(color: Colors.red.shade600.withValues(alpha: 0.3), blurRadius: 6, offset: const Offset(0, 2))],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.smart_display_rounded, size: 14.sp, color: Colors.white),
                  SizedBox(width: 4.w),
                  Text(
                    "Watch",
                    style: GoogleFonts.montserrat(fontSize: 11.5.sp, fontWeight: FontWeight.w700, color: Colors.white),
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
  // DESCRIPTION & OFFER TERMS
  // -------------------------------------------------------------
  Widget _buildDescriptionCard(dynamic description) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(8.r)),
                child: Icon(Icons.description_rounded, color: AppColors.seed, size: 16.sp),
              ),
              SizedBox(width: 8.w),
              Text(
                "Offer Details & Guidelines",
                style: GoogleFonts.montserrat(fontSize: 14.sp, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
              ),
            ],
          ),

          SizedBox(height: 12.h),

          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          SizedBox(height: 12.h),

          if (AppHtmlHelper.hasContent(description))
            AppHtmlView(data: description, textColor: const Color(0xFF334155), fontSize: 13.5.sp, lineHeight: 1.6)
          else
            Text(
              "Exclusive travel deals and special offers from Fly MM Trip. Contact our support desk for instant reservations and personalized assistance.",
              style: GoogleFonts.montserrat(fontSize: 13.sp, color: const Color(0xFF475569), height: 1.55),
            ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // SPECIFICATIONS CARD (FULL 10 FIELDS DISPLAY)
  // -------------------------------------------------------------
  Widget _buildSpecificationsCard({
    required dynamic id,
    required dynamic type,
    required dynamic status,
    required dynamic panel,
    required dynamic createdByName,
    required DateTime? createdAt,
    required dynamic video,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(color: const Color(0xFF2563EB).withValues(alpha: 0.10), borderRadius: BorderRadius.circular(8.r)),
                child: Icon(Icons.info_outline_rounded, color: const Color(0xFF2563EB), size: 16.sp),
              ),
              SizedBox(width: 8.w),
              Text(
                "Deal Information",
                style: GoogleFonts.montserrat(fontSize: 14.sp, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
              ),
            ],
          ),

          SizedBox(height: 12.h),

          _buildSpecRow("Deal ID", "#${id ?? 'N/A'}", copyable: id != null, copyText: id.toString()),
          _buildSpecRow("Category / Type", type?.toString().toUpperCase() ?? 'GENERAL'),
          _buildSpecRow("Current Status", status?.toString().toUpperCase() ?? 'ACTIVE', isHighlighted: true),
          if (panel != null) _buildSpecRow("Platform / Panel", panel.toString().toUpperCase()),
          if (createdByName != null) _buildSpecRow("Author / Creator", createdByName.toString()),
          if (createdAt != null) _buildSpecRow("Publish Date", _formatDate(createdAt)),
          if (video != null && video.toString().trim().isNotEmpty)
            _buildSpecRow("Video Reference", "Available", copyable: true, copyText: video.toString().trim()),
        ],
      ),
    );
  }

  Widget _buildSpecRow(String label, String value, {bool copyable = false, String? copyText, bool isHighlighted = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.5.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.montserrat(fontSize: 12.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B)),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: GoogleFonts.montserrat(
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w700,
                  color: isHighlighted ? const Color(0xFF059669) : const Color(0xFF0F172A),
                ),
              ),
              if (copyable && copyText != null) ...[
                SizedBox(width: 6.w),
                GestureDetector(
                  onTap: () => _copyToClipboard(copyText, label),
                  child: Icon(Icons.copy_rounded, size: 13.sp, color: const Color(0xFF94A3B8)),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // ACTION BUTTONS (BOTTOM BAR)
  // -------------------------------------------------------------
  Widget _buildActionButtons(String title, dynamic id) {
    return Row(
      children: [
        // Contact & Book Hotline Button
        Expanded(
          flex: 3,
          child: GestureDetector(
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.supportCenterPage);
            },
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 14.h),
              decoration: BoxDecoration(
                color: AppColors.seed,
                borderRadius: BorderRadius.circular(14.r),
                boxShadow: [BoxShadow(color: AppColors.seed.withValues(alpha: 0.32), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.headset_mic_rounded, color: Colors.white, size: 18.sp),
                  SizedBox(width: 8.w),
                  Text(
                    "Contact For This Deal",
                    style: GoogleFonts.montserrat(fontSize: 13.5.sp, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------
  // LOADING & ERROR STATES
  // -------------------------------------------------------------
  Widget _buildLoadingShimmer() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 36.w,
            height: 36.w,
            child: const CircularProgressIndicator(strokeWidth: 3, color: AppColors.seed),
          ),
          SizedBox(height: 14.h),
          Text(
            "Loading deal details...",
            style: GoogleFonts.montserrat(fontSize: 13.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, color: Colors.red.shade400, size: 48.sp),
            SizedBox(height: 12.h),
            Text(
              "Unable to load deal details",
              style: GoogleFonts.montserrat(fontSize: 15.sp, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A)),
            ),
            SizedBox(height: 6.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(fontSize: 12.sp, color: const Color(0xFF64748B)),
            ),
            SizedBox(height: 18.h),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
              ),
              onPressed: () {
                if (widget.id != null) {
                  context.read<SpecialOfferBloc>().add(GetSpecialOfferDetailsEvent(id: widget.id));
                }
              },
              icon: Icon(Icons.refresh_rounded, size: 16.sp, color: Colors.white),
              label: Text(
                "Retry",
                style: GoogleFonts.montserrat(fontSize: 12.sp, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
