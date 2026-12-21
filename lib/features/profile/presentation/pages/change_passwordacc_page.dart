import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:fly_mm_trip/core/constant/app_images.dart';
import 'package:fly_mm_trip/core/widgets/app_text_form_field.dart';
import 'package:fly_mm_trip/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:fly_mm_trip/features/profile/domain/entities/change_password_request_entities.dart';
import 'package:fly_mm_trip/core/utilities/wavy_header_clipper.dart';

class ChangePasswordaccPage extends StatefulWidget {
  const ChangePasswordaccPage({super.key});

  @override
  State<ChangePasswordaccPage> createState() => _ChangePasswordaccPageState();
}

class _ChangePasswordaccPageState extends State<ChangePasswordaccPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final request = ChangePasswordRequestEntities(oldPassword: _oldPasswordController.text, newPassword: _newPasswordController.text);
      context.read<ProfileBloc>().add(ChangePasswordEvent(changePasswordRequestEntities: request));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        top: false,
        child: BlocConsumer<ProfileBloc, ProfileState>(
          listener: (context, state) {
            if (state is ChangePasswordSuccessState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Password changed successfully!'),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
              );
              Navigator.pop(context);
            } else if (state is ChangePasswordFailureState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
              );
            }
          },
          builder: (context, state) {
            final isLoading = state is ChangePasswordLoadingState;

            return CustomScrollView(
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
                            height: 250.h,
                            width: double.infinity,
                            decoration: const BoxDecoration(
                              color: AppColors.seed,
                              image: DecorationImage(image: AssetImage(AppImages.bg), fit: BoxFit.cover, opacity: 0.15),
                            ),
                          ),
                        ),
                      ),

                      // Back Button & Title
                      Positioned(
                        top: 50.h,
                        left: 16.w,
                        right: 16.w,
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 22.sp),
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              "Change Password",
                              style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w600, color: Colors.white),
                            ),
                          ],
                        ),
                      ),

                      // Lock Icon in the center of the wave
                      Positioned(
                        top: 130.h,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            height: 100.r,
                            width: 100.r,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
                            ),
                            child: Icon(Icons.lock_outline_rounded, size: 50.r, color: AppColors.seed),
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
                              SizedBox(height: 270.h),

                              // Old Password
                              AppTextFormField(
                                label: "Current Password",
                                controller: _oldPasswordController,
                                placeholder: "Enter current password",
                                isPassword: true,
                                prefixIcon: Icon(Icons.lock_outline, size: 20.sp, color: Colors.black45),
                                validator: (val) {
                                  if (val == null || val.isEmpty) return "Current password is required";
                                  return null;
                                },
                              ),
                              SizedBox(height: 16.h),

                              // New Password
                              AppTextFormField(
                                label: "New Password",
                                controller: _newPasswordController,
                                placeholder: "Enter new password",
                                isPassword: true,
                                prefixIcon: Icon(Icons.lock_reset_outlined, size: 20.sp, color: Colors.black45),
                                validator: (val) {
                                  if (val == null || val.isEmpty) return "New password is required";
                                  if (val.length < 6) return "Password must be at least 6 characters";
                                  return null;
                                },
                              ),
                              SizedBox(height: 32.h),

                              // Update Button
                              SizedBox(
                                width: double.infinity,
                                height: 48.h,
                                child: FilledButton(
                                  onPressed: isLoading ? null : _submit,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.seed,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                                  ),
                                  child: isLoading
                                      ? SizedBox(
                                          height: 20.h,
                                          width: 20.h,
                                          child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                        )
                                      : Text(
                                          "Change Password",
                                          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600, color: Colors.white),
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
            );
          },
        ),
      ),
    );
  }
}
