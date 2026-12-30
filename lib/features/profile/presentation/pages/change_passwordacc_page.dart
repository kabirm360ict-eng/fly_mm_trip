import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/widgets/app_text_form_field.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../auth/presentation/widgets/form_validator.dart';
import '../../domain/entities/change_password_request_entities.dart';
import '../bloc/profile_bloc.dart';

class ChangePasswordaccPage extends StatefulWidget {
  const ChangePasswordaccPage({super.key});

  @override
  State<ChangePasswordaccPage> createState() => _ChangePasswordaccPageState();
}

class _ChangePasswordaccPageState extends State<ChangePasswordaccPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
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
          duration: const Duration(milliseconds: 2000),
        ),
      );
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    HapticFeedback.lightImpact();
    final request = ChangePasswordRequestEntities(
      oldPassword: _oldPasswordController.text,
      newPassword: _newPasswordController.text,
    );
    context.read<ProfileBloc>().add(ChangePasswordEvent(changePasswordRequestEntities: request));
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: const CustomAppBar(
          title: 'Change Password',
          showBackButton: true,
        ),
        body: BlocConsumer<ProfileBloc, ProfileState>(
          listener: (context, state) {
            if (state is ChangePasswordSuccessState) {
              _showStatusSnackBar(
                message: 'Password changed successfully!',
                backgroundColor: AppColors.success,
                icon: Icons.check_circle_rounded,
              );
              Navigator.pop(context);
            } else if (state is ChangePasswordFailureState) {
              _showStatusSnackBar(
                message: state.message,
                backgroundColor: AppColors.seed,
                icon: Icons.error_outline_rounded,
              );
            }
          },
          builder: (context, state) {
            final isLoading = state is ChangePasswordLoadingState;

            return SafeArea(
              top: false,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 28.h),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Clean Security Header Card
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(18.r),
                          border: Border.all(color: AppColors.border.withValues(alpha: 0.75), width: 1.0),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.textPrimary.withValues(alpha: 0.025),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48.w,
                              height: 48.w,
                              decoration: BoxDecoration(
                                color: AppColors.seedLightest,
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                              child: Icon(
                                Icons.lock_outline_rounded,
                                size: 24.sp,
                                color: AppColors.seed,
                              ),
                            ),
                            SizedBox(width: 14.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Keep your account secure',
                                    style: GoogleFonts.montserrat(
                                      fontSize: 14.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  SizedBox(height: 3.h),
                                  Text(
                                    'Use 8+ characters with uppercase, lowercase, number, and a symbol.',
                                    style: GoogleFonts.montserrat(
                                      fontSize: 11.5.sp,
                                      height: 1.4,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20.h),

                      // Password Form Card
                      Padding(
                        padding: EdgeInsets.only(left: 4.w, bottom: 8.h),
                        child: Text(
                          'PASSWORD',
                          style: GoogleFonts.montserrat(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(color: AppColors.border.withValues(alpha: 0.75), width: 1.0),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.textPrimary.withValues(alpha: 0.025),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppTextFormField(
                              label: 'Current Password',
                              controller: _oldPasswordController,
                              placeholder: 'Enter current password',
                              isPassword: true,
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              prefixIcon: Icon(
                                Icons.lock_outline_rounded,
                                size: 18.sp,
                                color: AppColors.textSecondary,
                              ),
                              validator: (val) {
                                if (val == null || val.isEmpty) return 'Current password is required';
                                return null;
                              },
                            ),
                            SizedBox(height: 16.h),
                            AppTextFormField(
                              label: 'New Password',
                              controller: _newPasswordController,
                              placeholder: 'Enter new password',
                              isPassword: true,
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              prefixIcon: Icon(
                                Icons.lock_reset_rounded,
                                size: 18.sp,
                                color: AppColors.textSecondary,
                              ),
                              validator: FormValidators.validatePassword,
                            ),
                            SizedBox(height: 16.h),
                            AppTextFormField(
                              label: 'Confirm New Password',
                              controller: _confirmPasswordController,
                              placeholder: 'Re-enter new password',
                              isPassword: true,
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              prefixIcon: Icon(
                                Icons.lock_outline_rounded,
                                size: 18.sp,
                                color: AppColors.textSecondary,
                              ),
                              validator: (val) => FormValidators.validateConfirmPassword(val, _newPasswordController.text),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 24.h),

                      // Primary Pill Submit Button
                      SizedBox(
                        width: double.infinity,
                        height: 50.h,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : _submit,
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
                                      'Updating password...',
                                      style: GoogleFonts.montserrat(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.surface,
                                      ),
                                    ),
                                  ],
                                )
                              : Text(
                                  'Change Password',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
