// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/entities/create_traveler_request_entities.dart';
import '../bloc/create_traveler/create_traveler_bloc.dart';
import '../bloc/create_traveler/create_traveler_event.dart';
import '../bloc/create_traveler/create_traveler_state.dart';
import '../../../../core/utilities/name_sanitizer.dart';
import '../widgets/traveler_text_field.dart';
import '../widgets/traveler_date_picker.dart';

class AddTravelerPage extends StatefulWidget {
  const AddTravelerPage({super.key});

  @override
  State<AddTravelerPage> createState() => _AddTravelerPageState();
}

class _AddTravelerPageState extends State<AddTravelerPage> {
  final _formKey = GlobalKey<FormState>();

  final ValueNotifier<String> _referenceNotifier = ValueNotifier('MR');
  final ValueNotifier<String?> _passengerTypeNotifier = ValueNotifier(null);

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  final ValueNotifier<DateTime?> _dobNotifier = ValueNotifier(null);
  final _passportNumberController = TextEditingController();
  final ValueNotifier<DateTime?> _passportExpiryNotifier = ValueNotifier(null);

  final _frequentFlyerNumberController = TextEditingController();
  final _frequentFlyerAirlineController = TextEditingController();

  final List<String> _references = ['MISS', 'MASTER', 'MS', 'MR', 'MRS'];
  final List<String> _passengerTypes = ['Adult (12+ Yrs)', 'Child (2-11 Yrs)', 'Infant (0-2 Yrs)'];

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passportNumberController.dispose();
    _frequentFlyerNumberController.dispose();
    _frequentFlyerAirlineController.dispose();

    _referenceNotifier.dispose();
    _passengerTypeNotifier.dispose();
    _dobNotifier.dispose();
    _passportExpiryNotifier.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      if (_passengerTypeNotifier.value == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please select a Passenger Type'),
            backgroundColor: AppColors.seed,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          ),
        );
        return;
      }

      if (_dobNotifier.value == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please select Date of Birth'),
            backgroundColor: AppColors.seed,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          ),
        );
        return;
      }

      String? apiType;
      if (_passengerTypeNotifier.value == 'Adult (12+ Yrs)') {
        apiType = 'ADT';
      } else if (_passengerTypeNotifier.value == 'Infant (0-2 Yrs)') {
        apiType = 'INF';
      } else if (_passengerTypeNotifier.value == 'Child (2-11 Yrs)') {
        final dobValue = _dobNotifier.value!;
        final today = DateTime.now();
        int age = today.year - dobValue.year;
        if (today.month < dobValue.month || (today.month == dobValue.month && today.day < dobValue.day)) {
          age--;
        }
        if (age < 2) {
          apiType = 'INF';
        } else if (age > 11) {
          apiType = 'ADT';
        } else {
          apiType = 'C${age.toString().padLeft(2, '0')}';
        }
      }

      final passportExpiryValue = _passportExpiryNotifier.value;
      if (passportExpiryValue != null) {
        final now = DateTime.now();
        final sixMonthsFromNow = DateTime(now.year, now.month + 6, now.day);
        final passportDate = DateTime(passportExpiryValue.year, passportExpiryValue.month, passportExpiryValue.day);
        final minValidDate = DateTime(sixMonthsFromNow.year, sixMonthsFromNow.month, sixMonthsFromNow.day);

        if (passportDate.isBefore(minValidDate)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Passport expiry date must be at least 6 months from today'),
              backgroundColor: AppColors.seed,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
          );
          return;
        }
      }

      final passportNumber = _passportNumberController.text.trim();
      final email = _emailController.text.trim();
      final phone = _phoneController.text.trim();
      final midName = NameSanitizer.sanitize(_firstNameController.text);
      final surName = NameSanitizer.sanitize(_lastNameController.text);

      final request = CreateTravelerRequestEntities(
        type: apiType,
        reference: _referenceNotifier.value,
        midName: midName.isEmpty ? null : midName,
        surName: surName.isEmpty ? null : surName,
        email: email.isEmpty ? null : email,
        phone: phone.isEmpty ? null : phone,
        dateOfBirth: _dobNotifier.value,
        passportNumber: passportNumber.isEmpty ? null : passportNumber,
        passportExpireDate: _passportExpiryNotifier.value,
      );

      context.read<CreateTravelerBloc>().add(SubmitCreateTravelerEvent(requests: [request]));
    }
  }

  Future<void> _selectDate(BuildContext context, bool isDob) async {
    final now = DateTime.now();
    final sixMonthsFromNow = DateTime(now.year, now.month + 6, now.day);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isDob ? now : sixMonthsFromNow,
      firstDate: isDob ? DateTime(1900) : sixMonthsFromNow,
      lastDate: isDob ? now : DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(
            context,
          ).copyWith(colorScheme: Theme.of(context).colorScheme.copyWith(primary: Theme.of(context).colorScheme.primary)),
          child: child!,
        );
      },
    );
    if (picked != null) {
      if (isDob) {
        _dobNotifier.value = picked;
      } else {
        _passportExpiryNotifier.value = picked;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Add Traveler'),
      body: SafeArea(
        child: BlocConsumer<CreateTravelerBloc, CreateTravelerState>(
          listener: (context, state) {
            if (state is CreateTravelerSuccessState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Traveler added successfully!'),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
              );
              Navigator.pop(context, true);
            } else if (state is CreateTravelerFailureState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: AppColors.seed,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
              );
            }
          },
          builder: (context, state) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 32.h),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add a new traveler to your list',
                      style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade600),
                    ),
                    SizedBox(height: 24.h),

                    // Reference Type
                    Text(
                      'Reference Type',
                      style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.black87),
                    ),
                    SizedBox(height: 8.h),
                    ValueListenableBuilder<String>(
                      valueListenable: _referenceNotifier,
                      builder: (context, referenceValue, _) {
                        return Wrap(
                          spacing: 8.w,
                          children: _references.map((ref) {
                            final isSelected = referenceValue == ref;
                            return ChoiceChip(
                              label: Text(
                                ref,
                                style: TextStyle(fontSize: 12.sp, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
                              ),
                              selected: isSelected,
                              onSelected: (selected) {
                                if (selected) {
                                  _referenceNotifier.value = ref;
                                }
                              },
                              selectedColor: AppColors.seed,
                              labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black87),
                              backgroundColor: Colors.grey.shade50,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4.r),
                                side: BorderSide(color: isSelected ? AppColors.seed : Colors.grey.shade300),
                              ),
                              showCheckmark: false,
                            );
                          }).toList(),
                        );
                      },
                    ),
                    SizedBox(height: 16.h),

                    // Passenger Type
                    Text(
                      'Passenger Type',
                      style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.black87),
                    ),
                    SizedBox(height: 8.h),
                    ValueListenableBuilder<String?>(
                      valueListenable: _passengerTypeNotifier,
                      builder: (context, passengerTypeValue, _) {
                        return DropdownButtonFormField<String>(
                          value: passengerTypeValue,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          validator: (value) => value == null ? 'Required' : null,
                          hint: Text(
                            'Select type (Adult / Child)',
                            style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade400),
                          ),
                          items: _passengerTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
                          onChanged: (value) {
                            _passengerTypeNotifier.value = value;
                          },
                          decoration: InputDecoration(
                            contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.r),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.r),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.r),
                              borderSide: const BorderSide(color: AppColors.seed),
                            ),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 16.h),

                    // First Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TravelerTextField(
                            label: 'First Name',
                            hint: 'Enter first name',
                            controller: _firstNameController,
                            isRequired: true,
                            isNameField: true,
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: TravelerTextField(
                            label: 'Last Name',
                            hint: 'Enter last name',
                            controller: _lastNameController,
                            isRequired: true,
                            isNameField: true,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),

                    // Second Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TravelerTextField(
                            label: 'Email',
                            hint: 'Enter email',
                            controller: _emailController,
                            isRequired: true,
                            keyboardType: TextInputType.emailAddress,
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: TravelerTextField(
                            label: 'Phone Number',
                            hint: 'Enter phone',
                            controller: _phoneController,
                            isRequired: true,
                            keyboardType: TextInputType.phone,
                            maxLength: 11,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),

                    // Third Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ValueListenableBuilder<DateTime?>(
                            valueListenable: _dobNotifier,
                            builder: (context, dobValue, _) {
                              return TravelerDatePicker(
                                label: 'Date of Birth',
                                hint: 'DD/MM/YYYY',
                                selectedDate: dobValue,
                                isRequired: true,
                                onTap: () => _selectDate(context, true),
                              );
                            },
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: TravelerTextField(
                            label: 'Passport Number',
                            hint: 'Passport number',
                            controller: _passportNumberController,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),

                    // Fourth Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ValueListenableBuilder<DateTime?>(
                            valueListenable: _passportExpiryNotifier,
                            builder: (context, expiryValue, _) {
                              return TravelerDatePicker(
                                label: 'Passport Expiry Date',
                                hint: 'DD/MM/YYYY',
                                selectedDate: expiryValue,
                                onTap: () => _selectDate(context, false),
                              );
                            },
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: TravelerTextField(
                            label: 'Frequent Flyer Number',
                            hint: 'Frequent flyer number',
                            controller: _frequentFlyerNumberController,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),

                    // Fifth Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TravelerTextField(
                            label: 'Frequent Flyer Airline',
                            hint: 'Frequent flyer airline',
                            controller: _frequentFlyerAirlineController,
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(child: const SizedBox()), // Placeholder for alignment
                      ],
                    ),
                    SizedBox(height: 32.h),

                    // Button
                    SizedBox(
                      width: 200.w, // Match reference image size roughly
                      child: FilledButton.icon(
                        onPressed: state is CreateTravelerLoadingState ? null : _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.seed,
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                        ),
                        icon: state is CreateTravelerLoadingState
                            ? SizedBox(
                                width: 16.w,
                                height: 16.h,
                                child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : Icon(Icons.person_add_outlined, size: 20.sp, color: Colors.white),
                        label: Text(
                          state is CreateTravelerLoadingState ? 'Adding...' : 'Add Traveler',
                          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
