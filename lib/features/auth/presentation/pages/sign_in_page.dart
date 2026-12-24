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
import '../../domain/entities/sign_in_request_entities.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_header.dart';
import '../widgets/form_validator.dart';

class SignInPageArgs {
  final String? targetRoute;
  final dynamic targetArguments;

  SignInPageArgs({this.targetRoute, this.targetArguments});
}

class SignInPage extends StatefulWidget {
  final SignInPageArgs? args;
  const SignInPage({super.key, this.args});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final ValueNotifier<bool> _rememberMeNotifier = ValueNotifier<bool>(false);
  final TurnstileController _turnstileController = TurnstileController();
  final ValueNotifier<String?> _captchaTokenNotifier = ValueNotifier<String?>(null);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _rememberMeNotifier.dispose();
    _captchaTokenNotifier.dispose();
    _turnstileController.dispose();
    super.dispose();
  }

  void _onSignInSubmitted() {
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
      AuthSignInEvent(
        signInRequestEntities: SignInRequestEntities(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          captchaToken: captchaToken,
        ),
      ),
    );
  }

  void _showStatusSnackBar({
    required String message,
    required Color backgroundColor,
    required IconData icon,
    Duration duration = const Duration(milliseconds: 1800),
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
          duration: duration,
        ),
      );
  }

  void _openForgotPasswordPage() {
    FocusScope.of(context).unfocus();
    HapticFeedback.selectionClick();
    final email = _emailController.text.trim();
    Navigator.pushNamed(
      context,
      AppRoutes.forgotPassword,
      arguments: email.isNotEmpty ? email : null,
    );
  }

  void _goToSignUp() {
    HapticFeedback.selectionClick();
    Navigator.pushReplacementNamed(context, AppRoutes.signUp);
  }

  @override
  Widget build(BuildContext context) {
    const double headerHeight = 250;
    const double sheetOverlap = 28;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthSignInSuccessState) {
            final userName = state.signInResponseEntities.data?.firstName ?? '';
            _showStatusSnackBar(
              message: 'Welcome ${userName.isNotEmpty ? userName : 'back'}!',
              backgroundColor: AppColors.success,
              icon: Icons.check_circle_rounded,
              duration: const Duration(milliseconds: 1400),
            );
            if (widget.args?.targetRoute != null) {
              Navigator.pushReplacementNamed(
                context,
                widget.args!.targetRoute!,
                arguments: widget.args!.targetArguments,
              );
            } else {
              Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false);
            }
          } else if (state is AuthSignInFailureState) {
            // Turnstile tokens are single-use; refresh on failure.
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
                    // 1. Rich Atmospheric Navy Hero Banner (no wavy curve)
                    // White rounded cap at the bottom eliminates any translation gap
                    Stack(
                      children: [
                        const AuthHeader(
                          title: 'Welcome Back',
                          subtitle: 'Fill out the information below to access your travel account.',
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

                    // 2. Seamless White Sheet Body
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        color: AppColors.surface,
                        child: SafeArea(
                          top: false,
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(22.w, 0, 22.w, 20.h),
                              child: AutofillGroup(
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      // Segmented Pill Switch (Log In | Sign up)
                                      _buildAuthModeToggle(),
                                      SizedBox(height: 24.h),

                                      // Email Field
                                      AppTextFormField(
                                        label: 'Email',
                                        controller: _emailController,
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        validator: FormValidators.validateEmail,
                                        placeholder: 'Enter your email',
                                        keyboardType: TextInputType.emailAddress,
                                        prefixIcon: Icon(
                                          Icons.email_outlined,
                                          size: 19.sp,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      SizedBox(height: 16.h),

                                      // Password Field
                                      AppTextFormField(
                                        label: 'Password',
                                        controller: _passwordController,
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        validator: FormValidators.validatePassword,
                                        placeholder: 'Enter your password',
                                        isPassword: true,
                                        prefixIcon: Icon(
                                          Icons.lock_outline_rounded,
                                          size: 19.sp,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      SizedBox(height: 14.h),

                                      // Remember Me & Forgot Password
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          ValueListenableBuilder<bool>(
                                            valueListenable: _rememberMeNotifier,
                                            builder: (context, rememberMe, _) {
                                              return GestureDetector(
                                                onTap: () => _rememberMeNotifier.value = !rememberMe,
                                                behavior: HitTestBehavior.opaque,
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    AnimatedContainer(
                                                      duration: const Duration(milliseconds: 180),
                                                      width: 18.w,
                                                      height: 18.w,
                                                      decoration: BoxDecoration(
                                                        color: rememberMe ? AppColors.seed : AppColors.surface,
                                                        borderRadius: BorderRadius.circular(5.r),
                                                        border: Border.all(
                                                          color: rememberMe ? AppColors.seed : AppColors.border,
                                                          width: 1.5,
                                                        ),
                                                      ),
                                                      child: rememberMe
                                                          ? Icon(Icons.check_rounded, color: AppColors.surface, size: 13.sp)
                                                          : null,
                                                    ),
                                                    SizedBox(width: 8.w),
                                                    Text(
                                                      'Remember me',
                                                      style: GoogleFonts.montserrat(
                                                        fontSize: 12.sp,
                                                        fontWeight: FontWeight.w500,
                                                        color: AppColors.textSecondary,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                          ),
                                          TextButton(
                                            onPressed: _openForgotPasswordPage,
                                            style: TextButton.styleFrom(
                                              padding: EdgeInsets.zero,
                                              minimumSize: Size.zero,
                                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                            ),
                                            child: Text(
                                              'Forgot Password?',
                                              style: GoogleFonts.montserrat(
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.seed,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 18.h),

                                      // Cloudflare Turnstile Security Verification
                                      AppTurnstileWidget(
                                        controller: _turnstileController,
                                        onTokenReceived: (token) => _captchaTokenNotifier.value = token,
                                        onTokenExpired: () => _captchaTokenNotifier.value = null,
                                      ),
                                      SizedBox(height: 22.h),

                                      // Primary Pill CTA Button
                                      BlocBuilder<AuthBloc, AuthState>(
                                        builder: (context, state) {
                                          final isLoading = state is AuthSignInLoadingState;
                                          return ValueListenableBuilder<String?>(
                                            valueListenable: _captchaTokenNotifier,
                                            builder: (context, captchaToken, _) {
                                              final isReady = captchaToken != null && captchaToken.isNotEmpty;
                                              return SizedBox(
                                                width: double.infinity,
                                                height: 50.h,
                                                child: ElevatedButton(
                                                  onPressed: (isLoading || !isReady) ? null : _onSignInSubmitted,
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
                                                              'Signing in...',
                                                              style: GoogleFonts.montserrat(
                                                                fontSize: 14.sp,
                                                                fontWeight: FontWeight.w600,
                                                                color: AppColors.surface,
                                                              ),
                                                            ),
                                                          ],
                                                        )
                                                      : Text(
                                                          'Log In',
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

                                      // Bottom Sign Up Prompt
                                      Center(
                                        child: GestureDetector(
                                          onTap: _goToSignUp,
                                          behavior: HitTestBehavior.opaque,
                                          child: Padding(
                                            padding: EdgeInsets.symmetric(vertical: 6.h),
                                            child: RichText(
                                              text: TextSpan(
                                                text: "Don't have an account? ",
                                                style: GoogleFonts.montserrat(
                                                  fontSize: 12.5.sp,
                                                  color: AppColors.textSecondary,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                children: [
                                                  TextSpan(
                                                    text: 'Create an account',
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

  Widget _buildAuthModeToggle() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(28.r),
        border: Border.all(color: AppColors.borderLight, width: 1.0),
      ),
      child: Row(
        children: [
          // Active: Log In
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 11.h),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24.r),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.textPrimary.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                'Log In',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.seed,
                ),
              ),
            ),
          ),
          // Inactive: Sign up
          Expanded(
            child: GestureDetector(
              onTap: _goToSignUp,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 11.h),
                child: Text(
                  'Sign up',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
