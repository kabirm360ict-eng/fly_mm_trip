import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/local_db/auth_db.dart';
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
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          automaticallyImplyLeading: false,
          title: Text(
            'Account',
            style: GoogleFonts.montserrat(
              fontSize: 17.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: -0.2,
            ),
          ),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, thickness: 1, color: AppColors.borderLight),
          ),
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ProfileCard(),
        SizedBox(height: 16.h),
        _buildSectionTitle('PROFILE'),
        _buildSectionGroup([
          _buildSettingItem(
            icon: Icons.person_outline,
            label: 'Personal Settings',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.profileSettings);
            },
          ),
          _buildSettingItem(
            icon: Icons.lock_outline_rounded,
            label: 'Change Password',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.changePasswordacc);
            },
          ),
        ]),
        // SizedBox(height: 16.h),
        // _buildSectionTitle('BOOKINGS'),
        // _buildSectionGroup([
        //   _buildSettingItem(
        //     icon: Icons.flight_takeoff_rounded,
        //     label: 'Flight Bookings',
        //     onTap: () {
        //       if (!AuthService.isLoggedIn) {
        //         Navigator.pushNamed(
        //           context,
        //           AppRoutes.signIn,
        //           arguments: SignInPageArgs(targetRoute: AppRoutes.flightBookingListScreen),
        //         );
        //         return;
        //       }
        //       Navigator.pushNamed(context, AppRoutes.flightBookingListScreen);
        //     },
        //   ),
        // ]),
        SizedBox(height: 16.h),
        _buildSectionTitle('BOOKINGS'),

        _buildSectionGroup([
          _buildSettingItem(
            icon: Icons.flight_takeoff_outlined,
            label: 'Flight Bookings',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.flightBookingListScreen);
            },
          ),
          // _buildSettingItem(
          //   icon: Icons.hotel_outlined,
          //   label: 'Hotel Booking',
          //   onTap: () {
          //     Navigator.pushNamed(context, AppRoutes.moneyReceiptListPage);
          //   },
          // ),
          _buildSettingItem(
            icon: Icons.tour_outlined,
            label: 'Tour Bookings',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.tourPackageBookingListPage);
            },
          ),
          _buildSettingItem(
            icon: Icons.mosque_outlined,
            label: 'Umrah Bookings',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.umrahBookingListPage);
            },
          ),
          _buildSettingItem(
            icon: Icons.badge_outlined,
            label: 'Visa Applications',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.visaApplicationListPage);
            },
          ),
        ]),
        SizedBox(height: 16.h),
        _buildSectionTitle('PAYMENTS'),
        _buildSectionGroup([
          _buildSettingItem(
            icon: Icons.receipt_long_outlined,
            label: 'Payment Invoice',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.invoiceListScreen);
            },
          ),
          _buildSettingItem(
            icon: Icons.account_balance,
            label: 'Manual Bank Transfer',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.manualBankTransferListPage);
            },
          ),
          _buildSettingItem(
            icon: Icons.receipt_outlined,
            label: 'Money Receipts',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.moneyReceiptListPage);
            },
          ),
        ]),
        SizedBox(height: 16.h),
        _buildSectionTitle('OTHERS'),
        _buildSectionGroup([
          _buildSettingItem(
            icon: Icons.group_outlined,
            label: 'Travelers',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.travelerListPage);
            },
          ),
          _buildSettingItem(
            icon: Icons.help_outline_rounded,
            label: 'Booking Support',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.bookingSupportListPage);
            },
          ),
          _buildExpandablePolicyItem(),
          _buildSettingItem(
            icon: Icons.headset_mic_outlined,
            label: 'Contact Us',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.supportCenterPage);
            },
          ),
          _buildSettingItem(
            icon: Icons.logout_rounded,
            label: 'Logout',
            textColor: AppColors.seed,
            iconColor: AppColors.seed,
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Log out?'),
                  content: const Text('You will be logged out of your account.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: AppColors.seed),
                      onPressed: () async {
                        await getIt<AuthLocalDB>().removeAll();
                        if (context.mounted) {
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            AppRoutes.home,
                            (route) => false,
                            arguments: {'initialIndex': 3, 'showGreeting': false},
                          );
                        }
                      },
                      child: const Text('Log out'),
                    ),
                  ],
                ),
              );
            },
          ),
          _buildSettingItem(
            icon: Icons.delete_outline_rounded,
            label: 'Delete Account',
            textColor: Colors.red.shade700,
            iconColor: Colors.red.shade700,
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Delete Account?'),
                  content: const Text('Are you sure you want to delete your account?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
                      onPressed: () async {
                        await getIt<AuthLocalDB>().removeAll();
                        if (context.mounted) {
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            AppRoutes.home,
                            (route) => false,
                            arguments: {'initialIndex': 3, 'showGreeting': false},
                          );
                        }
                      },
                      child: const Text('Delete Account'),
                    ),
                  ],
                ),
              );
            },
          ),
        ]),
        SizedBox(height: 32.h),
      ],
    );
  }

  Widget _buildLoggedOutContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Branded Hero Sign-In Card (matches Splash & Auth system)
        Container(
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
              // Subtle world map texture
              Positioned.fill(
                child: Opacity(
                  opacity: 0.11,
                  child: Image.asset(AppImages.bg, fit: BoxFit.cover),
                ),
              ),
              // Smooth crimson radial glow
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0.95, -0.9),
                      radius: 1.1,
                      colors: [
                        AppColors.seed.withValues(alpha: 0.28),
                        AppColors.seed.withValues(alpha: 0.06),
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
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.supportCenterPage);
            },
          ),
        ]),
        SizedBox(height: 28.h),

        Center(
          child: Text(
            'FLY MM TRIP  •  v${AppUrls.currentVersion}',
            style: GoogleFonts.montserrat(
              fontSize: 10.5.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary.withValues(alpha: 0.65),
              letterSpacing: 1.2,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w, bottom: 8.h),
      child: Text(
        title,
        style: GoogleFonts.montserrat(
          fontSize: 11.5.sp,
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
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: Column(
        children: List.generate(items.length, (index) {
          if (index == items.length - 1) return items[index];
          return Column(
            children: [
              items[index],
              Divider(height: 1, indent: 52.w, endIndent: 14.w, color: AppColors.borderLight),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildSettingItem({required IconData icon, required String label, required VoidCallback onTap, Color? textColor, Color? iconColor}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(color: (iconColor ?? Colors.black87).withValues(alpha: 0.05), shape: BoxShape.circle),
                child: Icon(icon, size: 18.sp, color: iconColor ?? Colors.black87),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: textColor ?? Colors.black87),
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, size: 12.sp, color: Colors.grey.shade400),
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
                onTap: () {
                  _isPolicyExpanded.value = !_isPolicyExpanded.value;
                },
                borderRadius: BorderRadius.circular(12.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          color: (isExpanded ? AppColors.seed : Colors.black87).withValues(alpha: 0.05),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.policy_outlined, size: 18.sp, color: isExpanded ? AppColors.seed : Colors.black87),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          'Policy',
                          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: isExpanded ? AppColors.seed : Colors.black87),
                        ),
                      ),
                      AnimatedRotation(
                        turns: isExpanded ? 0.25 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(Icons.arrow_forward_ios_rounded, size: 12.sp, color: isExpanded ? AppColors.seed : Colors.grey.shade400),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 240),
              crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              firstChild: const SizedBox.shrink(),
              secondChild: Container(
                margin: EdgeInsets.only(left: 14.w, right: 14.w, top: 2.h, bottom: 8.h),
                padding: EdgeInsets.symmetric(vertical: 4.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    _buildSubPolicyItem(
                      icon: Icons.confirmation_number_outlined,
                      label: '1. Booking policy',
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.bookingPolicy);
                      },
                    ),
                    Divider(height: 1, indent: 36.w, endIndent: 8.w, color: Colors.grey.shade200),
                    _buildSubPolicyItem(
                      icon: Icons.shield_outlined,
                      label: '2. Privacy Policy',
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.privacyPolicy);
                      },
                    ),
                    Divider(height: 1, indent: 36.w, endIndent: 8.w, color: Colors.grey.shade200),
                    _buildSubPolicyItem(
                      icon: Icons.article_outlined,
                      label: '3. Terms & Conditions',
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.termsAndConditions);
                      },
                    ),
                    Divider(height: 1, indent: 36.w, endIndent: 8.w, color: Colors.grey.shade200),
                    _buildSubPolicyItem(
                      icon: Icons.published_with_changes_rounded,
                      label: '4. Cancellation & Refund Policy',
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.cancellationRefundPolicy);
                      },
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
        onTap: onTap,
        borderRadius: BorderRadius.circular(8.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(5.w),
                decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(6.r)),
                child: Icon(icon, size: 14.sp, color: AppColors.seed),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: const Color(0xFF1E293B)),
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, size: 10.sp, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }
}
