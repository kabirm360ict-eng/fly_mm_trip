import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constant/app_colors.dart';
import '../constant/app_images.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final bool isDarkTheme;
  final Color? backgroundColor;
  final bool centerTitle;
  final bool showBackButton;

  const CustomAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.isDarkTheme = true,
    this.backgroundColor,
    this.centerTitle = true,
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final canPop = showBackButton && Navigator.canPop(context);
    final useBrandedHero = backgroundColor == null;
    final foregroundColor = AppColors.surface;

    return AppBar(
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      backgroundColor: backgroundColor ?? Colors.transparent,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      automaticallyImplyLeading: false,
      centerTitle: centerTitle,
      titleSpacing: centerTitle ? NavigationToolbar.kMiddleSpacing : 14.w,
      leadingWidth: canPop ? 56.w : null,
      leading: canPop
          ? Center(
              child: Padding(
                padding: EdgeInsets.only(left: 14.w),
                child: Material(
                  color: AppColors.surface.withValues(alpha: 0.14),
                  shape: CircleBorder(
                    side: BorderSide(
                      color: AppColors.surface.withValues(alpha: 0.24),
                      width: 1.0,
                    ),
                  ),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.pop(context),
                    child: SizedBox(
                      width: 36.w,
                      height: 36.w,
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: foregroundColor,
                        size: 15.sp,
                      ),
                    ),
                  ),
                ),
              ),
            )
          : null,
      shape: useBrandedHero
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20.r)),
            )
          : null,
      clipBehavior: useBrandedHero ? Clip.antiAlias : Clip.none,
      flexibleSpace: useBrandedHero
          ? Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(AppColors.heroDarkStart, AppColors.heroDarkEnd, 0.35)!,
                    Color.lerp(AppColors.heroDarkEnd, AppColors.surface, 0.14)!,
                  ],
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Opacity(
                    opacity: 0.08,
                    child: Image.asset(
                      AppImages.bg,
                      fit: BoxFit.cover,
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0.95, -0.9),
                        radius: 1.1,
                        colors: [
                          AppColors.seed.withValues(alpha: 0.18),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      height: 1.2,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.surface.withValues(alpha: 0.0),
                            AppColors.seed.withValues(alpha: 0.35),
                            AppColors.surface.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )
          : null,
      title: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: centerTitle ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.w700,
              color: foregroundColor,
              fontSize: 16.5.sp,
              letterSpacing: -0.2,
            ),
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            SizedBox(height: 1.h),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.montserrat(
                fontSize: 11.sp,
                color: foregroundColor.withValues(alpha: 0.76),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
      actions: actions,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight + (subtitle != null && subtitle!.isNotEmpty ? 6 : 0));
}
