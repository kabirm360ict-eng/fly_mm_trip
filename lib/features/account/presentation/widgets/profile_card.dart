import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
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
        String name = 'User Name';
        String email = 'user@example.com';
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
          if (name.isEmpty) name = isValid(data?.username) ? data!.username.toString() : 'User';

          email = isValid(data?.email) ? data!.email.toString() : '';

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

        return Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: AppColors.seed,
            image: const DecorationImage(image: AssetImage(AppImages.profileCardBg), fit: BoxFit.cover),
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [BoxShadow(color: AppColors.seed.withValues(alpha: 0.35), blurRadius: 8, offset: const Offset(0, 3))],
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: (photoUrl != null && photoUrl.isNotEmpty)
                    ? () => AppImagePreviewDialog.show(context, imageUrl: photoUrl)
                    : null,
                child: Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 1.5),
                  ),
                  child: CircleAvatar(
                    radius: 24.r,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    backgroundImage: photoUrl != null ? CachedNetworkImageProvider(photoUrl) : null,
                    child: photoUrl == null ? Icon(Icons.person, size: 24.sp, color: Colors.white) : null,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [Shadow(color: Colors.black.withValues(alpha: 0.35), offset: const Offset(0, 1), blurRadius: 3)],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (email.isNotEmpty) ...[
                      SizedBox(height: 2.h),
                      Text(
                        email,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.white.withValues(alpha: 0.9),
                          shadows: [Shadow(color: Colors.black.withValues(alpha: 0.3), offset: const Offset(0, 1), blurRadius: 2)],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
