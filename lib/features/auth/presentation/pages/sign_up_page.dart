import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../../../../core/utilities/wavy_header_clipper.dart';
import '../../../../core/widgets/app_dropdown_field.dart';
import '../../../../core/widgets/app_text_form_field.dart';
import '../../domain/entities/verify_otp_request_entities.dart';
import '../bloc/auth_bloc.dart';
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
    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => DraggableScrollableSheet(
            initialChildSize: 0.85,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            builder: (_, controller) {
              return TermsAndConditionsSheet(scrollController: controller);
            },
          ),
        );
      };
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

  void _onSignUpSubmitted() {
    if (_formKey.currentState!.validate()) {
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

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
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
                              "Sign up",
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
                              "Create an account to start booking with ease.",
                              style: GoogleFonts.montserrat(fontSize: 12.5.sp, color: const Color(0xFF64748B), height: 1.4),
                            ),
                            SizedBox(height: 26.h),

                            // Name Fields (First Name & Last Name)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: AppTextFormField(
                                    label: "First Name",
                                    controller: _firstNameController,
                                    autovalidateMode: AutovalidateMode.onUserInteraction,
                                    validator: (val) {
                                      if (val == null || val.isEmpty) {
                                        return 'Required';
                                      }
                                      return null;
                                    },
                                    placeholder: "First name",
                                    prefixIcon: Icon(Icons.person_outline, size: 20.sp, color: Colors.black45),
                                  ),
                                ),
                                SizedBox(width: 14.w),
                                Expanded(
                                  child: AppTextFormField(
                                    label: "Last Name",
                                    controller: _lastNameController,
                                    autovalidateMode: AutovalidateMode.onUserInteraction,
                                    validator: (val) {
                                      if (val == null || val.isEmpty) {
                                        return 'Required';
                                      }
                                      return null;
                                    },
                                    placeholder: "Last name",
                                    prefixIcon: Icon(Icons.person_outline, size: 20.sp, color: Colors.black45),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16.h),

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
                            SizedBox(height: 16.h),

                            // Phone Field
                            AppTextFormField(
                              label: "Mobile No",
                              controller: _phoneController,
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              validator: FormValidators.validatePhone,
                              placeholder: "Enter mobile number",
                              maxLength: 11,
                              keyboardType: TextInputType.phone,
                              prefixIcon: Icon(Icons.phone_outlined, size: 20.sp, color: Colors.black45),
                            ),
                            SizedBox(height: 16.h),

                            // Gender Field
                            ValueListenableBuilder<String?>(
                              valueListenable: _genderNotifier,
                              builder: (context, selectedGender, _) {
                                return AppDropdownField<String>(
                                  label: "Gender",
                                  value: selectedGender,
                                  items: const [
                                    DropdownMenuItem(value: "Male", child: Text("Male")),
                                    DropdownMenuItem(value: "Female", child: Text("Female")),
                                  ],
                                  onChanged: (val) {
                                    _genderNotifier.value = val;
                                  },
                                  autovalidateMode: AutovalidateMode.onUserInteraction,
                                  validator: (val) {
                                    if (val == null || val.isEmpty) {
                                      return 'Required';
                                    }
                                    return null;
                                  },
                                  placeholder: "Select Gender",
                                  prefixIcon: Icon(Icons.person_outline, size: 20.sp, color: Colors.black45),
                                );
                              },
                            ),
                            SizedBox(height: 16.h),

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
                            SizedBox(height: 20.h),

                            // Terms & Conditions and Submit Button
                            ValueListenableBuilder<bool>(
                              valueListenable: _termsAcceptedNotifier,
                              builder: (context, isAccepted, child) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Terms Checkbox
                                    GestureDetector(
                                      onTap: () {
                                        _termsAcceptedNotifier.value = !_termsAcceptedNotifier.value;
                                      },
                                      behavior: HitTestBehavior.opaque,
                                      child: Row(
                                        children: [
                                          AnimatedContainer(
                                            duration: const Duration(milliseconds: 180),
                                            width: 19.w,
                                            height: 19.w,
                                            decoration: BoxDecoration(
                                              color: isAccepted ? AppColors.seed : Colors.white,
                                              borderRadius: BorderRadius.circular(5.r),
                                              border: Border.all(color: isAccepted ? AppColors.seed : const Color(0xFFCBD5E1), width: 1.5),
                                            ),
                                            child: isAccepted ? Icon(Icons.check_rounded, color: Colors.white, size: 13.sp) : null,
                                          ),
                                          SizedBox(width: 9.w),
                                          Expanded(
                                            child: RichText(
                                              text: TextSpan(
                                                text: "I agree to the ",
                                                style: GoogleFonts.montserrat(
                                                  fontSize: 12.sp,
                                                  fontWeight: FontWeight.w500,
                                                  color: const Color(0xFF475569),
                                                ),
                                                children: [
                                                  TextSpan(
                                                    text: "Terms & Conditions",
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
                                    SizedBox(height: 28.h),

                                    // Sign up Button
                                    BlocBuilder<AuthBloc, AuthState>(
                                      builder: (context, state) {
                                        final isLoading = state is AuthSignUpLoadingState;
                                        final bool canSubmit = isAccepted && !isLoading;

                                        return Container(
                                          width: double.infinity,
                                          height: 48.h,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(14.r),
                                            gradient: canSubmit ? const LinearGradient(colors: [Color(0xFFFF3333), AppColors.seed]) : null,
                                            color: canSubmit ? null : Colors.grey.shade300,
                                            boxShadow: canSubmit
                                                ? [
                                                    BoxShadow(
                                                      color: AppColors.seed.withValues(alpha: 0.32),
                                                      blurRadius: 14,
                                                      offset: const Offset(0, 5),
                                                    ),
                                                  ]
                                                : null,
                                          ),
                                          child: ElevatedButton(
                                            onPressed: canSubmit ? _onSignUpSubmitted : null,
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.transparent,
                                              disabledBackgroundColor: Colors.transparent,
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
                                                        "Creating Account...",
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
                                                        "Sign Up",
                                                        style: GoogleFonts.montserrat(
                                                          fontSize: 15.sp,
                                                          fontWeight: FontWeight.w700,
                                                          color: isAccepted ? Colors.white : Colors.grey.shade600,
                                                          letterSpacing: 0.3,
                                                        ),
                                                      ),
                                                      if (isAccepted) ...[
                                                        SizedBox(width: 8.w),
                                                        const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                                                      ],
                                                    ],
                                                  ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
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

                            // Login Link
                            Center(
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.pushNamed(context, AppRoutes.signIn);
                                },
                                child: RichText(
                                  text: TextSpan(
                                    text: "Already have an account? ",
                                    style: GoogleFonts.montserrat(fontSize: 13.sp, color: const Color(0xFF64748B), fontWeight: FontWeight.w400),
                                    children: [
                                      TextSpan(
                                        text: "Login here",
                                        style: GoogleFonts.montserrat(fontSize: 13.sp, color: AppColors.seed, fontWeight: FontWeight.w700),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 40.h),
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
