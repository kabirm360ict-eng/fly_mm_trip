import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../../../../core/utilities/wavy_header_clipper.dart';
import '../../../../pages.dart';
import '../../domain/entities/forgot_password_request_entities.dart';
import '../../domain/entities/match_otp_request_entities.dart';
import '../../domain/entities/verify_otp_request_entities.dart';
import '../bloc/auth_bloc.dart';

enum OtpType { registration, forgotPassword }

class VerifyOtpArgs {
  final String email;
  final OtpType otpType;
  final PayloadEntities? payload;

  VerifyOtpArgs({required this.email, required this.otpType, this.payload});
}

class VerifyOtpScreen extends StatefulWidget {
  final VerifyOtpArgs args;

  const VerifyOtpScreen({super.key, required this.args});

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  static const int _countdownSeconds = 180;

  final TextEditingController _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final ValueNotifier<int> _remainingTime = ValueNotifier<int>(_countdownSeconds);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _remainingTime.value = _countdownSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTime.value > 0) {
        _remainingTime.value--;
      } else {
        timer.cancel();
      }
    });
  }

  void _handleResend() {
    if (widget.args.otpType == OtpType.forgotPassword) {
      context.read<AuthBloc>().add(
        AuthForgotPasswordEvent(
          forgotPasswordRequestEntities: ForgotPasswordRequestEntities(type: 'reset_user', email: widget.args.email),
        ),
      );
    } else {
      final payload = widget.args.payload;
      context.read<AuthBloc>().add(
        AuthSignUpEvent(
          body: {
            if (payload?.firstName != null) 'first_name': payload!.firstName,
            if (payload?.lastName != null) 'last_name': payload!.lastName,
            if (payload?.phoneNumber != null) 'phone_number': payload!.phoneNumber,
            'email': widget.args.email,
            if (payload?.gender != null) 'gender': payload!.gender,
            if (payload?.password != null) 'password': payload!.password,
            if (payload?.username != null) 'username': payload!.username,
          },
        ),
      );
    }
    _startTimer();
  }

  void _onVerifySubmitted() {
    if (_formKey.currentState!.validate()) {
      if (widget.args.otpType == OtpType.registration) {
        context.read<AuthBloc>().add(
          AuthVerifyOtpEvent(
            verifyOtpRequestEntities: VerifyOtpRequestEntities(
              email: widget.args.email,
              otp: _otpController.text,
              payload: widget.args.payload,
            ),
          ),
        );
      } else {
        context.read<AuthBloc>().add(
          AuthMatchOtpEvent(
            matchOtpRequestEntities: MatchOtpRequestEntities(
              type: 'reset_user',
              email: widget.args.email,
              otp: _otpController.text,
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _remainingTime.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 48.w,
      height: 54.h,
      textStyle: GoogleFonts.montserrat(fontSize: 22.sp, color: const Color(0xFF0F172A), fontWeight: FontWeight.w700),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
        borderRadius: BorderRadius.circular(14.r),
        color: const Color(0xFFF8FAFC),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: AppColors.seed, width: 1.8),
      borderRadius: BorderRadius.circular(14.r),
      color: Colors.white,
      boxShadow: [
        BoxShadow(
          color: AppColors.seed.withValues(alpha: 0.15),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration?.copyWith(
        color: Colors.white,
        border: Border.all(color: AppColors.seed.withValues(alpha: 0.5), width: 1.2),
      ),
    );

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthVerifyOtpSuccessState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      'OTP Verified Successfully!',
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
          Navigator.pushReplacementNamed(context, AppRoutes.signIn);
        } else if (state is AuthVerifyOtpFailureState) {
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
        } else if (state is AuthMatchOtpSuccessState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      state.matchOtpResponseEntities.message ?? 'OTP Matched Successfully!',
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
          Navigator.pushReplacementNamed(
            context,
            AppRoutes.changePassword,
            arguments: ChangePasswordArgs(email: widget.args.email, token: state.matchOtpResponseEntities.token ?? ''),
          );
        } else if (state is AuthMatchOtpFailureState) {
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
        } else if (state is AuthForgotPasswordSuccessState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.forgotPasswordResponseEntities.message ?? 'OTP resent successfully!',
                style: GoogleFonts.montserrat(color: Colors.white),
              ),
              backgroundColor: const Color(0xFF10B981),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
          );
        } else if (state is AuthForgotPasswordFailureState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message, style: GoogleFonts.montserrat(color: Colors.white)),
              backgroundColor: AppColors.seed,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
          );
        } else if (state is AuthSignUpSuccessState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.signUpResponseEntities.message?.toString() ?? 'OTP resent successfully!',
                style: GoogleFonts.montserrat(color: Colors.white),
              ),
              backgroundColor: const Color(0xFF10B981),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
          );
        } else if (state is AuthSignUpFailureState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message, style: GoogleFonts.montserrat(color: Colors.white)),
              backgroundColor: AppColors.seed,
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

                    // Content
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 255.h),

                            // Title
                            Text(
                              "Verify OTP",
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
                            SizedBox(height: 12.h),

                            // Subtitle description
                            RichText(
                              text: TextSpan(
                                text: "Enter the 6-digit verification code sent to\n",
                                style: GoogleFonts.montserrat(fontSize: 12.5.sp, color: const Color(0xFF64748B), height: 1.4),
                                children: [
                                  TextSpan(
                                    text: widget.args.email,
                                    style: GoogleFonts.montserrat(fontSize: 13.5.sp, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A)),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 30.h),

                            // OTP Pinput
                            Center(
                              child: Pinput(
                                length: 6,
                                controller: _otpController,
                                defaultPinTheme: defaultPinTheme,
                                focusedPinTheme: focusedPinTheme,
                                submittedPinTheme: submittedPinTheme,
                                validator: (s) {
                                  return s?.length == 6 ? null : 'Please enter 6 digit code';
                                },
                                pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
                                showCursor: true,
                              ),
                            ),
                            SizedBox(height: 32.h),

                            // Verify Button
                            BlocBuilder<AuthBloc, AuthState>(
                              builder: (context, state) {
                                final isLoading = state is AuthVerifyOtpLoadingState || state is AuthMatchOtpLoadingState;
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
                                    boxShadow: [
                                      BoxShadow(color: AppColors.seed.withValues(alpha: 0.32), blurRadius: 14, offset: const Offset(0, 5)),
                                    ],
                                  ),
                                  child: ElevatedButton(
                                    onPressed: isLoading ? null : _onVerifySubmitted,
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
                                                "Verifying Code...",
                                                style: GoogleFonts.montserrat(
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          )
                                        : Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                "Verify Code",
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
                            SizedBox(height: 24.h),

                            // Timer and Resend Badge
                            _buildTimerAndResendSection(),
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

  Widget _buildTimerAndResendSection() {
    return ValueListenableBuilder<int>(
      valueListenable: _remainingTime,
      builder: (context, remainingTime, _) {
        final minutes = (remainingTime ~/ 60).toString().padLeft(2, '0');
        final seconds = (remainingTime % 60).toString().padLeft(2, '0');
        final isExpired = remainingTime == 0;

        return Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: animation, child: child),
              );
            },
            child: isExpired
                ? GestureDetector(
                    key: const ValueKey('resend_active'),
                    onTap: _handleResend,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                      decoration: BoxDecoration(
                        color: AppColors.seedLight,
                        borderRadius: BorderRadius.circular(30.r),
                        border: Border.all(color: AppColors.seed.withValues(alpha: 0.3), width: 1.2),
                        boxShadow: [BoxShadow(color: AppColors.seed.withValues(alpha: 0.12), blurRadius: 10, offset: const Offset(0, 4))],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.replay_rounded, color: AppColors.seed, size: 18.sp),
                          SizedBox(width: 8.w),
                          RichText(
                            text: TextSpan(
                              text: "Didn't receive code? ",
                              style: GoogleFonts.montserrat(fontSize: 13.sp, color: const Color(0xFF64748B), fontWeight: FontWeight.w500),
                              children: [
                                TextSpan(
                                  text: "Resend",
                                  style: GoogleFonts.montserrat(fontSize: 13.sp, color: AppColors.seed, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : Container(
                    key: const ValueKey('timer_counting'),
                    padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30.r),
                      border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2))],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.timer_outlined, color: AppColors.seed, size: 18.sp),
                        SizedBox(width: 8.w),
                        Text(
                          "Resend code in ",
                          style: GoogleFonts.montserrat(fontSize: 12.5.sp, color: const Color(0xFF475569), fontWeight: FontWeight.w500),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                          decoration: BoxDecoration(color: AppColors.seedLight, borderRadius: BorderRadius.circular(8.r)),
                          child: Text(
                            "$minutes:$seconds",
                            style: GoogleFonts.montserrat(fontSize: 12.5.sp, color: AppColors.seed, fontWeight: FontWeight.bold, letterSpacing: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }
}
