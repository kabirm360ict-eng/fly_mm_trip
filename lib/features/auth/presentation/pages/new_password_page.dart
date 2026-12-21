import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../../../../core/utilities/wavy_header_clipper.dart';
import '../../../../core/widgets/app_text_form_field.dart';
import '../../domain/entities/change_password_request_entities.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/form_validator.dart';

class ChangePasswordArgs {
  final String email;
  final String token;

  ChangePasswordArgs({required this.email, required this.token});
}

class ChangePasswordPage extends StatefulWidget {
  final ChangePasswordArgs args;

  const ChangePasswordPage({super.key, required this.args});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void _onChangePasswordSubmitted() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
        AuthChangePasswordEvent(
          changePasswordRequestEntities: ChangePasswordRequestEntities(
            email: widget.args.email,
            token: widget.args.token,
            password: _passwordController.text,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthChangePasswordSuccessState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      state.changePasswordResponseEntities.message ?? 'Password updated successfully!',
                      style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              backgroundColor: const Color(0xFF10B981),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
          );
          Navigator.popUntil(context, (route) => route.isFirst);
        } else if (state is AuthChangePasswordFailureState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error_outline_rounded, color: Colors.white, size: 20),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      state.message,
                      style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
              backgroundColor: const Color(0xFFE51B25),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          top: false,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Stack(
                  children: [
                    // Wavy Header Background
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: ClipPath(
                        clipper: WavyHeaderClipper(),
                        child: Container(
                          height: 300.h,
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFFE51B25), Color(0xFFC0151E), Color(0xFF9E0F17)],
                            ),
                          ),
                          child: Stack(
                            children: [
                              // World Map Texture
                              Positioned.fill(
                                child: Opacity(opacity: 0.16, child: Image.asset(AppImages.bg, fit: BoxFit.cover)),
                              ),

                              // Header Content
                              SafeArea(
                                bottom: false,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 8.h),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Top Row with Back Button
                                      if (Navigator.canPop(context))
                                        GestureDetector(
                                          onTap: () => Navigator.pop(context),
                                          child: Container(
                                            padding: EdgeInsets.all(8.w),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withValues(alpha: 0.18),
                                              shape: BoxShape.circle,
                                              border: Border.all(color: Colors.white.withValues(alpha: 0.25), width: 0.8),
                                            ),
                                            child: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 16.sp),
                                          ),
                                        )
                                      else
                                        SizedBox(height: 34.h),

                                      SizedBox(height: 10.h),

                                      // Brand Emblem & Tagline
                                      Center(
                                        child: Column(
                                          children: [
                                            // Floating Elevated White Badge for Logo
                                            Container(
                                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius: BorderRadius.circular(14.r),
                                                boxShadow: [
                                                  BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 16, offset: const Offset(0, 4)),
                                                ],
                                              ),
                                              child: Image.asset(
                                                AppImages.appLogo,
                                                height: 24.h,
                                                fit: BoxFit.contain,
                                                errorBuilder: (context, error, stackTrace) =>
                                                    Image.asset(AppImages.logo, height: 24.h, fit: BoxFit.contain),
                                              ),
                                            ),

                                            SizedBox(height: 10.h),

                                            Text(
                                              "Your Gateway to the World",
                                              style: GoogleFonts.montserrat(
                                                color: Colors.white,
                                                fontSize: 13.sp,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 0.3,
                                              ),
                                            ),

                                            SizedBox(height: 3.h),

                                            Text(
                                              "FLIGHTS • HOTELS • VISA • TOURS • UMRAH",
                                              style: GoogleFonts.montserrat(
                                                color: Colors.white.withValues(alpha: 0.82),
                                                fontSize: 8.5.sp,
                                                fontWeight: FontWeight.w600,
                                                letterSpacing: 1.1,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Content Form
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 255.h),

                            // Heading Section
                            Text(
                              "New Password",
                              style: GoogleFonts.montserrat(
                                fontSize: 30.sp,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF0F172A),
                                letterSpacing: -0.5,
                              ),
                            ),
                            SizedBox(height: 6.h),

                            // Underline indicator
                            Container(
                              height: 3.5.h,
                              width: 36.w,
                              decoration: BoxDecoration(color: AppColors.seed, borderRadius: BorderRadius.circular(2.r)),
                            ),
                            SizedBox(height: 8.h),

                            Text(
                              "Create a strong new password that is safe and easy to remember.",
                              style: GoogleFonts.montserrat(fontSize: 12.5.sp, color: const Color(0xFF64748B), height: 1.4),
                            ),
                            SizedBox(height: 32.h),

                            // Password Field
                            AppTextFormField(
                              label: "New Password",
                              controller: _passwordController,
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              validator: FormValidators.validatePassword,
                              placeholder: "Enter new password",
                              isPassword: true,
                              prefixIcon: Icon(Icons.lock_outline_rounded, size: 20.sp, color: Colors.black45),
                            ),
                            SizedBox(height: 32.h),

                            // Update Button
                            BlocBuilder<AuthBloc, AuthState>(
                              builder: (context, state) {
                                final isLoading = state is AuthChangePasswordLoadingState;
                                return Container(
                                  width: double.infinity,
                                  height: 48.h,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14.r),
                                    gradient: LinearGradient(
                                      colors: isLoading
                                          ? [AppColors.seed.withValues(alpha: 0.7), AppColors.seed.withValues(alpha: 0.7)]
                                          : [const Color(0xFFFF3333), AppColors.seed],
                                    ),
                                    boxShadow: [BoxShadow(color: AppColors.seed.withValues(alpha: 0.32), blurRadius: 14, offset: const Offset(0, 5))],
                                  ),
                                  child: ElevatedButton(
                                    onPressed: isLoading ? null : _onChangePasswordSubmitted,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      shadowColor: Colors.transparent,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                                    ),
                                    child: isLoading
                                        ? Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              SizedBox(
                                                height: 18.h,
                                                width: 18.h,
                                                child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                              ),
                                              SizedBox(width: 10.w),
                                              Text(
                                                "Updating Password...",
                                                style: GoogleFonts.montserrat(fontSize: 14.sp, fontWeight: FontWeight.w600, color: Colors.white),
                                              ),
                                            ],
                                          )
                                        : Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                "Update Password",
                                                style: GoogleFonts.montserrat(
                                                  fontSize: 15.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.white,
                                                  letterSpacing: 0.3,
                                                ),
                                              ),
                                              SizedBox(width: 8.w),
                                              const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                                            ],
                                          ),
                                  ),
                                );
                              },
                            ),
                            SizedBox(height: 20.h),

                            // // Security Assurance Tag
                            // Row(
                            //   mainAxisAlignment: MainAxisAlignment.center,
                            //   children: [
                            //     Icon(Icons.verified_user_outlined, size: 13.sp, color: const Color(0xFF10B981)),
                            //     SizedBox(width: 5.w),
                            //     Text(
                            //       "256-bit SSL Encrypted • 100% Secure",
                            //       style: GoogleFonts.montserrat(
                            //         fontSize: 10.5.sp,
                            //         fontWeight: FontWeight.w500,
                            //         color: const Color(0xFF64748B),
                            //       ),
                            //     ),
                            //   ],
                            // ),
                            // SizedBox(height: 40.h),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
