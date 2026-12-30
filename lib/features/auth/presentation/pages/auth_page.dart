import 'package:cloudflare_turnstile/cloudflare_turnstile.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/widgets/app_dropdown_field.dart';
import '../../../../core/widgets/app_text_form_field.dart';
import '../../../../core/widgets/app_turnstile_widget.dart';
import '../../domain/entities/sign_in_request_entities.dart';
import '../../domain/entities/verify_otp_request_entities.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_header.dart';
import '../widgets/form_validator.dart';
import '../widgets/terms_and_conditions_sheet.dart';
import 'sign_in_page.dart';
import 'verify_otp_screen.dart';

/// Unified authentication page containing both Log In and Sign up forms
/// inside a single fixed header + rounded-top white sheet so switching tabs
/// is completely smooth with no route reload, header jump, or Turnstile reset.
class AuthPage extends StatefulWidget {
  final int initialTab;
  final SignInPageArgs? args;

  const AuthPage({
    super.key,
    this.initialTab = 0,
    this.args,
  });

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  static const double _headerHeight = 238;
  static const double _sheetOverlap = 28;

  late final ValueNotifier<int> _currentTabNotifier;
  final ScrollController _scrollController = ScrollController();

  // Sign In controllers & state
  final _signInFormKey = GlobalKey<FormState>();
  final TextEditingController _signInEmailController = TextEditingController();
  final TextEditingController _signInPasswordController = TextEditingController();
  final ValueNotifier<bool> _rememberMeNotifier = ValueNotifier<bool>(false);
  final TurnstileController _turnstileController = TurnstileController();
  final ValueNotifier<String?> _captchaTokenNotifier = ValueNotifier<String?>(null);

  // Sign Up controllers & state
  final _signUpFormKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _signUpEmailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _signUpPasswordController = TextEditingController();
  final TextEditingController _signUpConfirmPasswordController = TextEditingController();
  final ValueNotifier<String?> _genderNotifier = ValueNotifier<String?>(null);
  final ValueNotifier<bool> _termsAcceptedNotifier = ValueNotifier<bool>(false);
  late final TapGestureRecognizer _termsRecognizer;

  @override
  void initState() {
    super.initState();
    _currentTabNotifier = ValueNotifier<int>(widget.initialTab.clamp(0, 1));
    _termsRecognizer = TapGestureRecognizer()..onTap = _openTermsSheet;
  }

  @override
  void dispose() {
    _currentTabNotifier.dispose();
    _scrollController.dispose();

    _signInEmailController.dispose();
    _signInPasswordController.dispose();
    _rememberMeNotifier.dispose();
    _captchaTokenNotifier.dispose();
    _turnstileController.dispose();

    _firstNameController.dispose();
    _lastNameController.dispose();
    _signUpEmailController.dispose();
    _phoneController.dispose();
    _signUpPasswordController.dispose();
    _signUpConfirmPasswordController.dispose();
    _genderNotifier.dispose();
    _termsAcceptedNotifier.dispose();
    _termsRecognizer.dispose();
    super.dispose();
  }

  void _switchTab(int index) {
    if (_currentTabNotifier.value == index) return;
    FocusScope.of(context).unfocus();
    HapticFeedback.selectionClick();
    _currentTabNotifier.value = index;

    if (_scrollController.hasClients && _scrollController.offset > 0) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _onSignInSubmitted() {
    FocusScope.of(context).unfocus();
    final captchaToken = _captchaTokenNotifier.value;
    if (!(_signInFormKey.currentState?.validate() ?? false)) return;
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
          email: _signInEmailController.text.trim(),
          password: _signInPasswordController.text,
          captchaToken: captchaToken,
        ),
      ),
    );
  }

  void _onSignUpSubmitted() {
    FocusScope.of(context).unfocus();
    if (_signUpFormKey.currentState?.validate() ?? false) {
      HapticFeedback.lightImpact();
      context.read<AuthBloc>().add(
        AuthSignUpEvent(
          body: {
            'first_name': _firstNameController.text.trim(),
            'last_name': _lastNameController.text.trim(),
            'phone_number': _phoneController.text.trim(),
            'email': _signUpEmailController.text.trim(),
            'gender': _genderNotifier.value,
            'password': _signUpPasswordController.text,
          },
        ),
      );
    }
  }

  void _openForgotPasswordPage() {
    FocusScope.of(context).unfocus();
    HapticFeedback.selectionClick();
    final email = _signInEmailController.text.trim();
    Navigator.pushNamed(
      context,
      AppRoutes.forgotPassword,
      arguments: email.isNotEmpty ? email : null,
    );
  }

  void _openTermsSheet() {
    FocusScope.of(context).unfocus();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, controller) => TermsAndConditionsSheet(scrollController: controller),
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

  @override
  Widget build(BuildContext context) {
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
          } else if (state is AuthSignUpSuccessState) {
            Navigator.pushNamed(
              context,
              AppRoutes.verifyOtp,
              arguments: VerifyOtpArgs(
                email: _signUpEmailController.text.trim(),
                otpType: OtpType.registration,
                payload: PayloadEntities(
                  firstName: _firstNameController.text.trim(),
                  lastName: _lastNameController.text.trim(),
                  gender: _genderNotifier.value,
                  email: _signUpEmailController.text.trim(),
                  phoneNumber: _phoneController.text.trim(),
                  username: null,
                  password: _signUpPasswordController.text,
                ),
              ),
            );
          } else if (state is AuthSignUpFailureState) {
            _showStatusSnackBar(
              message: state.message,
              backgroundColor: AppColors.seed,
              icon: Icons.error_outline_rounded,
              duration: const Duration(milliseconds: 2000),
            );
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.surface,
          body: SingleChildScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Single Fixed Atmospheric Navy Hero Banner
                Stack(
                  children: [
                    ValueListenableBuilder<int>(
                      valueListenable: _currentTabNotifier,
                      builder: (context, tabIndex, _) {
                        final isSignIn = tabIndex == 0;
                        return AuthHeader(
                          title: isSignIn ? 'Welcome Back' : 'Create Account',
                          subtitle: isSignIn
                              ? 'Fill out the information below to access your travel account.'
                              : 'Join Fly MM Trip and start booking with ease.',
                          height: _headerHeight,
                        );
                      },
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        height: _sheetOverlap.h,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
                        ),
                      ),
                    ),
                  ],
                ),

                // 2. Single Fixed White Sheet Body
                Container(
                  width: double.infinity,
                  color: AppColors.surface,
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(22.w, 0, 22.w, 24.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Animated Segmented Pill Toggle (Log In | Sign up)
                          ValueListenableBuilder<int>(
                            valueListenable: _currentTabNotifier,
                            builder: (context, tabIndex, _) {
                              return _buildAuthModeToggle(tabIndex);
                            },
                          ),
                          SizedBox(height: 22.h),

                          // Smooth Form Switcher — keeps Turnstile & inputs alive
                          // while sizing the sheet cleanly to the active form.
                          ValueListenableBuilder<int>(
                            valueListenable: _currentTabNotifier,
                            builder: (context, tabIndex, _) {
                              return AnimatedSize(
                                duration: const Duration(milliseconds: 240),
                                curve: Curves.easeOutCubic,
                                alignment: Alignment.topCenter,
                                child: Stack(
                                  children: [
                                    Visibility(
                                      visible: tabIndex == 0,
                                      maintainState: true,
                                      child: _buildSignInForm(),
                                    ),
                                    Visibility(
                                      visible: tabIndex == 1,
                                      maintainState: true,
                                      child: _buildSignUpForm(),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAuthModeToggle(int activeTab) {
    return Container(
      height: 46.h,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(28.r),
        border: Border.all(color: AppColors.borderLight, width: 1.0),
      ),
      child: Stack(
        children: [
          // Smooth sliding white pill indicator
          AnimatedAlign(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment: activeTab == 0 ? Alignment.centerLeft : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1.0,
              child: Container(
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
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _switchTab(0),
                  behavior: HitTestBehavior.opaque,
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: GoogleFonts.montserrat(
                        fontSize: 13.5.sp,
                        fontWeight: activeTab == 0 ? FontWeight.w700 : FontWeight.w600,
                        color: activeTab == 0 ? AppColors.seed : AppColors.textSecondary,
                      ),
                      child: const Text('Log In'),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => _switchTab(1),
                  behavior: HitTestBehavior.opaque,
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: GoogleFonts.montserrat(
                        fontSize: 13.5.sp,
                        fontWeight: activeTab == 1 ? FontWeight.w700 : FontWeight.w600,
                        color: activeTab == 1 ? AppColors.seed : AppColors.textSecondary,
                      ),
                      child: const Text('Sign up'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSignInForm() {
    return AutofillGroup(
      child: Form(
        key: _signInFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Email Field
            AppTextFormField(
              label: 'Email',
              controller: _signInEmailController,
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
              controller: _signInPasswordController,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: FormValidators.validateLoginPassword,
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
            SizedBox(height: 24.h),

            // Bottom Sign Up Prompt
            Center(
              child: GestureDetector(
                onTap: () => _switchTab(1),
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
    );
  }

  Widget _buildSignUpForm() {
    return AutofillGroup(
      child: Form(
        key: _signUpFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // First & Last Name
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextFormField(
                    label: 'First Name',
                    controller: _firstNameController,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
                    placeholder: 'First name',
                    prefixIcon: Icon(
                      Icons.person_outline,
                      size: 19.sp,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: AppTextFormField(
                    label: 'Last Name',
                    controller: _lastNameController,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
                    placeholder: 'Last name',
                    prefixIcon: Icon(
                      Icons.person_outline,
                      size: 19.sp,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 14.h),

            // Email
            AppTextFormField(
              label: 'Email',
              controller: _signUpEmailController,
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
            SizedBox(height: 14.h),

            // Phone
            AppTextFormField(
              label: 'Mobile No',
              controller: _phoneController,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: FormValidators.validatePhone,
              placeholder: 'Enter mobile number',
              maxLength: 11,
              keyboardType: TextInputType.phone,
              prefixIcon: Icon(
                Icons.phone_outlined,
                size: 19.sp,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: 14.h),

            // Gender
            ValueListenableBuilder<String?>(
              valueListenable: _genderNotifier,
              builder: (context, selectedGender, _) {
                return AppDropdownField<String>(
                  label: 'Gender',
                  value: selectedGender,
                  items: const [
                    DropdownMenuItem(value: 'Male', child: Text('Male')),
                    DropdownMenuItem(value: 'Female', child: Text('Female')),
                  ],
                  onChanged: (val) => _genderNotifier.value = val,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: (val) => (val == null || val.isEmpty) ? 'Required' : null,
                  placeholder: 'Select Gender',
                  prefixIcon: Icon(
                    Icons.person_outline,
                    size: 19.sp,
                    color: AppColors.textSecondary,
                  ),
                );
              },
            ),
            SizedBox(height: 14.h),

            // Password
            AppTextFormField(
              label: 'Password',
              controller: _signUpPasswordController,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: FormValidators.validatePassword,
              placeholder: 'Create a password',
              isPassword: true,
              prefixIcon: Icon(
                Icons.lock_outline_rounded,
                size: 19.sp,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: 14.h),

            // Confirm Password
            AppTextFormField(
              label: 'Confirm Password',
              controller: _signUpConfirmPasswordController,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (val) => FormValidators.validateConfirmPassword(val, _signUpPasswordController.text),
              placeholder: 'Re-enter your password',
              isPassword: true,
              prefixIcon: Icon(
                Icons.lock_outline_rounded,
                size: 19.sp,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: 18.h),

            // Terms & Submit Button
            ValueListenableBuilder<bool>(
              valueListenable: _termsAcceptedNotifier,
              builder: (context, isAccepted, _) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GestureDetector(
                      onTap: () => _termsAcceptedNotifier.value = !isAccepted,
                      behavior: HitTestBehavior.opaque,
                      child: Row(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 18.w,
                            height: 18.w,
                            decoration: BoxDecoration(
                              color: isAccepted ? AppColors.seed : AppColors.surface,
                              borderRadius: BorderRadius.circular(5.r),
                              border: Border.all(
                                color: isAccepted ? AppColors.seed : AppColors.border,
                                width: 1.5,
                              ),
                            ),
                            child: isAccepted
                                ? Icon(Icons.check_rounded, color: AppColors.surface, size: 13.sp)
                                : null,
                          ),
                          SizedBox(width: 9.w),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                text: 'I agree to the ',
                                style: GoogleFonts.montserrat(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textSecondary,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Terms & Conditions',
                                    style: GoogleFonts.montserrat(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.seed,
                                    ),
                                    recognizer: _termsRecognizer,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24.h),
                    BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, state) {
                        final isLoading = state is AuthSignUpLoadingState;
                        final canSubmit = isAccepted && !isLoading;

                        return SizedBox(
                          width: double.infinity,
                          height: 50.h,
                          child: ElevatedButton(
                            onPressed: canSubmit ? _onSignUpSubmitted : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.seed,
                              disabledBackgroundColor: AppColors.border,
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
                                        'Creating account...',
                                        style: GoogleFonts.montserrat(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.surface,
                                        ),
                                      ),
                                    ],
                                  )
                                : Text(
                                    'Sign Up',
                                    style: GoogleFonts.montserrat(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w700,
                                      color: isAccepted
                                          ? AppColors.surface
                                          : AppColors.textSecondary,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
            ),
            SizedBox(height: 22.h),

            // Footer Sign In Prompt
            Center(
              child: GestureDetector(
                onTap: () => _switchTab(0),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 6.h),
                  child: RichText(
                    text: TextSpan(
                      text: 'Already have an account? ',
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
    );
  }
}
