import 'package:cloudflare_turnstile/cloudflare_turnstile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/widgets/app_text_form_field.dart';
import '../../../../core/widgets/app_turnstile_widget.dart';
import '../../domain/entities/change_password_request_entities.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_header.dart';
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
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TurnstileController _turnstileController = TurnstileController();
  final ValueNotifier<String?> _captchaTokenNotifier = ValueNotifier<String?>(null);

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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

  void _onChangePasswordSubmitted() {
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
      AuthChangePasswordEvent(
        changePasswordRequestEntities: ChangePasswordRequestEntities(
          email: widget.args.email,
          token: widget.args.token,
          password: _passwordController.text,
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
          if (state is AuthChangePasswordSuccessState) {
            _showStatusSnackBar(
              message: state.changePasswordResponseEntities.message ?? 'Password updated successfully!',
              backgroundColor: AppColors.success,
              icon: Icons.check_circle_rounded,
            );
            Navigator.popUntil(context, (route) => route.isFirst);
          } else if (state is AuthChangePasswordFailureState) {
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
                    Stack(
                      children: [
                        const AuthHeader(
                          title: 'New Password',
                          subtitle: 'Create a strong password to keep your account secure.',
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
                            padding: EdgeInsets.fromLTRB(22.w, 6.h, 22.w, 24.h),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  AppTextFormField(
                                    label: 'New Password',
                                    controller: _passwordController,
                                    autovalidateMode: AutovalidateMode.onUserInteraction,
                                    validator: FormValidators.validatePassword,
                                    placeholder: 'Enter new password',
                                    isPassword: true,
                                    prefixIcon: Icon(
                                      Icons.lock_outline_rounded,
                                      size: 19.sp,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  SizedBox(height: 16.h),
                                  AppTextFormField(
                                    label: 'Confirm New Password',
                                    controller: _confirmPasswordController,
                                    autovalidateMode: AutovalidateMode.onUserInteraction,
                                    validator: (val) => FormValidators.validateConfirmPassword(val, _passwordController.text),
                                    placeholder: 'Re-enter new password',
                                    isPassword: true,
                                    prefixIcon: Icon(
                                      Icons.lock_outline_rounded,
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
                                  SizedBox(height: 26.h),

                                  BlocBuilder<AuthBloc, AuthState>(
                                    builder: (context, state) {
                                      final isLoading = state is AuthChangePasswordLoadingState;
                                      return ValueListenableBuilder<String?>(
                                        valueListenable: _captchaTokenNotifier,
                                        builder: (context, captchaToken, _) {
                                          final isReady = captchaToken != null && captchaToken.isNotEmpty;
                                          return SizedBox(
                                            width: double.infinity,
                                            height: 50.h,
                                            child: ElevatedButton(
                                              onPressed: (isLoading || !isReady) ? null : _onChangePasswordSubmitted,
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
                                                          'Updating...',
                                                          style: GoogleFonts.montserrat(
                                                            fontSize: 14.sp,
                                                            fontWeight: FontWeight.w600,
                                                            color: AppColors.surface,
                                                          ),
                                                        ),
                                                      ],
                                                    )
                                                  : Text(
                                                      'Update Password',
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
