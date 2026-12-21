import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/entities/get_travelers_entities.dart';
import '../../domain/entities/update_traveler_request_entities.dart';
import '../bloc/update_traveler/update_traveler_bloc.dart';
import '../bloc/update_traveler/update_traveler_event.dart';
import '../bloc/update_traveler/update_traveler_state.dart';
import '../../../../core/utilities/name_sanitizer.dart';
import '../widgets/traveler_text_field.dart';
import '../widgets/traveler_date_picker.dart';

class UpdateTravelerPage extends StatefulWidget {
  final GetTravelersDataEntities traveler;
  const UpdateTravelerPage({super.key, required this.traveler});

  @override
  State<UpdateTravelerPage> createState() => _UpdateTravelerPageState();
}

class _UpdateTravelerPageState extends State<UpdateTravelerPage> {
  final _formKey = GlobalKey<FormState>();

  late final ValueNotifier<String> _referenceNotifier;
  late final ValueNotifier<String?> _passengerTypeNotifier;
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final ValueNotifier<DateTime?> _dobNotifier;
  late final TextEditingController _passportNumberController;
  late final ValueNotifier<DateTime?> _passportExpiryNotifier;
  late final TextEditingController _frequentFlyerNumberController;
  late final TextEditingController _frequentFlyerAirlineController;
  final List<String> _references = ['MISS', 'MASTER', 'MS', 'MR', 'MRS'];
  final List<String> _passengerTypes = ['Adult (12+ Yrs)', 'Child (2-11 Yrs)', 'Infant (0-2 Yrs)'];

  @override
  void initState() {
    super.initState();
    final traveler = widget.traveler;

    String initialReference = traveler.reference?.toString() ?? 'MR';
    if (!_references.contains(initialReference)) {
      initialReference = 'MR';
    }
    _referenceNotifier = ValueNotifier(initialReference);

    String? initialPassengerType;
    final type = traveler.type?.toString();
    if (type == 'ADT') {
      initialPassengerType = 'Adult (12+ Yrs)';
    } else if (type == 'INF') {
      initialPassengerType = 'Infant (0-2 Yrs)';
    } else if (type != null && type.startsWith('C')) {
      initialPassengerType = 'Child (2-11 Yrs)';
    }
    _passengerTypeNotifier = ValueNotifier(initialPassengerType);
    _firstNameController = TextEditingController(text: NameSanitizer.sanitize(traveler.midName?.toString()));
    _lastNameController = TextEditingController(text: NameSanitizer.sanitize(traveler.surName?.toString()));
    _emailController = TextEditingController(text: traveler.email?.toString() ?? '');
    _phoneController = TextEditingController(text: traveler.phone?.toString() ?? '');
    _dobNotifier = ValueNotifier(traveler.dateOfBirth);
    _passportNumberController = TextEditingController(text: traveler.passportNumber?.toString() ?? '');
    _passportExpiryNotifier = ValueNotifier(traveler.passportExpireDate);
    _frequentFlyerNumberController = TextEditingController(text: traveler.frequentFlyerNumber?.toString() ?? '');
    _frequentFlyerAirlineController = TextEditingController(text: traveler.frequentFlyerAirline?.toString() ?? '');
  }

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
      final ffNumber = _frequentFlyerNumberController.text.trim();
      final ffAirline = _frequentFlyerAirlineController.text.trim();

      final request = UpdateTravelerRequestEntities(
        reference: _referenceNotifier.value,
        midName: midName.isEmpty ? null : midName,
        surName: surName.isEmpty ? null : surName,
        email: email.isEmpty ? null : email,
        phone: phone.isEmpty ? null : phone,
        status: widget.traveler.status,
        dateOfBirth: _dobNotifier.value,
        passportNumber: passportNumber.isEmpty ? null : passportNumber,
        passportExpireDate: _passportExpiryNotifier.value,
        frequentFlyerNumber: ffNumber.isEmpty ? null : ffNumber,
        frequentFlyerAirline: ffAirline.isEmpty ? null : ffAirline,
      );

      final travelerId = widget.traveler.id;
      if (travelerId != null) {
        context.read<UpdateTravelerBloc>().add(SubmitUpdateTravelerEvent(id: int.parse(travelerId.toString()), request: request));
      }
    }
  }

  Future<void> _selectDate(BuildContext context, bool isDob) async {
    final now = DateTime.now();
    final sixMonthsFromNow = DateTime(now.year, now.month + 6, now.day);

    final currentDob = _dobNotifier.value;
    final currentPassportExpiry = _passportExpiryNotifier.value;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isDob
          ? (currentDob ?? now)
          : (currentPassportExpiry != null && currentPassportExpiry.isAfter(sixMonthsFromNow) ? currentPassportExpiry : sixMonthsFromNow),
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
      appBar: const CustomAppBar(title: 'Update Traveler'),
      body: SafeArea(
        child: BlocConsumer<UpdateTravelerBloc, UpdateTravelerState>(
          listener: (context, state) {
            if (state is UpdateTravelerSuccessState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Traveler updated successfully!'),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
              );
              Navigator.pop(context, true);
            } else if (state is UpdateTravelerFailureState) {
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
                      'Update traveler details',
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
                          // ignore: deprecated_member_use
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
                          child: TravelerTextField(label: 'Passport Number', hint: 'Passport number', controller: _passportNumberController),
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
                        onPressed: state is UpdateTravelerLoadingState ? null : _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.seed,
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                        ),
                        icon: state is UpdateTravelerLoadingState
                            ? SizedBox(
                                width: 16.w,
                                height: 16.h,
                                child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : HugeIcon(icon: HugeIcons.strokeRoundedEdit02, size: 20.sp, color: Colors.white),
                        label: Text(
                          state is UpdateTravelerLoadingState ? 'Updating...' : 'Update Traveler',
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
