import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
// import '../../../../core/constant/app_urls.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/local_db/auth_db.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../home/presentation/widgets/home_bottom_nav_bar.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../widgets/profile_card.dart';

class AccountPage extends StatefulWidget {
  final bool fromBottomNav;
  const AccountPage({super.key, this.fromBottomNav = true});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _isLoggedIn = ValueNotifier<bool>(false);
  final _isPolicyExpanded = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  @override
  void didUpdateWidget(covariant AccountPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    final token = await getIt<AuthLocalDB>().getToken();
    final loggedIn = token != null && token.isNotEmpty;
    _isLoggedIn.value = loggedIn;

    if (loggedIn && mounted) {
      context.read<ProfileBloc>().add(GetProfileEvent());
    }
  }

  @override
  void dispose() {
    _isLoggedIn.dispose();
    _isPolicyExpanded.dispose();
    super.dispose();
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
        appBar: const CustomAppBar(
          title: 'Account',
          showBackButton: false,
        ),
        body: Stack(
          children: [
            Positioned.fill(
              child: ValueListenableBuilder<bool>(
                valueListenable: _isLoggedIn,
                builder: (context, isLoggedIn, _) {
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 110.h),
                    child: isLoggedIn ? _buildLoggedInContent(context) : _buildLoggedOutContent(context),
                  );
                },
              ),
            ),
            if (!widget.fromBottomNav) const Positioned(left: 0, right: 0, bottom: 0, child: HomeBottomNavBar(currentIndex: 3)),
          ],
        ),
      ),
    );
  }

  Widget _buildLoggedInContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ProfileCard(),
        SizedBox(height: 20.h),

        _buildSectionTitle('PROFILE'),
        _buildSectionGroup([
          _buildSettingItem(
            icon: Icons.person_outline_rounded,
            label: 'Personal Settings',
            onTap: () => Navigator.pushNamed(context, AppRoutes.profileSettings),
          ),
          _buildSettingItem(
            icon: Icons.lock_outline_rounded,
            label: 'Change Password',
            onTap: () => Navigator.pushNamed(context, AppRoutes.changePasswordacc),
          ),
        ]),
        SizedBox(height: 18.h),

        _buildSectionTitle('BOOKINGS'),
        _buildSectionGroup([
          _buildSettingItem(
            icon: Icons.flight_takeoff_rounded,
            label: 'Flight Bookings',
            onTap: () => Navigator.pushNamed(context, AppRoutes.flightBookingListScreen),
          ),
          _buildSettingItem(
            icon: Icons.tour_outlined,
            label: 'Tour Bookings',
            onTap: () => Navigator.pushNamed(context, AppRoutes.tourPackageBookingListPage),
          ),
          // _buildSettingItem(
          //   icon: Icons.mosque_outlined,
          //   label: 'Umrah Bookings',
          //   onTap: () => Navigator.pushNamed(context, AppRoutes.umrahBookingListPage),
          // ),
          _buildSettingItem(
            icon: Icons.badge_outlined,
            label: 'Visa Applications',
            onTap: () => Navigator.pushNamed(context, AppRoutes.visaApplicationListPage),
          ),
        ]),
        SizedBox(height: 18.h),

        _buildSectionTitle('PAYMENTS'),
        _buildSectionGroup([
          _buildSettingItem(
            icon: Icons.receipt_long_outlined,
            label: 'Payment Invoice',
            onTap: () => Navigator.pushNamed(context, AppRoutes.invoiceListScreen),
          ),
          _buildSettingItem(
            icon: Icons.account_balance_outlined,
            label: 'Manual Bank Transfer',
            onTap: () => Navigator.pushNamed(context, AppRoutes.manualBankTransferListPage),
          ),
          _buildSettingItem(
            icon: Icons.receipt_outlined,
            label: 'Money Receipts',
            onTap: () => Navigator.pushNamed(context, AppRoutes.moneyReceiptListPage),
          ),
        ]),
        SizedBox(height: 18.h),

        _buildSectionTitle('PREFERENCES & SUPPORT'),
        _buildSectionGroup([
          _buildSettingItem(
            icon: Icons.group_outlined,
            label: 'Travelers',
            onTap: () => Navigator.pushNamed(context, AppRoutes.travelerListPage),
          ),
          _buildSettingItem(
            icon: Icons.help_outline_rounded,
            label: 'Booking Support',
            onTap: () => Navigator.pushNamed(context, AppRoutes.bookingSupportListPage),
          ),
          _buildExpandablePolicyItem(),
          _buildSettingItem(
            icon: Icons.headset_mic_outlined,
            label: 'Contact Us',
            onTap: () => Navigator.pushNamed(context, AppRoutes.supportCenterPage),
          ),
        ]),
        SizedBox(height: 18.h),

        // Isolated destructive actions (UK fintech/travel UX pattern)
        _buildSectionGroup([
          _buildSettingItem(
            icon: Icons.logout_rounded,
            label: 'Log Out',
            textColor: AppColors.seed,
            iconColor: AppColors.seed,
            iconBgColor: AppColors.seedLightest,
            showChevron: false,
            onTap: () => _showConfirmationDialog(
              context: context,
              title: 'Log out?',
              message: 'You will need to sign in again to access your bookings and saved travelers.',
              confirmLabel: 'Log Out',
              confirmColor: AppColors.seed,
              onConfirm: () => _clearSessionAndRedirect(context),
            ),
          ),
          _buildSettingItem(
            icon: Icons.delete_outline_rounded,
            label: 'Delete Account',
            textColor: const Color(0xFFB91C1C),
            iconColor: const Color(0xFFB91C1C),
            iconBgColor: const Color(0xFFFEF2F2),
            showChevron: false,
            onTap: () => _showConfirmationDialog(
              context: context,
              title: 'Delete account?',
              message: 'Are you sure you want to permanently delete your account? This action cannot be undone.',
              confirmLabel: 'Delete',
              confirmColor: const Color(0xFFB91C1C),
              onConfirm: () => _clearSessionAndRedirect(context),
            ),
          ),
        ]),
        SizedBox(height: 24.h),

        // _buildVersionFooter(),
      ],
    );
  }

  Widget _buildLoggedOutContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Branded Hero Sign-In Card (matches Splash, Auth & logged-in ProfileCard)
        Container(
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
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 22.h, 20.w, 20.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44.w,
                          height: 44.w,
                          padding: EdgeInsets.all(7.w),
                          decoration: const BoxDecoration(
                            color: AppColors.surface,
                            shape: BoxShape.circle,
                          ),
                          child: Image.asset(
                            AppImages.splashIcon,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) => Icon(
                              Icons.flight_takeoff_rounded,
                              color: AppColors.seed,
                              size: 22.sp,
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome to Fly MM Trip',
                                style: GoogleFonts.montserrat(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.surface,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                'Your Trusted Travel Partner',
                                style: GoogleFonts.montserrat(
                                  fontSize: 11.5.sp,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.surface.withValues(alpha: 0.72),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),
                    Text(
                      'Sign in to manage bookings, view e-tickets, and enjoy faster checkout across flights, hotels, and visas.',
                      style: GoogleFonts.montserrat(
                        fontSize: 12.sp,
                        height: 1.45,
                        color: AppColors.surface.withValues(alpha: 0.80),
                      ),
                    ),
                    SizedBox(height: 18.h),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 44.h,
                            child: ElevatedButton(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                Navigator.pushNamed(context, AppRoutes.signIn);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.seed,
                                foregroundColor: AppColors.surface,
                                elevation: 0,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24.r),
                                ),
                              ),
                              child: Text(
                                'Log In',
                                style: GoogleFonts.montserrat(
                                  fontSize: 13.5.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: SizedBox(
                            height: 44.h,
                            child: OutlinedButton(
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                Navigator.pushNamed(context, AppRoutes.signUp);
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.surface,
                                side: BorderSide(
                                  color: AppColors.surface.withValues(alpha: 0.45),
                                  width: 1.2,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24.r),
                                ),
                              ),
                              child: Text(
                                'Sign Up',
                                style: GoogleFonts.montserrat(
                                  fontSize: 13.5.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 22.h),

        _buildSectionTitle('SUPPORT & LEGAL'),
        _buildSectionGroup([
          _buildExpandablePolicyItem(),
          _buildSettingItem(
            icon: Icons.headset_mic_outlined,
            label: 'Contact Us',
            onTap: () => Navigator.pushNamed(context, AppRoutes.supportCenterPage),
          ),
        ]),
        SizedBox(height: 28.h),

        // _buildVersionFooter(),
      ],
    );
  }

  Future<void> _clearSessionAndRedirect(BuildContext context) async {
    await getIt<AuthLocalDB>().removeAll();
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.home,
        (route) => false,
        arguments: {'initialIndex': 3, 'showGreeting': false},
      );
    }
  }

  void _showConfirmationDialog({
    required BuildContext context,
    required String title,
    required String message,
    required String confirmLabel,
    required Color confirmColor,
    required Future<void> Function() onConfirm,
  }) {
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        titlePadding: EdgeInsets.fromLTRB(22.w, 22.h, 22.w, 8.h),
        contentPadding: EdgeInsets.fromLTRB(22.w, 0, 22.w, 20.h),
        actionsPadding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
        title: Text(
          title,
          style: GoogleFonts.montserrat(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          message,
          style: GoogleFonts.montserrat(
            fontSize: 13.sp,
            height: 1.45,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
            child: Text(
              'Cancel',
              style: GoogleFonts.montserrat(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: confirmColor,
              foregroundColor: AppColors.surface,
              elevation: 0,
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
            onPressed: () async {
              Navigator.pop(dialogContext);
              await onConfirm();
            },
            child: Text(
              confirmLabel,
              style: GoogleFonts.montserrat(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget _buildVersionFooter() {
  //   return Center(
  //     child: Text(
  //       'FLY MM TRIP  •  v${AppUrls.currentVersion}',
  //       style: GoogleFonts.montserrat(
  //         fontSize: 10.5.sp,
  //         fontWeight: FontWeight.w600,
  //         color: AppColors.textSecondary.withValues(alpha: 0.60),
  //         letterSpacing: 1.2,
  //       ),
  //     ),
  //   );
  // }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w, bottom: 8.h),
      child: Text(
        title,
        style: GoogleFonts.montserrat(
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _buildSectionGroup(List<Widget> items) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.75), width: 1.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: List.generate(items.length, (index) {
          if (index == items.length - 1) return items[index];
          return Column(
            children: [
              items[index],
              Divider(height: 1, indent: 60.w, endIndent: 14.w, color: AppColors.borderLight),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? textColor,
    Color? iconColor,
    Color? iconBgColor,
    bool showChevron = true,
  }) {
    final resolvedIconColor = iconColor ?? AppColors.textPrimary;
    final resolvedBgColor = iconBgColor ?? AppColors.borderLight;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        splashColor: Colors.transparent,
        highlightColor: AppColors.textPrimary.withValues(alpha: 0.045),
        canRequestFocus: false,
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
          child: Row(
            children: [
              Container(
                width: 34.w,
                height: 34.w,
                decoration: BoxDecoration(
                  color: resolvedBgColor,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(icon, size: 18.sp, color: resolvedIconColor),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.montserrat(
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w600,
                    color: textColor ?? AppColors.textPrimary,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
              if (showChevron)
                Icon(
                  Icons.chevron_right_rounded,
                  size: 19.sp,
                  color: AppColors.textSecondary.withValues(alpha: 0.55),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExpandablePolicyItem() {
    return ValueListenableBuilder<bool>(
      valueListenable: _isPolicyExpanded,
      builder: (context, isExpanded, _) {
        return Column(
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                splashFactory: NoSplash.splashFactory,
                splashColor: Colors.transparent,
                highlightColor: AppColors.textPrimary.withValues(alpha: 0.045),
                canRequestFocus: false,
                onTap: () {
                  FocusManager.instance.primaryFocus?.unfocus();
                  HapticFeedback.selectionClick();
                  _isPolicyExpanded.value = !_isPolicyExpanded.value;
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
                  child: Row(
                    children: [
                      Container(
                        width: 34.w,
                        height: 34.w,
                        decoration: BoxDecoration(
                          color: isExpanded ? AppColors.seedLightest : AppColors.borderLight,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Icon(
                          Icons.policy_outlined,
                          size: 18.sp,
                          color: isExpanded ? AppColors.seed : AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          'Policy',
                          style: GoogleFonts.montserrat(
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.w600,
                            color: isExpanded ? AppColors.seed : AppColors.textPrimary,
                            letterSpacing: -0.1,
                          ),
                        ),
                      ),
                      AnimatedRotation(
                        turns: isExpanded ? 0.25 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        child: Icon(
                          Icons.chevron_right_rounded,
                          size: 19.sp,
                          color: isExpanded ? AppColors.seed : AppColors.textSecondary.withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 220),
              crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              firstChild: const SizedBox.shrink(),
              secondChild: Container(
                margin: EdgeInsets.only(left: 14.w, right: 14.w, top: 2.h, bottom: 10.h),
                decoration: BoxDecoration(
                  color: AppColors.scaffoldBg,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: AppColors.border.withValues(alpha: 0.65)),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    _buildSubPolicyItem(
                      icon: Icons.confirmation_number_outlined,
                      label: '1. Booking Policy',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.bookingPolicy),
                    ),
                    Divider(height: 1, indent: 44.w, endIndent: 10.w, color: AppColors.border.withValues(alpha: 0.55)),
                    _buildSubPolicyItem(
                      icon: Icons.shield_outlined,
                      label: '2. Privacy Policy',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.privacyPolicy),
                    ),
                    Divider(height: 1, indent: 44.w, endIndent: 10.w, color: AppColors.border.withValues(alpha: 0.55)),
                    _buildSubPolicyItem(
                      icon: Icons.article_outlined,
                      label: '3. Terms & Conditions',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.termsAndConditions),
                    ),
                    Divider(height: 1, indent: 44.w, endIndent: 10.w, color: AppColors.border.withValues(alpha: 0.55)),
                    _buildSubPolicyItem(
                      icon: Icons.published_with_changes_rounded,
                      label: '4. Cancellation & Refund Policy',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.cancellationRefundPolicy),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSubPolicyItem({required IconData icon, required String label, required VoidCallback onTap}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        splashColor: Colors.transparent,
        highlightColor: AppColors.textPrimary.withValues(alpha: 0.045),
        canRequestFocus: false,
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
          child: Row(
            children: [
              Container(
                width: 26.w,
                height: 26.w,
                decoration: BoxDecoration(
                  color: AppColors.seedLightest,
                  borderRadius: BorderRadius.circular(7.r),
                ),
                child: Icon(icon, size: 14.sp, color: AppColors.seed),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.montserrat(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 16.sp,
                color: AppColors.textSecondary.withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
