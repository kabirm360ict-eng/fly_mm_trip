import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:fly_mm_trip/app/routes/app_routes.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:fly_mm_trip/core/utilities/name_sanitizer.dart';
import 'package:fly_mm_trip/core/widgets/custom_app_bar.dart';

import '../../../flight/presentation/widgets/country_search_bottom_sheet.dart';
import '../../../flight/domain/entities/get_country_entities.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../domain/entities/get_city_response_entities.dart';
import '../bloc/visa_bloc.dart';
import '../widgets/city_search_bottom_sheet.dart';
import 'package:file_picker/file_picker.dart';

class PassengerDetailsPageArgs {
  final String? visaId;
  final String? countryName;
  final int adultsCount;
  final int childrenCount;
  final int infantsCount;

  PassengerDetailsPageArgs({this.visaId, this.countryName, this.adultsCount = 1, this.childrenCount = 0, this.infantsCount = 0});
}

class PassengerDetailsPage extends StatefulWidget {
  final PassengerDetailsPageArgs? args;

  const PassengerDetailsPage({super.key, this.args});

  @override
  State<PassengerDetailsPage> createState() => _PassengerDetailsPageState();
}

class _PassengerDetailsPageState extends State<PassengerDetailsPage> {
  final List<GlobalKey<VisaPassengerFormState>> _adultKeys = [];
  final List<GlobalKey<VisaPassengerFormState>> _childKeys = [];
  final List<GlobalKey<VisaPassengerFormState>> _infantKeys = [];

  int get adultsCount => widget.args?.adultsCount ?? 1;
  int get childrenCount => widget.args?.childrenCount ?? 0;
  int get infantsCount => widget.args?.infantsCount ?? 0;

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < adultsCount; i++) {
      _adultKeys.add(GlobalKey<VisaPassengerFormState>());
    }
    for (int i = 0; i < childrenCount; i++) {
      _childKeys.add(GlobalKey<VisaPassengerFormState>());
    }
    for (int i = 0; i < infantsCount; i++) {
      _infantKeys.add(GlobalKey<VisaPassengerFormState>());
    }
  }

  void _onSubmitApplication() {
    final allKeys = [..._adultKeys, ..._childKeys, ..._infantKeys];
    final List<Map<String, dynamic>> passengers = [];

    for (int i = 0; i < allKeys.length; i++) {
      final state = allKeys[i].currentState;
      if (state == null) continue;
      final error = state.validate();
      if (error != null) {
        state.expand();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: Colors.red.shade700,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          ),
        );
        return;
      }
      passengers.add(state.getData(i));
    }

    if (passengers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Please fill in passenger details."),
          backgroundColor: AppColors.seed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        ),
      );
      return;
    }

    final firstState = allKeys.first.currentState;
    final String countryName = firstState?.selectedCountry?.name?.toString() ?? 'Bangladesh';
    final String nationality = countryName.toLowerCase() == 'bangladesh' ? 'Bangladeshi' : countryName;
    final String residence = countryName;

    final String contactEmail = (firstState?.emailController.text ?? '').trim().toLowerCase();
    var contactNumber = (firstState?.phoneController.text ?? '').trim();
    if (contactNumber.length > 20) contactNumber = contactNumber.substring(0, 20);

    var whatsAppNumber = (firstState != null && firstState.whatsAppController.text.trim().isNotEmpty)
        ? firstState.whatsAppController.text.trim()
        : contactNumber;
    if (whatsAppNumber.length > 20) whatsAppNumber = whatsAppNumber.substring(0, 20);

    final Map<String, dynamic> body = {
      'visa_id': int.tryParse(widget.args?.visaId ?? '') ?? widget.args?.visaId ?? '',
      'traveler': passengers.length,
      'nationality': nationality,
      'residence': residence,
      'contact_email': contactEmail,
      'contact_number': contactNumber,
      'whatsapp_number': whatsAppNumber,
      'passengers': jsonEncode(passengers),
    };

    final Map<String, String> files = {};
    for (int i = 0; i < allKeys.length; i++) {
      final state = allKeys[i].currentState;
      if (state == null) continue;
      final passengerKey = i + 1;

      final passportPath = state.passportFile?.path;
      final nidPath = state.nidFile?.path;
      final birthCertPath = state.birthCertFile?.path;

      if (passportPath != null && passportPath.isNotEmpty) {
        files['passport-$passengerKey'] = passportPath;
      }
      if (nidPath != null && nidPath.isNotEmpty) {
        files['nid-$passengerKey'] = nidPath;
      }
      if (birthCertPath != null && birthCertPath.isNotEmpty) {
        files['birthCertificate-$passengerKey'] = birthCertPath;
      }
    }

    context.read<VisaBloc>().add(CreateVisaApplicationEvent(body: body, files: files));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: "Passenger Details"),
      body: BlocListener<VisaBloc, VisaState>(
        listener: (context, state) {
          if (state is CreateVisaApplicationSuccessState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.createVisaApplicationResponseEntities.message?.toString() ?? "Application submitted successfully!"),
                backgroundColor: Colors.green.shade700,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              ),
            );
            final invoiceId = state.createVisaApplicationResponseEntities.invoiceId;
            if (invoiceId != null) {
              Navigator.pushReplacementNamed(context, AppRoutes.invoiceDetailsScreen, arguments: invoiceId);
            } else {
              Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false);
            }
          } else if (state is CreateVisaApplicationFailureState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red.shade700,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              ),
            );
          }
        },
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < adultsCount; i++) ...[
                VisaPassengerForm(
                  key: _adultKeys[i],
                  title: "Passenger Adult ${i + 1}",
                  isAdult: true,
                  showContactDetails: i == 0,
                  passengerType: "Adult",
                ),
                SizedBox(height: 16.h),
              ],
              for (int i = 0; i < childrenCount; i++) ...[
                VisaPassengerForm(key: _childKeys[i], title: "Passenger Child ${i + 1}", isAdult: false, passengerType: "Child"),
                SizedBox(height: 16.h),
              ],
              for (int i = 0; i < infantsCount; i++) ...[
                VisaPassengerForm(key: _infantKeys[i], title: "Passenger Infant ${i + 1}", isAdult: false, passengerType: "Infant"),
                SizedBox(height: 16.h),
              ],
              SizedBox(height: 16.h),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h).copyWith(bottom: MediaQuery.of(context).padding.bottom + 16.h),
        child: SizedBox(
          width: double.infinity,
          height: 44.h,
          child: BlocBuilder<VisaBloc, VisaState>(
            builder: (context, state) {
              final isLoading = state is CreateVisaApplicationLoadingState;
              return ElevatedButton(
                onPressed: isLoading ? null : _onSubmitApplication,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.seed,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
                child: isLoading
                    ? SizedBox(
                        height: 20.h,
                        width: 20.w,
                        child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : Text(
                        "Submit Application",
                        style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class VisaPassengerForm extends StatefulWidget {
  final String title;
  final bool isAdult;
  final bool showContactDetails;
  final String passengerType;

  const VisaPassengerForm({super.key, required this.title, required this.isAdult, this.showContactDetails = false, this.passengerType = 'Adult'});

  @override
  State<VisaPassengerForm> createState() => VisaPassengerFormState();
}

class VisaPassengerFormState extends State<VisaPassengerForm> {
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController passportNumberController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController whatsAppController = TextEditingController();

  final ExpansibleController expansionTileController = ExpansibleController();
  final ValueNotifier<DateTime?> dobDateNotifier = ValueNotifier<DateTime?>(null);
  final ValueNotifier<DateTime?> passportExpiryDateNotifier = ValueNotifier<DateTime?>(null);
  late final ValueNotifier<String?> selectedTitleNotifier;
  final ValueNotifier<GetCountryDataEntities?> selectedCountryNotifier = ValueNotifier<GetCountryDataEntities?>(null);
  final ValueNotifier<GetCityResponseDataEntities?> selectedCityNotifier = ValueNotifier<GetCityResponseDataEntities?>(null);
  final ValueNotifier<String> selectedPassportTypeNotifier = ValueNotifier<String>("Ordinary");
  final ValueNotifier<PlatformFile?> passportFileNotifier = ValueNotifier<PlatformFile?>(null);
  final ValueNotifier<PlatformFile?> nidFileNotifier = ValueNotifier<PlatformFile?>(null);
  final ValueNotifier<PlatformFile?> birthCertFileNotifier = ValueNotifier<PlatformFile?>(null);

  GetCountryDataEntities? get selectedCountry => selectedCountryNotifier.value;
  GetCityResponseDataEntities? get selectedCity => selectedCityNotifier.value;
  DateTime? get dobDate => dobDateNotifier.value;
  DateTime? get passportExpiryDate => passportExpiryDateNotifier.value;
  String? get selectedTitle => selectedTitleNotifier.value;
  String get selectedPassportType => selectedPassportTypeNotifier.value;
  PlatformFile? get passportFile => passportFileNotifier.value;
  PlatformFile? get nidFile => nidFileNotifier.value;
  PlatformFile? get birthCertFile => birthCertFileNotifier.value;

  @override
  void initState() {
    super.initState();
    selectedTitleNotifier = ValueNotifier<String?>(widget.isAdult ? 'MR' : 'MASTER');
    _prefillContactFromProfile();
  }

  String _cleanProfileValue(dynamic val) {
    if (val == null) return '';
    final s = val.toString().trim();
    final lower = s.toLowerCase();
    return (lower == 'null' || lower == 'undefined' || lower == '--') ? '' : s;
  }

  void _applyProfileContact(ProfileSuccessState state) {
    final data = state.profileEntities.data;
    if (data == null) return;

    final profileEmail = _cleanProfileValue(data.email);
    final profilePhone = _cleanProfileValue(data.phoneNumber);

    if (emailController.text.trim().isEmpty && profileEmail.isNotEmpty) {
      emailController.text = profileEmail;
    }
    if (phoneController.text.trim().isEmpty && profilePhone.isNotEmpty) {
      phoneController.text = profilePhone;
    }
  }

  void _prefillContactFromProfile() {
    final profileBloc = context.read<ProfileBloc>();
    final profileState = profileBloc.state;
    if (profileState is ProfileSuccessState) {
      _applyProfileContact(profileState);
    } else if (profileState is! ProfileLoadingState) {
      profileBloc.add(GetProfileEvent());
    }
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    addressController.dispose();
    passportNumberController.dispose();
    emailController.dispose();
    phoneController.dispose();
    whatsAppController.dispose();

    selectedTitleNotifier.dispose();
    selectedCountryNotifier.dispose();
    selectedCityNotifier.dispose();
    dobDateNotifier.dispose();
    passportExpiryDateNotifier.dispose();
    selectedPassportTypeNotifier.dispose();
    passportFileNotifier.dispose();
    nidFileNotifier.dispose();
    birthCertFileNotifier.dispose();
    super.dispose();
  }

  void expand() {
    if (!expansionTileController.isExpanded) {
      expansionTileController.expand();
    }
  }

  String? validate() {
    if (firstNameController.text.trim().isEmpty) {
      return "Please enter first name for ${widget.title}";
    }
    if (lastNameController.text.trim().isEmpty) {
      return "Please enter last name for ${widget.title}";
    }
    if (dobDateNotifier.value == null) {
      return "Please select date of birth for ${widget.title}";
    }
    if (selectedCountryNotifier.value == null) {
      return "Please select country for ${widget.title}";
    }
    if (selectedCityNotifier.value == null) {
      return "Please select city for ${widget.title}";
    }
    if (addressController.text.trim().isEmpty) {
      return "Please enter address for ${widget.title}";
    }
    if (passportNumberController.text.trim().isEmpty) {
      return "Please enter passport number for ${widget.title}";
    }
    if (passportExpiryDateNotifier.value == null) {
      return "Please select passport expiry date for ${widget.title}";
    }
    final expiry = passportExpiryDateNotifier.value!;
    final passportDate = DateTime(expiry.year, expiry.month, expiry.day);
    final sixMonthsFromNow = DateTime(DateTime.now().year, DateTime.now().month + 6, DateTime.now().day);
    if (passportDate.isBefore(sixMonthsFromNow)) {
      return "Passport expiry date must be at least 6 months from today for ${widget.title}";
    }
    if (passportFileNotifier.value == null) {
      return "Please upload passport for ${widget.title}";
    }
    if (widget.isAdult && nidFileNotifier.value == null && birthCertFileNotifier.value == null) {
      return "Please upload NID or Birth Certificate for ${widget.title}";
    }
    if (!widget.isAdult && birthCertFileNotifier.value == null) {
      return "Please upload birth certificate for ${widget.title}";
    }
    if (widget.showContactDetails) {
      if (emailController.text.trim().isEmpty) {
        return "Please enter contact email";
      }
      if (phoneController.text.trim().isEmpty) {
        return "Please enter contact phone number";
      }
    }
    return null;
  }

  Map<String, dynamic> getData(int index) {
    String typeCode = 'ADT';
    if (widget.passengerType.toLowerCase().contains('child')) {
      if (dobDateNotifier.value != null) {
        final dob = dobDateNotifier.value!;
        final now = DateTime.now();
        var age = now.year - dob.year;
        if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
          age--;
        }
        if (age >= 2 && age <= 11) {
          typeCode = 'C${age.toString().padLeft(2, '0')}';
        } else {
          typeCode = 'C11';
        }
      } else {
        typeCode = 'C11';
      }
    } else if (widget.passengerType.toLowerCase().contains('infant')) {
      typeCode = 'INF';
    }

    final int? countryId = int.tryParse(selectedCountry?.id?.toString() ?? '');
    final String? cityName = selectedCity?.name?.toString();
    final String address = addressController.text.trim();

    final Map<String, dynamic> data = {
      'key': index + 1,
      'type': typeCode,
      'title': selectedTitleNotifier.value ?? (widget.isAdult ? 'MR' : 'MASTER'),
      'first_name': NameSanitizer.sanitize(firstNameController.text),
      'last_name': NameSanitizer.sanitize(lastNameController.text),
      'date_of_birth': dobDateNotifier.value != null ? DateFormat('yyyy-MM-dd').format(dobDateNotifier.value!) : '',
      'passport_number': passportNumberController.text.trim(),
      'passport_expiry_date': passportExpiryDateNotifier.value != null ? DateFormat('yyyy-MM-dd').format(passportExpiryDateNotifier.value!) : '',
    };

    if (cityName != null && cityName.isNotEmpty) {
      data['city'] = cityName;
    }
    if (countryId != null) {
      data['country_id'] = countryId;
    }
    if (address.isNotEmpty) {
      data['address'] = address;
    }
    if (selectedPassportType.isNotEmpty) {
      data['passport_type'] = selectedPassportType;
    }

    return data;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          controller: expansionTileController,
          initiallyExpanded: true,
          tilePadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
          title: Text(
            widget.title,
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          children: [
            Padding(
              padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 20.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(color: Colors.grey.shade100, height: 1),
                  SizedBox(height: 16.h),
                  _buildTitleToggles(),
                  SizedBox(height: 16.h),
                  Row(
                    children: [
                      Expanded(child: _buildTextField("First Name *", "First name", controller: firstNameController)),
                      SizedBox(width: 12.w),
                      Expanded(child: _buildTextField("Last Name *", "Last name", controller: lastNameController)),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  Row(
                    children: [
                      Expanded(child: _buildDateField("Date of Birth *", "dd/mm/yyyy", dateNotifier: dobDateNotifier, isDob: true)),
                      SizedBox(width: 12.w),
                      Expanded(child: _buildCountrySelectField()),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  Row(
                    children: [
                      Expanded(child: _buildCitySelectField()),
                      SizedBox(width: 12.w),
                      Expanded(child: _buildTextField("Address *", "Address", controller: addressController)),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  Row(
                    children: [
                      Expanded(child: _buildTextField("Passport Number *", "Passport number", controller: passportNumberController)),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: _buildDateField("Passport Expiry Date *", "dd/mm/yyyy", dateNotifier: passportExpiryDateNotifier, isDob: false),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  _buildPassportTypeSelectField(),
                  SizedBox(height: 16.h),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth > 520) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildFilePickerField("passport*", passportFileNotifier)),
                            SizedBox(width: 10.w),
                            Expanded(child: _buildFilePickerField("NID*", nidFileNotifier)),
                            SizedBox(width: 10.w),
                            Expanded(child: _buildFilePickerField("birthCertificate*", birthCertFileNotifier)),
                          ],
                        );
                      } else {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: _buildFilePickerField("passport*", passportFileNotifier)),
                                SizedBox(width: 12.w),
                                Expanded(child: _buildFilePickerField("NID*", nidFileNotifier)),
                              ],
                            ),
                            SizedBox(height: 16.h),
                            _buildFilePickerField("birthCertificate*", birthCertFileNotifier),
                          ],
                        );
                      }
                    },
                  ),

                  if (widget.showContactDetails) _buildContactDetails(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleToggles() {
    final titles = widget.isAdult ? ['MR', 'MS', 'MRS'] : ['MASTER', 'MISS'];
    return ValueListenableBuilder<String?>(
      valueListenable: selectedTitleNotifier,
      builder: (context, selectedTitle, _) {
        return Row(
          children: titles.map((title) {
            final isSelected = title == selectedTitle;
            return GestureDetector(
              onTap: () => selectedTitleNotifier.value = title,
              child: Container(
                margin: EdgeInsets.only(right: 8.w),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.seed : Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(6.r),
                  border: Border.all(color: isSelected ? AppColors.seed : Colors.grey.shade300),
                ),
                child: Text(
                  title,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    fontSize: 13.sp,
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildCountrySelectField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: "Country",
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w500, color: Colors.black87),
            children: [
              TextSpan(
                text: " *",
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w500, color: Colors.red),
              ),
            ],
          ),
        ),
        SizedBox(height: 6.h),
        ValueListenableBuilder<GetCountryDataEntities?>(
          valueListenable: selectedCountryNotifier,
          builder: (context, selectedCountry, _) {
            return GestureDetector(
              onTap: () {
                CountrySearchBottomSheet.show(
                  context,
                  title: "Select Country",
                  onSelected: (country) {
                    selectedCountryNotifier.value = country;
                    selectedCityNotifier.value = null;
                  },
                );
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        selectedCountry?.name ?? "Select country",
                        style: TextStyle(fontSize: 13.sp, color: selectedCountry == null ? Colors.grey.shade400 : Colors.black87),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(Icons.keyboard_arrow_down, size: 16.sp, color: Colors.black87),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildCitySelectField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: "City",
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w500, color: Colors.black87),
            children: [
              TextSpan(
                text: " *",
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w500, color: Colors.red),
              ),
            ],
          ),
        ),
        SizedBox(height: 6.h),
        ValueListenableBuilder<GetCityResponseDataEntities?>(
          valueListenable: selectedCityNotifier,
          builder: (context, selectedCity, _) {
            return GestureDetector(
              onTap: () {
                CitySearchBottomSheet.show(
                  context,
                  title: "Select City",
                  countryId: selectedCountryNotifier.value?.id?.toString(),
                  onSelected: (city) {
                    selectedCityNotifier.value = city;
                  },
                );
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        selectedCity?.name?.toString() ?? "Select city",
                        style: TextStyle(fontSize: 13.sp, color: selectedCity == null ? Colors.grey.shade400 : Colors.black87),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(Icons.keyboard_arrow_down, size: 16.sp, color: Colors.black87),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildContactDetails() {
    return BlocListener<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state is ProfileSuccessState) {
          _applyProfileContact(state);
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 24.h),
          Divider(color: Colors.grey.shade200, height: 1),
          SizedBox(height: 20.h),
          Text(
            "Contact Details",
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          SizedBox(height: 6.h),
          Row(
            children: [
              Icon(Icons.info_outline, size: 14.sp, color: Colors.grey.shade600),
              SizedBox(width: 4.w),
              Text(
                "Receive booking confirmation & updates",
                style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: _buildTextField("Contact Email *", "Email address", controller: emailController, type: TextInputType.emailAddress),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _buildTextField("Contact Number *", "Phone number", controller: phoneController, type: TextInputType.phone),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          _buildTextField("Whatsapp number (optional)", "Whatsapp number", controller: whatsAppController, type: TextInputType.phone),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, String hint, {TextEditingController? controller, TextInputType? type}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label.replaceAll(' *', ''),
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w500, color: Colors.black87),
            children: [
              if (label.contains('*'))
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: Colors.red.shade700),
                ),
            ],
          ),
        ),
        SizedBox(height: 6.h),
        TextFormField(
          controller: controller,
          keyboardType: type,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(fontSize: 13.sp, color: Colors.grey.shade400),
            contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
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
              borderSide: BorderSide(color: AppColors.seed),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateField(String label, String hint, {required ValueNotifier<DateTime?> dateNotifier, bool isDob = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label.replaceAll(' *', ''),
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w500, color: Colors.black87),
            children: [
              if (label.contains('*'))
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: Colors.red.shade700),
                ),
            ],
          ),
        ),
        SizedBox(height: 6.h),
        ValueListenableBuilder<DateTime?>(
          valueListenable: dateNotifier,
          builder: (context, selectedDate, _) {
            return InkWell(
              onTap: () async {
                final now = DateTime.now();
                final DateTime firstDate;
                final DateTime lastDate;
                final DateTime initialDate;

                if (isDob) {
                  firstDate = widget.isAdult ? DateTime(now.year - 120) : DateTime(now.year - 18);
                  lastDate = now;
                  initialDate = selectedDate ?? (widget.isAdult ? DateTime(now.year - 20) : DateTime(now.year - 5));
                } else {
                  final sixMonthsFromNow = DateTime(now.year, now.month + 6, now.day);
                  firstDate = sixMonthsFromNow;
                  lastDate = DateTime(now.year + 30);
                  initialDate = selectedDate ?? DateTime(now.year + 5);
                }

                final validInitialDate = initialDate.isBefore(firstDate)
                    ? firstDate
                    : initialDate.isAfter(lastDate)
                    ? lastDate
                    : initialDate;

                final picked = await showDatePicker(context: context, initialDate: validInitialDate, firstDate: firstDate, lastDate: lastDate);
                if (picked != null) {
                  dateNotifier.value = picked;
                }
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      selectedDate != null ? DateFormat('dd/MM/yyyy').format(selectedDate) : hint,
                      style: TextStyle(fontSize: 13.sp, color: selectedDate != null ? Colors.black87 : Colors.grey.shade400),
                    ),
                    Icon(Icons.calendar_today_outlined, size: 16.sp, color: Colors.black87),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildPassportTypeSelectField() {
    final types = ["Ordinary", "Diplomatic", "Official"];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: "Passport Type",
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w500, color: Colors.black87),
            children: [
              TextSpan(
                text: ' *',
                style: TextStyle(color: Colors.red.shade700),
              ),
            ],
          ),
        ),
        SizedBox(height: 6.h),
        ValueListenableBuilder<String>(
          valueListenable: selectedPassportTypeNotifier,
          builder: (context, selectedPassportType, _) {
            return PopupMenuButton<String>(
              initialValue: selectedPassportType,
              onSelected: (value) {
                selectedPassportTypeNotifier.value = value;
              },
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              color: Colors.white,
              elevation: 4,
              shadowColor: Colors.black.withValues(alpha: 0.1),
              offset: Offset(0, 48.h),
              itemBuilder: (context) {
                return types.map((type) {
                  final isSelected = type == selectedPassportType;
                  return PopupMenuItem<String>(
                    value: type,
                    height: 40.h,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          type,
                          style: TextStyle(fontSize: 14.sp, fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal, color: Colors.black87),
                        ),
                        if (isSelected) ...[SizedBox(width: 16.w), Icon(Icons.check, size: 18.sp, color: Colors.black87)],
                      ],
                    ),
                  );
                }).toList();
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      selectedPassportType,
                      style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade800),
                    ),
                    Icon(Icons.keyboard_arrow_down, size: 18.sp, color: Colors.black87),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFilePickerField(String label, ValueNotifier<PlatformFile?> fileNotifier) {
    final cleanLabel = label.replaceAll(' *', '').replaceAll('*', '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: cleanLabel,
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w500, color: Colors.black87),
            children: [
              if (label.contains('*'))
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.w500),
                ),
            ],
          ),
        ),
        SizedBox(height: 6.h),
        ValueListenableBuilder<PlatformFile?>(
          valueListenable: fileNotifier,
          builder: (context, file, _) {
            return InkWell(
              onTap: () => _pickDocument(fileNotifier),
              borderRadius: BorderRadius.circular(8.r),
              child: InputDecorator(
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFEFEF),
                        borderRadius: BorderRadius.circular(4.r),
                        border: Border.all(color: Colors.grey.shade400, width: 0.8),
                      ),
                      child: Text(
                        "Choose File",
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        file != null ? file.name : "No file chosen",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: file != null ? Colors.black87 : Colors.grey.shade500,
                          fontWeight: file != null ? FontWeight.w500 : FontWeight.normal,
                        ),
                      ),
                    ),
                    if (file != null)
                      GestureDetector(
                        onTap: () => fileNotifier.value = null,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
                          child: Icon(Icons.close_rounded, size: 16.sp, color: Colors.grey.shade600),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Future<void> _pickDocument(ValueNotifier<PlatformFile?> fileNotifier) async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'pdf'],
      );
      if (result != null && result.files.isNotEmpty) {
        fileNotifier.value = result.files.first;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to pick file: $e"),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          ),
        );
      }
    }
  }
}
