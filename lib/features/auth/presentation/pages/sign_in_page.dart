import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../../../../core/utilities/wavy_header_clipper.dart';
import '../../../../core/widgets/app_text_form_field.dart';
import '../../domain/entities/sign_in_request_entities.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/forgot_password_sheet.dart';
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

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _rememberMeNotifier.dispose();
    super.dispose();
  }

  void _onSignInSubmitted() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
        AuthSignInEvent(
          signInRequestEntities: SignInRequestEntities(email: _emailController.text.trim(), password: _passwordController.text),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSignInSuccessState) {
          final userName = state.signInResponseEntities.data?.firstName ?? '';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      'Login successful! Welcome ${userName.isNotEmpty ? userName : 'back'}',
                      style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              backgroundColor: const Color(0xFF10B981),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              duration: const Duration(milliseconds: 1500),
            ),
          );
          if (widget.args?.targetRoute != null) {
            Navigator.pushReplacementNamed(context, widget.args!.targetRoute!, arguments: widget.args!.targetArguments);
          } else {
            Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false);
          }
        } else if (state is AuthSignInFailureState) {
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
              duration: const Duration(milliseconds: 2000),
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
                              "Sign in",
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
                              "Welcome back! Sign in to continue your journey.",
                              style: GoogleFonts.montserrat(fontSize: 12.5.sp, color: const Color(0xFF64748B), height: 1.4),
                            ),
                            SizedBox(height: 28.h),

                            // Email Field
                            AppTextFormField(
                              label: "Email",
                              controller: _emailController,
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              validator: FormValidators.validateEmail,
                              placeholder: "Enter your email",
                              keyboardType: TextInputType.emailAddress,
                              prefixIcon: Icon(Icons.email_outlined, size: 20.sp, color: Colors.black45),
                            ),
                            SizedBox(height: 18.h),

                            // Password Field
                            AppTextFormField(
                              label: "Password",
                              controller: _passwordController,
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              validator: FormValidators.validatePassword,
                              placeholder: "Enter your password",
                              isPassword: true,
                              prefixIcon: Icon(Icons.lock_outline_rounded, size: 20.sp, color: Colors.black45),
                            ),
                            SizedBox(height: 16.h),

                            // Remember Me & Forgot Password Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Remember Me Checkbox
                                ValueListenableBuilder<bool>(
                                  valueListenable: _rememberMeNotifier,
                                  builder: (context, rememberMe, _) {
                                    return GestureDetector(
                                      onTap: () {
                                        _rememberMeNotifier.value = !rememberMe;
                                      },
                                      behavior: HitTestBehavior.opaque,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          AnimatedContainer(
                                            duration: const Duration(milliseconds: 180),
                                            width: 18.w,
                                            height: 18.w,
                                            decoration: BoxDecoration(
                                              color: rememberMe ? AppColors.seed : Colors.white,
                                              borderRadius: BorderRadius.circular(5.r),
                                              border: Border.all(color: rememberMe ? AppColors.seed : const Color(0xFFCBD5E1), width: 1.5),
                                            ),
                                            child: rememberMe ? Icon(Icons.check_rounded, color: Colors.white, size: 13.sp) : null,
                                          ),
                                          SizedBox(width: 8.w),
                                          Text(
                                            "Remember me",
                                            style: GoogleFonts.montserrat(
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w500,
                                              color: const Color(0xFF475569),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),

                                // Forgot Password Button
                                TextButton(
                                  onPressed: () {
                                    final authBloc = context.read<AuthBloc>();
                                    showModalBottomSheet(
                                      context: context,
                                      isScrollControlled: true,
                                      backgroundColor: Colors.transparent,
                                      builder: (context) => BlocProvider.value(value: authBloc, child: const ForgotPasswordSheet()),
                                    );
                                  },
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    "Forgot Password?",
                                    style: GoogleFonts.montserrat(fontSize: 12.sp, fontWeight: FontWeight.w600, color: AppColors.seed),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 32.h),

                            // Login Button
                            BlocBuilder<AuthBloc, AuthState>(
                              builder: (context, state) {
                                final isLoading = state is AuthSignInLoadingState;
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
                                    onPressed: isLoading ? null : _onSignInSubmitted,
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
                                                "Signing In...",
                                                style: GoogleFonts.montserrat(fontSize: 14.sp, fontWeight: FontWeight.w600, color: Colors.white),
                                              ),
                                            ],
                                          )
                                        : Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                "Sign In",
                                                style: GoogleFonts.montserrat(
                                                  fontSize: 15.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.white,
                                                  letterSpacing: 0.3,
                                                ),
                                              ),
                                              SizedBox(width: 8.w),
                                              Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18.sp),
                                            ],
                                          ),
                                  ),
                                );
                              },
                            ),

                            SizedBox(height: 18.h),

                            // // Security Assurance Tag
                            // Row(
                            //   mainAxisAlignment: MainAxisAlignment.center,
                            //   children: [
                            //     Icon(Icons.verified_user_outlined, size: 13.sp, color: const Color(0xFF10B981)),
                            //     SizedBox(width: 5.w),
                            //     Text(
                            //       "256-bit SSL Encrypted • 100% Secure",
                            //       style: GoogleFonts.montserrat(fontSize: 10.5.sp, fontWeight: FontWeight.w500, color: const Color(0xFF64748B)),
                            //     ),
                            //   ],
                            // ),

                            // SizedBox(height: 24.h),

                            // Sign up text
                            Center(
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.pushNamed(context, AppRoutes.signUp);
                                },
                                child: RichText(
                                  text: TextSpan(
                                    text: "Don't have an Account ? ",
                                    style: GoogleFonts.montserrat(fontSize: 13.sp, color: const Color(0xFF64748B), fontWeight: FontWeight.w400),
                                    children: [
                                      TextSpan(
                                        text: "Sign up",
                                        style: GoogleFonts.montserrat(fontSize: 13.sp, color: AppColors.seed, fontWeight: FontWeight.w700),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 36.h),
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
