import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../domain/entities/verify_otp_request_entities.dart';
import '../../domain/entities/match_otp_request_entities.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_header.dart';
import 'new_password_page.dart';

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

  @override
  void dispose() {
    _timer?.cancel();
    _remainingTime.dispose();
    _otpController.dispose();
    super.dispose();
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

  void _showStatusSnackBar({
    required String message,
    required Color backgroundColor,
    required IconData icon,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icon, color: AppColors.surface, size: 18.sp),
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
          backgroundColor: backgroundColor,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        ),
      );
  }

  void _handleResend() {
    HapticFeedback.selectionClick();
    if (widget.args.otpType == OtpType.forgotPassword) {
      // Sending a password-reset OTP requires a fresh Turnstile verification token.
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.forgotPassword,
        arguments: widget.args.email,
      );
      return;
    }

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
    _startTimer();
  }

  void _onVerifySubmitted() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    HapticFeedback.lightImpact();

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

  @override
  Widget build(BuildContext context) {
    const double headerHeight = 240;
    const double sheetOverlap = 28;

    final defaultPinTheme = PinTheme(
      width: 48.w,
      height: 54.h,
      textStyle: GoogleFonts.montserrat(
        fontSize: 21.sp,
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w700,
      ),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        border: Border.all(color: AppColors.border, width: 1.2),
        borderRadius: BorderRadius.circular(14.r),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      color: AppColors.surface,
      border: Border.all(color: AppColors.seed, width: 1.8),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration?.copyWith(
        color: AppColors.surface,
        border: Border.all(color: AppColors.seed.withValues(alpha: 0.45), width: 1.2),
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthVerifyOtpSuccessState) {
            _showStatusSnackBar(
              message: 'OTP verified successfully!',
              backgroundColor: AppColors.success,
              icon: Icons.check_circle_rounded,
            );
            Navigator.pushReplacementNamed(context, AppRoutes.signIn);
          } else if (state is AuthVerifyOtpFailureState) {
            _showStatusSnackBar(
              message: state.message,
              backgroundColor: AppColors.seed,
              icon: Icons.error_outline_rounded,
            );
          } else if (state is AuthMatchOtpSuccessState) {
            _showStatusSnackBar(
              message: state.matchOtpResponseEntities.message ?? 'OTP matched successfully!',
              backgroundColor: AppColors.success,
              icon: Icons.check_circle_rounded,
            );
            Navigator.pushReplacementNamed(
              context,
              AppRoutes.changePassword,
              arguments: ChangePasswordArgs(
                email: widget.args.email,
                token: state.matchOtpResponseEntities.token ?? '',
              ),
            );
          } else if (state is AuthMatchOtpFailureState) {
            _showStatusSnackBar(
              message: state.message,
              backgroundColor: AppColors.seed,
              icon: Icons.error_outline_rounded,
            );
          } else if (state is AuthSignUpSuccessState) {
            _showStatusSnackBar(
              message: 'Verification code resent successfully!',
              backgroundColor: AppColors.success,
              icon: Icons.check_circle_rounded,
            );
          } else if (state is AuthSignUpFailureState) {
            _showStatusSnackBar(
              message: state.message,
              backgroundColor: AppColors.seed,
              icon: Icons.error_outline_rounded,
            );
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.surface,
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Column(
                  children: [
                    // 1. Rich Atmospheric Navy Hero Banner
                    Stack(
                      children: [
                        AuthHeader(
                          title: 'Verify Code',
                          subtitle: 'We sent a 6-digit code to ${widget.args.email}',
                          height: headerHeight,
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(
                            height: sheetOverlap.h,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
                            ),
                          ),
                        ),
                      ],
                    ),

                    // 2. Seamless Rounded-Top White Sheet Body
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        color: AppColors.surface,
                        child: SafeArea(
                          top: false,
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(22.w, 10.h, 22.w, 24.h),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Enter verification code',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.montserrat(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 20.h),

                                  // 6-digit OTP input
                                  Center(
                                    child: Pinput(
                                      length: 6,
                                      controller: _otpController,
                                      defaultPinTheme: defaultPinTheme,
                                      focusedPinTheme: focusedPinTheme,
                                      submittedPinTheme: submittedPinTheme,
                                      validator: (s) => (s?.length == 6) ? null : 'Please enter 6-digit code',
                                      pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
                                      showCursor: true,
                                    ),
                                  ),
                                  SizedBox(height: 28.h),

                                  // Verify Pill CTA Button
                                  BlocBuilder<AuthBloc, AuthState>(
                                    builder: (context, state) {
                                      final isLoading =
                                          state is AuthVerifyOtpLoadingState || state is AuthMatchOtpLoadingState;
                                      return SizedBox(
                                        width: double.infinity,
                                        height: 50.h,
                                        child: ElevatedButton(
                                          onPressed: isLoading ? null : _onVerifySubmitted,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.seed,
                                            disabledBackgroundColor: AppColors.seed.withValues(alpha: 0.65),
                                            foregroundColor: AppColors.surface,
                                            elevation: 0,
                                            shadowColor: Colors.transparent,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(28.r),
                                            ),
                                          ),
                                          child: isLoading
                                              ? Row(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    SizedBox(
                                                      height: 18.w,
                                                      width: 18.w,
                                                      child: const CircularProgressIndicator(
                                                        color: AppColors.surface,
                                                        strokeWidth: 2,
                                                      ),
                                                    ),
                                                    SizedBox(width: 10.w),
                                                    Text(
                                                      'Verifying...',
                                                      style: GoogleFonts.montserrat(
                                                        fontSize: 14.sp,
                                                        fontWeight: FontWeight.w600,
                                                        color: AppColors.surface,
                                                      ),
                                                    ),
                                                  ],
                                                )
                                              : Text(
                                                  'Verify Code',
                                                  style: GoogleFonts.montserrat(
                                                    fontSize: 15.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.surface,
                                                    letterSpacing: 0.2,
                                                  ),
                                                ),
                                        ),
                                      );
                                    },
                                  ),
                                  SizedBox(height: 24.h),

                                  // Countdown / Resend pill
                                  _buildTimerAndResendSection(),
                                ],
                              ),
                            ),
                          ),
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
            duration: const Duration(milliseconds: 250),
            child: isExpired
                ? GestureDetector(
                    key: const ValueKey('resend_active'),
                    onTap: _handleResend,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                      decoration: BoxDecoration(
                        color: AppColors.seedLight,
                        borderRadius: BorderRadius.circular(28.r),
                        border: Border.all(color: AppColors.seed.withValues(alpha: 0.28), width: 1.0),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.replay_rounded, color: AppColors.seed, size: 17.sp),
                          SizedBox(width: 7.w),
                          Text(
                            widget.args.otpType == OtpType.forgotPassword
                                ? 'Verify & resend code'
                                : 'Resend code',
                            style: GoogleFonts.montserrat(
                              fontSize: 12.5.sp,
                              color: AppColors.seed,
                              fontWeight: FontWeight.w700,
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
                      color: AppColors.scaffoldBg,
                      borderRadius: BorderRadius.circular(28.r),
                      border: Border.all(color: AppColors.border, width: 1.0),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.timer_outlined, color: AppColors.seed, size: 17.sp),
                        SizedBox(width: 7.w),
                        Text(
                          'Resend code in ',
                          style: GoogleFonts.montserrat(
                            fontSize: 12.sp,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: AppColors.seedLight,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Text(
                            '$minutes:$seconds',
                            style: GoogleFonts.montserrat(
                              fontSize: 12.sp,
                              color: AppColors.seed,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                            ),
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
