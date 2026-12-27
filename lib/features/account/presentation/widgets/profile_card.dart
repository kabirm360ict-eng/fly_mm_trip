import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/widgets/app_image_preview_dialog.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';

class ProfileCard extends StatelessWidget {
  const ProfileCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        String name = 'Traveler';
        String email = '';
        String? photoUrl;

        bool isValid(dynamic v) {
          if (v == null) return false;
          final s = v.toString().trim().toLowerCase();
          return s.isNotEmpty && s != 'null' && s != 'undefined' && s != '--';
        }

        if (state is ProfileSuccessState) {
          final data = state.profileEntities.data;

          final fName = isValid(data?.firstName) ? data!.firstName.toString().trim() : '';
          final lName = isValid(data?.lastName) ? data!.lastName.toString().trim() : '';
          name = '$fName $lName'.trim();
          if (name.isEmpty) {
            name = isValid(data?.username) ? data!.username.toString().trim() : 'Traveler';
          }

          email = isValid(data?.email) ? data!.email.toString().trim() : '';

          final photoStr = data?.photo?.toString();
          if (isValid(photoStr)) {
            if (photoStr!.startsWith('http')) {
              photoUrl = photoStr;
            } else {
              final cleanPhotoStr = photoStr.startsWith('/') ? photoStr.substring(1) : photoStr;
              photoUrl = "${AppUrls.imageBaseUrl}/$cleanPhotoStr";
            }
          }
        }

        final initials = _buildInitials(name);

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.heroDarkStart, AppColors.heroDarkEnd],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.heroDarkStart.withValues(alpha: 0.16),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              // Subtle world map atmospheric texture
              Positioned.fill(
                child: Opacity(
                  opacity: 0.10,
                  child: Image.asset(AppImages.bg, fit: BoxFit.cover),
                ),
              ),
              // Ambient crimson radial glow
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0.95, -0.85),
                      radius: 1.15,
                      colors: [
                        AppColors.seed.withValues(alpha: 0.26),
                        AppColors.seed.withValues(alpha: 0.05),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    Navigator.pushNamed(context, AppRoutes.profileSettings);
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                    child: Row(
                      children: [
                        // Avatar (tap to preview photo)
                        GestureDetector(
                          onTap: (photoUrl != null && photoUrl.isNotEmpty)
                              ? () => AppImagePreviewDialog.show(context, imageUrl: photoUrl)
                              : null,
                          child: Container(
                            padding: EdgeInsets.all(2.w),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.surface.withValues(alpha: 0.35),
                                width: 1.5,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 26.r,
                              backgroundColor: AppColors.surface.withValues(alpha: 0.14),
                              backgroundImage: photoUrl != null ? CachedNetworkImageProvider(photoUrl) : null,
                              child: photoUrl == null
                                  ? Text(
                                      initials,
                                      style: GoogleFonts.montserrat(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.surface,
                                        letterSpacing: 0.5,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        SizedBox(width: 14.w),

                        // Name & Email
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                name,
                                style: GoogleFonts.montserrat(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.surface,
                                  letterSpacing: -0.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (email.isNotEmpty) ...[
                                SizedBox(height: 3.h),
                                Text(
                                  email,
                                  style: GoogleFonts.montserrat(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.surface.withValues(alpha: 0.72),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                        SizedBox(width: 10.w),

                        // Subtle Edit Indicator
                        Container(
                          width: 32.w,
                          height: 32.w,
                          decoration: BoxDecoration(
                            color: AppColors.surface.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.surface.withValues(alpha: 0.18),
                              width: 1.0,
                            ),
                          ),
                          child: Icon(
                            Icons.edit_outlined,
                            size: 15.sp,
                            color: AppColors.surface.withValues(alpha: 0.92),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _buildInitials(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
