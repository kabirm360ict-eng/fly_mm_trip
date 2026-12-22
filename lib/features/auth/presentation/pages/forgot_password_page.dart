import 'package:cloudflare_turnstile/cloudflare_turnstile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/widgets/app_text_form_field.dart';
import '../../../../core/widgets/app_turnstile_widget.dart';
import '../../domain/entities/forgot_password_request_entities.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_header.dart';
import '../widgets/form_validator.dart';
import 'verify_otp_screen.dart';

class ForgotPasswordPage extends StatefulWidget {
  final String? initialEmail;
  const ForgotPasswordPage({super.key, this.initialEmail});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  final TurnstileController _turnstileController = TurnstileController();
  final ValueNotifier<String?> _captchaTokenNotifier = ValueNotifier<String?>(null);

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail ?? '');
  }

  @override
  void dispose() {
    _emailController.dispose();
    _captchaTokenNotifier.dispose();
    _turnstileController.dispose();
    super.dispose();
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

  void _onSendOtp() {
    FocusScope.of(context).unfocus();
    final captchaToken = _captchaTokenNotifier.value;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (captchaToken == null || captchaToken.isEmpty) {
      _showStatusSnackBar(
        message: 'Please complete the security verification first.',
        backgroundColor: AppColors.seed,
        icon: Icons.verified_user_outlined,
      );
      return;
    }
    HapticFeedback.lightImpact();
    context.read<AuthBloc>().add(
      AuthForgotPasswordEvent(
        forgotPasswordRequestEntities: ForgotPasswordRequestEntities(
          type: 'reset_user',
          email: _emailController.text.trim(),
          captchaToken: captchaToken,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const double headerHeight = 240;
    const double sheetOverlap = 28;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthForgotPasswordSuccessState) {
            _showStatusSnackBar(
              message: state.forgotPasswordResponseEntities.message ?? 'OTP sent to your email!',
              backgroundColor: AppColors.success,
              icon: Icons.check_circle_rounded,
            );
            Navigator.pushReplacementNamed(
              context,
              AppRoutes.verifyOtp,
              arguments: VerifyOtpArgs(
                email: _emailController.text.trim(),
                otpType: OtpType.forgotPassword,
              ),
            );
          } else if (state is AuthForgotPasswordFailureState) {
            _captchaTokenNotifier.value = null;
            _turnstileController.refreshToken();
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
                        const AuthHeader(
                          title: 'Forgot Password',
                          subtitle: 'Enter your registered email to receive a 6-digit verification code.',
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
                            padding: EdgeInsets.fromLTRB(22.w, 8.h, 22.w, 24.h),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  AppTextFormField(
                                    label: 'Email',
                                    controller: _emailController,
                                    autovalidateMode: AutovalidateMode.onUserInteraction,
                                    validator: FormValidators.validateEmail,
                                    placeholder: 'Enter your registered email',
                                    keyboardType: TextInputType.emailAddress,
                                    prefixIcon: Icon(
                                      Icons.email_outlined,
                                      size: 19.sp,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  SizedBox(height: 18.h),

                                  // Cloudflare Turnstile Security Verification
                                  AppTurnstileWidget(
                                    controller: _turnstileController,
                                    onTokenReceived: (token) => _captchaTokenNotifier.value = token,
                                    onTokenExpired: () => _captchaTokenNotifier.value = null,
                                  ),
                                  SizedBox(height: 24.h),

                                  // Send OTP Pill CTA Button
                                  BlocBuilder<AuthBloc, AuthState>(
                                    builder: (context, state) {
                                      final isLoading = state is AuthForgotPasswordLoadingState;
                                      return ValueListenableBuilder<String?>(
                                        valueListenable: _captchaTokenNotifier,
                                        builder: (context, captchaToken, _) {
                                          final isReady = captchaToken != null && captchaToken.isNotEmpty;
                                          return SizedBox(
                                            width: double.infinity,
                                            height: 50.h,
                                            child: ElevatedButton(
                                              onPressed: (isLoading || !isReady) ? null : _onSendOtp,
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: AppColors.seed,
                                                disabledBackgroundColor: isLoading
                                                    ? AppColors.seed.withValues(alpha: 0.65)
                                                    : AppColors.border,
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
                                                          'Sending OTP...',
                                                          style: GoogleFonts.montserrat(
                                                            fontSize: 14.sp,
                                                            fontWeight: FontWeight.w600,
                                                            color: AppColors.surface,
                                                          ),
                                                        ),
                                                      ],
                                                    )
                                                  : Text(
                                                      'Send OTP',
                                                      style: GoogleFonts.montserrat(
                                                        fontSize: 15.sp,
                                                        fontWeight: FontWeight.w700,
                                                        color: isReady ? AppColors.surface : AppColors.textSecondary,
                                                        letterSpacing: 0.2,
                                                      ),
                                                    ),
                                            ),
                                          );
                                        },
                                      );
                                    },
                                  ),

                                  const Spacer(),
                                  SizedBox(height: 24.h),

                                  // Back to Sign In link
                                  Center(
                                    child: GestureDetector(
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        if (Navigator.canPop(context)) {
                                          Navigator.pop(context);
                                        } else {
                                          Navigator.pushReplacementNamed(context, AppRoutes.signIn);
                                        }
                                      },
                                      behavior: HitTestBehavior.opaque,
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(vertical: 6.h),
                                        child: RichText(
                                          text: TextSpan(
                                            text: 'Remembered your password? ',
                                            style: GoogleFonts.montserrat(
                                              fontSize: 12.5.sp,
                                              color: AppColors.textSecondary,
                                              fontWeight: FontWeight.w400,
                                            ),
                                            children: [
                                              TextSpan(
                                                text: 'Log in',
                                                style: GoogleFonts.montserrat(
                                                  fontSize: 12.5.sp,
                                                  color: AppColors.seed,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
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
}
