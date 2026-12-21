// ignore_for_file: deprecated_member_use

import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fly_mm_trip/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:fly_mm_trip/core/constant/app_images.dart';
import 'package:fly_mm_trip/core/constant/app_urls.dart';
import 'package:fly_mm_trip/core/widgets/app_image_preview_dialog.dart';
import 'package:fly_mm_trip/core/widgets/app_text_form_field.dart';
import 'package:fly_mm_trip/core/utilities/wavy_header_clipper.dart';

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
    if (data != null) {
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        top: false,
        child: BlocConsumer<ProfileBloc, ProfileState>(
          listener: (context, state) {
            if (state is ProfileSuccessState) {
              _populateData(state);
            } else if (state is UpdateProfileSuccessState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Profile updated successfully!'),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
              );
              // Refresh data after update
              context.read<ProfileBloc>().add(GetProfileEvent());
            } else if (state is UpdateProfileFailureState) {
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
            if (state is ProfileLoadingState) {
              return const Center(child: CircularProgressIndicator());
            }

            final isUpdating = state is UpdateProfileLoadingState;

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
                            decoration: BoxDecoration(
                              color: AppColors.seed,
                              image: const DecorationImage(image: AssetImage(AppImages.bg), fit: BoxFit.cover, opacity: 0.15),
                            ),
                          ),
                        ),
                      ),

                      // Back Button & Title
                      Positioned(
                        top: 0.h,
                        left: 16.w,
                        right: 16.w,
                        child: SafeArea(
                          bottom: false,
                          child: Padding(
                            padding: EdgeInsets.only(top: 2.h),
                            child: Row(
                              children: [
                                IconButton(
                                  onPressed: () => Navigator.pop(context),
                                  icon: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 22.sp),
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  "Profile Settings",
                                  style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w600, color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Profile Image Picker
                      Positioned(
                        top: 130.h,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Stack(
                            children: [
                              Container(
                                height: 100.r,
                                width: 100.r,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.grey.shade200,
                                  border: Border.all(color: Colors.white, width: 4),
                                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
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
                                                placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                                                errorWidget: (context, url, error) => Icon(Icons.person, size: 50.r, color: Colors.grey),
                                              )
                                            : Icon(Icons.person, size: 50.r, color: Colors.grey),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: _pickImage,
                                  child: Container(
                                    padding: EdgeInsets.all(6.r),
                                    decoration: BoxDecoration(
                                      color: AppColors.seed,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white, width: 2),
                                    ),
                                    child: Icon(Icons.camera_alt, size: 16.sp, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Status Badges
                      Positioned(
                        top: 245.h,
                        left: 0,
                        right: 0,
                        child: AnimatedBuilder(
                          animation: Listenable.merge([_isVerified, _isActive]),
                          builder: (context, _) {
                            final isVerified = _isVerified.value;
                            final isActive = _isActive.value;
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Verification Badge
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                  decoration: BoxDecoration(
                                    color: isVerified ? Colors.blue.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(color: isVerified ? Colors.blue.shade200 : Colors.orange.shade200),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isVerified ? Icons.verified : Icons.error_outline,
                                        size: 12.sp,
                                        color: isVerified ? Colors.blue : Colors.orange,
                                      ),
                                      SizedBox(width: 4.w),
                                      Text(
                                        isVerified ? "Verified" : "Not Verified",
                                        style: TextStyle(
                                          fontSize: 10.sp,
                                          fontWeight: FontWeight.w600,
                                          color: isVerified ? Colors.blue : Colors.orange,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                // Account Status Badge
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                  decoration: BoxDecoration(
                                    color: isActive ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(color: isActive ? Colors.green.shade200 : Colors.red.shade200),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        height: 6.r,
                                        width: 6.r,
                                        decoration: BoxDecoration(color: isActive ? Colors.green : Colors.red, shape: BoxShape.circle),
                                      ),
                                      SizedBox(width: 4.w),
                                      Text(
                                        isActive ? "Active" : "Inactive",
                                        style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w600, color: isActive ? Colors.green : Colors.red),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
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
                              SizedBox(height: 290.h),

                              // Username
                              AppTextFormField(
                                label: "Username",
                                controller: _usernameController,
                                placeholder: "Enter username",
                                prefixIcon: Icon(Icons.person_outline, size: 20.sp, color: Colors.black45),
                              ),
                              SizedBox(height: 16.h),

                              // First Name
                              AppTextFormField(label: "First Name", controller: _firstNameController, placeholder: "Enter first name"),
                              SizedBox(height: 16.h),

                              // Last Name
                              AppTextFormField(label: "Last Name", controller: _lastNameController, placeholder: "Enter last name"),
                              SizedBox(height: 16.h),

                              // Email (Read Only)
                              AppTextFormField(
                                label: "Email",
                                controller: _emailController,
                                readOnly: true,
                                placeholder: "Email address",
                                prefixIcon: Icon(Icons.email_outlined, size: 20.sp, color: Colors.black45),
                              ),
                              SizedBox(height: 16.h),

                              // Phone (Read Only)
                              AppTextFormField(
                                label: "Phone Number",
                                controller: _phoneController,
                                readOnly: true,
                                placeholder: "Phone number",
                                prefixIcon: Icon(Icons.phone_outlined, size: 20.sp, color: Colors.black45),
                              ),
                              SizedBox(height: 16.h),

                              // Gender Dropdown
                              Padding(
                                padding: EdgeInsets.only(left: 2.w, bottom: 4.h),
                                child: Text(
                                  "Gender",
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.3,
                                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65),
                                  ),
                                ),
                              ),
                              ValueListenableBuilder<String?>(
                                valueListenable: _selectedGender,
                                builder: (context, selectedGender, _) {
                                  return DropdownButtonFormField<String>(
                                    value: selectedGender,
                                    icon: Icon(Icons.arrow_drop_down, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5)),
                                    style: TextStyle(fontSize: 13.sp, color: Theme.of(context).colorScheme.onSurface),
                                    decoration: InputDecoration(
                                      hintText: "Select Gender",
                                      hintStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4), fontSize: 13.sp),
                                      contentPadding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 14.w),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11.r),
                                        borderSide: BorderSide(color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3)),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11.r),
                                        borderSide: BorderSide(color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.25)),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11.r),
                                        borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.3),
                                      ),
                                    ),
                                    items: ['Male', 'Female']
                                        .map(
                                          (gender) => DropdownMenuItem(
                                            value: gender,
                                            child: Text(
                                              gender,
                                              style: TextStyle(fontSize: 13.sp, color: Theme.of(context).colorScheme.onSurface),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (val) {
                                      _selectedGender.value = val;
                                    },
                                  );
                                },
                              ),
                              SizedBox(height: 32.h),

                              // Update Button
                              SizedBox(
                                width: double.infinity,
                                height: 48.h,
                                child: FilledButton(
                                  onPressed: isUpdating
                                      ? null
                                      : () {
                                          if (_formKey.currentState?.validate() ?? false) {
                                            final body = {
                                              'username': _usernameController.text,
                                              'first_name': _firstNameController.text,
                                              'last_name': _lastNameController.text,
                                              'gender': _selectedGender.value ?? '',
                                            };

                                            Map<String, String>? files;
                                            if (_imageFile.value != null) {
                                              files = {'photo': _imageFile.value!.path};
                                            }

                                            context.read<ProfileBloc>().add(UpdateProfileEvent(body: body, files: files));
                                          }
                                        },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.seed,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                                  ),
                                  child: isUpdating
                                      ? SizedBox(
                                          height: 20.h,
                                          width: 20.h,
                                          child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                        )
                                      : Text(
                                          "Save Changes",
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
