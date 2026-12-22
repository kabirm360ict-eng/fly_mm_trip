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
import '../../domain/entities/verify_otp_request_entities.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_header.dart';
import '../widgets/form_validator.dart';
import '../widgets/terms_and_conditions_sheet.dart';
import 'verify_otp_screen.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final ValueNotifier<String?> _genderNotifier = ValueNotifier<String?>(null);
  final ValueNotifier<bool> _termsAcceptedNotifier = ValueNotifier<bool>(false);
  late final TapGestureRecognizer _termsRecognizer;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()..onTap = _openTermsSheet;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _genderNotifier.dispose();
    _termsAcceptedNotifier.dispose();
    _termsRecognizer.dispose();
    super.dispose();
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

  void _onSignUpSubmitted() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() ?? false) {
      HapticFeedback.lightImpact();
      context.read<AuthBloc>().add(
        AuthSignUpEvent(
          body: {
            'first_name': _firstNameController.text.trim(),
            'last_name': _lastNameController.text.trim(),
            'phone_number': _phoneController.text.trim(),
            'email': _emailController.text.trim(),
            'gender': _genderNotifier.value,
            'password': _passwordController.text,
          },
        ),
      );
    }
  }

  void _goToSignIn() {
    HapticFeedback.selectionClick();
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.signIn);
    }
  }

  void _showErrorSnackBar(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error_outline_rounded, color: AppColors.surface, size: 18.sp),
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
          backgroundColor: AppColors.seed,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          duration: const Duration(milliseconds: 2000),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    const double headerHeight = 225;
    const double sheetOverlap = 26;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthSignUpSuccessState) {
            Navigator.pushNamed(
              context,
              AppRoutes.verifyOtp,
              arguments: VerifyOtpArgs(
                email: _emailController.text.trim(),
                otpType: OtpType.registration,
                payload: PayloadEntities(
                  firstName: _firstNameController.text.trim(),
                  lastName: _lastNameController.text.trim(),
                  gender: _genderNotifier.value,
                  email: _emailController.text.trim(),
                  phoneNumber: _phoneController.text.trim(),
                  username: null,
                  password: _passwordController.text,
                ),
              ),
            );
          } else if (state is AuthSignUpFailureState) {
            _showErrorSnackBar(state.message);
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
                          title: 'Create Account',
                          subtitle: 'Join Fly MM Trip and start booking with ease.',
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
                            padding: EdgeInsets.fromLTRB(22.w, 0, 22.w, 24.h),
                            child: AutofillGroup(
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    // Segmented Pill Switch (Log In | Sign up)
                                    _buildAuthModeToggle(),
                                    SizedBox(height: 22.h),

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
                                      controller: _passwordController,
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
                                        onTap: _goToSignIn,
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
          // Inactive: Log In
          Expanded(
            child: GestureDetector(
              onTap: _goToSignIn,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 11.h),
                child: Text(
                  'Log In',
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
          // Active: Sign up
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
                'Sign up',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.seed,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
