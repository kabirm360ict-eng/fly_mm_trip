import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/widgets/app_dropdown_field.dart';
import '../../../../core/widgets/app_image_preview_dialog.dart';
import '../../../../core/widgets/app_text_form_field.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../bloc/profile_bloc.dart';

class ProfileSettingsPage extends StatefulWidget {
  const ProfileSettingsPage({super.key});

  @override
  State<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  final ValueNotifier<String?> _selectedGender = ValueNotifier(null);
  final ValueNotifier<File?> _imageFile = ValueNotifier(null);
  final ValueNotifier<String?> _currentPhotoUrl = ValueNotifier(null);
  final ValueNotifier<bool> _isVerified = ValueNotifier(false);
  final ValueNotifier<bool> _isActive = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(GetProfileEvent());
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _selectedGender.dispose();
    _imageFile.dispose();
    _currentPhotoUrl.dispose();
    _isVerified.dispose();
    _isActive.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    HapticFeedback.selectionClick();
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      _imageFile.value = File(pickedFile.path);
    }
  }

  String _cleanStr(dynamic val) {
    if (val == null) return '';
    final s = val.toString().trim();
    final lower = s.toLowerCase();
    return (lower == 'null' || lower == 'undefined' || lower == '--') ? '' : s;
  }

  void _populateData(ProfileSuccessState state) {
    final data = state.profileEntities.data;
    if (data == null) return;

    _firstNameController.text = _cleanStr(data.firstName);
    _lastNameController.text = _cleanStr(data.lastName);
    _usernameController.text = _cleanStr(data.username);
    _emailController.text = _cleanStr(data.email);
    _phoneController.text = _cleanStr(data.phoneNumber);

    final genderStr = data.gender?.toString();
    if (genderStr == 'Male' || genderStr == 'Female') {
      _selectedGender.value = genderStr;
    }

    final photoStr = data.photo?.toString();
    if (photoStr != null && photoStr.isNotEmpty) {
      if (photoStr.startsWith('http')) {
        _currentPhotoUrl.value = photoStr;
      } else {
        final cleanPhotoStr = photoStr.startsWith('/') ? photoStr.substring(1) : photoStr;
        _currentPhotoUrl.value = "${AppUrls.imageBaseUrl}/$cleanPhotoStr";
      }
    } else {
      _currentPhotoUrl.value = null;
    }

    final isV = data.isVerified;
    _isVerified.value = isV == true || isV?.toString() == 'true' || isV?.toString() == '1';

    final stat = data.status;
    _isActive.value = stat == true || stat?.toString() == 'true' || stat?.toString() == '1';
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

  void _onSaveChanges() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    HapticFeedback.lightImpact();
    final body = {
      'username': _usernameController.text.trim(),
      'first_name': _firstNameController.text.trim(),
      'last_name': _lastNameController.text.trim(),
      'gender': _selectedGender.value ?? '',
    };

    Map<String, String>? files;
    if (_imageFile.value != null) {
      files = {'photo': _imageFile.value!.path};
    }

    context.read<ProfileBloc>().add(UpdateProfileEvent(body: body, files: files));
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
          title: 'Personal Settings',
          showBackButton: true,
        ),
        body: BlocConsumer<ProfileBloc, ProfileState>(
          listener: (context, state) {
            if (state is ProfileSuccessState) {
              _populateData(state);
            } else if (state is UpdateProfileSuccessState) {
              _showStatusSnackBar(
                message: 'Profile updated successfully!',
                backgroundColor: AppColors.success,
                icon: Icons.check_circle_rounded,
              );
              context.read<ProfileBloc>().add(GetProfileEvent());
            } else if (state is UpdateProfileFailureState) {
              _showStatusSnackBar(
                message: state.message,
                backgroundColor: AppColors.seed,
                icon: Icons.error_outline_rounded,
              );
            }
          },
          builder: (context, state) {
            if (state is ProfileLoadingState) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.seed, strokeWidth: 2.5),
              );
            }

            final isUpdating = state is UpdateProfileLoadingState;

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
                      // 1. Profile Photo & Status Card
                      _buildProfileHeaderCard(),
                      SizedBox(height: 20.h),

                      // 2. Personal Details Section
                      _buildSectionTitle('PERSONAL DETAILS'),
                      _buildFormCard([
                        AppTextFormField(
                          label: 'Username',
                          controller: _usernameController,
                          placeholder: 'Enter username',
                          prefixIcon: Icon(
                            Icons.alternate_email_rounded,
                            size: 18.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        SizedBox(height: 14.h),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: AppTextFormField(
                                label: 'First Name',
                                controller: _firstNameController,
                                placeholder: 'First name',
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: AppTextFormField(
                                label: 'Last Name',
                                controller: _lastNameController,
                                placeholder: 'Last name',
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 14.h),
                        ValueListenableBuilder<String?>(
                          valueListenable: _selectedGender,
                          builder: (context, selectedGender, _) {
                            return AppDropdownField<String>(
                              label: 'Gender',
                              value: selectedGender,
                              items: const [
                                DropdownMenuItem(value: 'Male', child: Text('Male')),
                                DropdownMenuItem(value: 'Female', child: Text('Female')),
                              ],
                              onChanged: (val) => _selectedGender.value = val,
                              placeholder: 'Select Gender',
                              prefixIcon: Icon(
                                Icons.person_outline_rounded,
                                size: 19.sp,
                                color: AppColors.textSecondary,
                              ),
                            );
                          },
                        ),
                      ]),
                      SizedBox(height: 18.h),

                      // 3. Contact Information (Read-only)
                      _buildSectionTitle('CONTACT INFORMATION'),
                      _buildFormCard([
                        AppTextFormField(
                          label: 'Email Address',
                          controller: _emailController,
                          readOnly: true,
                          placeholder: 'Email address',
                          prefixIcon: Icon(
                            Icons.email_outlined,
                            size: 18.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        SizedBox(height: 14.h),
                        AppTextFormField(
                          label: 'Phone Number',
                          controller: _phoneController,
                          readOnly: true,
                          placeholder: 'Phone number',
                          prefixIcon: Icon(
                            Icons.phone_outlined,
                            size: 18.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 14.sp,
                              color: AppColors.textSecondary.withValues(alpha: 0.7),
                            ),
                            SizedBox(width: 6.w),
                            Expanded(
                              child: Text(
                                'Email and phone number cannot be changed here.',
                                style: GoogleFonts.montserrat(
                                  fontSize: 11.sp,
                                  color: AppColors.textSecondary.withValues(alpha: 0.8),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ]),
                      SizedBox(height: 24.h),

                      // 4. Primary Pill Save Button
                      SizedBox(
                        width: double.infinity,
                        height: 50.h,
                        child: ElevatedButton(
                          onPressed: isUpdating ? null : _onSaveChanges,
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
                          child: isUpdating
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
                                      'Saving changes...',
                                      style: GoogleFonts.montserrat(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.surface,
                                      ),
                                    ),
                                  ],
                                )
                              : Text(
                                  'Save Changes',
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

  Widget _buildProfileHeaderCard() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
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
          // Avatar with camera picker badge
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 72.r,
                height: 72.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.borderLight,
                  border: Border.all(color: AppColors.border, width: 2),
                ),
                child: AnimatedBuilder(
                  animation: Listenable.merge([_imageFile, _currentPhotoUrl]),
                  builder: (context, _) {
                    final imageFile = _imageFile.value;
                    final currentPhotoUrl = _currentPhotoUrl.value;
                    final hasImage = imageFile != null || (currentPhotoUrl != null && currentPhotoUrl.isNotEmpty);

                    return GestureDetector(
                      onTap: hasImage
                          ? () => AppImagePreviewDialog.show(
                                context,
                                imageFile: imageFile,
                                imageUrl: imageFile == null ? currentPhotoUrl : null,
                              )
                          : _pickImage,
                      child: ClipOval(
                        child: imageFile != null
                            ? Image.file(imageFile, fit: BoxFit.cover)
                            : (currentPhotoUrl != null && currentPhotoUrl.isNotEmpty)
                            ? CachedNetworkImage(
                                imageUrl: currentPhotoUrl,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => const Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.seed,
                                  ),
                                ),
                                errorWidget: (context, url, error) => Icon(
                                  Icons.person_outline_rounded,
                                  size: 34.r,
                                  color: AppColors.textSecondary,
                                ),
                              )
                            : Icon(
                                Icons.person_outline_rounded,
                                size: 34.r,
                                color: AppColors.textSecondary,
                              ),
                      ),
                    );
                  },
                ),
              ),
              Positioned(
                bottom: -2,
                right: -2,
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: 28.r,
                    height: 28.r,
                    decoration: BoxDecoration(
                      color: AppColors.seed,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.surface, width: 2),
                    ),
                    child: Icon(Icons.camera_alt_rounded, size: 13.sp, color: AppColors.surface),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(width: 16.w),

          // Info & Status Badges
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Profile Photo',
                  style: GoogleFonts.montserrat(
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.2,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  'Tap the camera icon to update your photo.',
                  style: GoogleFonts.montserrat(
                    fontSize: 11.5.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: 10.h),
                AnimatedBuilder(
                  animation: Listenable.merge([_isVerified, _isActive]),
                  builder: (context, _) {
                    final isVerified = _isVerified.value;
                    final isActive = _isActive.value;
                    return Wrap(
                      spacing: 8.w,
                      runSpacing: 6.h,
                      children: [
                        _buildStatusBadge(
                          icon: isVerified ? Icons.verified_rounded : Icons.error_outline_rounded,
                          label: isVerified ? 'Verified' : 'Unverified',
                          color: isVerified ? const Color(0xFF2563EB) : const Color(0xFFD97706),
                          bgColor: isVerified ? const Color(0xFFEFF6FF) : const Color(0xFFFFFBEB),
                        ),
                        _buildStatusBadge(
                          dotColor: isActive ? AppColors.success : AppColors.seed,
                          label: isActive ? 'Active' : 'Inactive',
                          color: isActive ? const Color(0xFF047857) : AppColors.seed,
                          bgColor: isActive ? const Color(0xFFECFDF5) : AppColors.seedLightest,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge({
    IconData? icon,
    Color? dotColor,
    required String label,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null)
            Icon(icon, size: 12.sp, color: color)
          else if (dotColor != null)
            Container(
              width: 6.r,
              height: 6.r,
              decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
            ),
          SizedBox(width: 4.w),
          Text(
            label,
            style: GoogleFonts.montserrat(
              fontSize: 10.5.sp,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w, bottom: 8.h),
      child: Text(
        title,
        style: GoogleFonts.montserrat(
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _buildFormCard(List<Widget> children) {
    return Container(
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
        children: children,
      ),
    );
  }
}
