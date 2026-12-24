// ignore_for_file: deprecated_member_use
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../../core/constant/app_sizes.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../traveler/data/models/create_traveler_request_model.dart';
import '../../../traveler/data/models/traveler_model.dart';
import '../../domain/entities/get_country_entities.dart';
import '../../../../core/utilities/name_sanitizer.dart';
import '../bloc/get_country/get_country_bloc.dart';
import '../bloc/get_country/get_country_state.dart';
import 'country_search_bottom_sheet.dart';

class TravelerForm extends StatefulWidget {
  final String type; // 'ADT', 'CHD', 'INF'
  final int index;
  final CreateTravelerRequestModel? prefillData;
  final bool isDomestic;
  final int? exactAge;

  const TravelerForm({super.key, required this.type, required this.index, this.prefillData, required this.isDomestic, this.exactAge});

  @override
  State<TravelerForm> createState() => TravelerFormState();
}

class TravelerFormState extends State<TravelerForm> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _passportCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _contactNumberCtrl = TextEditingController();
  final _contactEmailCtrl = TextEditingController();
  final _ffAirlineCtrl = TextEditingController();
  final _ffNumberCtrl = TextEditingController();

  final ValueNotifier<TravelerTitle?> _selectedTitle = ValueNotifier<TravelerTitle?>(null);
  final ValueNotifier<String?> _passportCopyPath = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _visaCopyPath = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _selectedGender = ValueNotifier<String?>(null);

  final ValueNotifier<GetCountryDataEntities?> _selectedNationality = ValueNotifier<GetCountryDataEntities?>(
    const GetCountryDataEntities(id: 18, name: 'BANGLADESH', iso: 'BD', iso3: 'BGD', phoneCode: 880),
  );
  final ValueNotifier<GetCountryDataEntities?> _selectedIssuingCountry = ValueNotifier<GetCountryDataEntities?>(null);

  GetCountryDataEntities? get selectedNationality => _selectedNationality.value;
  GetCountryDataEntities? get selectedIssuingCountry => _selectedIssuingCountry.value;

  final ValueNotifier<String?> _nationalityError = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _issuingCountryError = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _genderError = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _passportCopyError = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _visaCopyError = ValueNotifier<String?>(null);

  final ValueNotifier<String?> _passportRemoteUrl = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _visaRemoteUrl = ValueNotifier<String?>(null);
  final ValueNotifier<bool> _saveTraveler = ValueNotifier<bool>(false);

  final _picker = ImagePicker();

  bool get isAdult => widget.type == 'ADT';
  bool get shouldSaveTraveler => _saveTraveler.value;

  List<TravelerTitle> get _titles => isAdult ? [TravelerTitle.mr, TravelerTitle.ms, TravelerTitle.mrs] : [TravelerTitle.mstr, TravelerTitle.miss];

  bool get _isChildType {
    final upper = widget.type.toUpperCase().trim();
    return upper == 'CHD' || ['C02', 'C03', 'C04', 'C05', 'C06', 'C07', 'C08', 'C09', 'C10', 'C11'].contains(upper);
  }

  DateTime get _dobFirstDate {
    final now = DateTime.now();
    if (widget.type == 'ADT') {
      return DateTime(now.year - 150, now.month, now.day);
    } else if (_isChildType) {
      if (widget.exactAge != null) {
        return DateTime(now.year - widget.exactAge! - 1, now.month, now.day + 1);
      }
      return DateTime(now.year - 12, now.month, now.day + 1); // Almost 12
    } else {
      return DateTime(now.year - 2, now.month, now.day + 1); // Almost 2
    }
  }

  DateTime get _dobLastDate {
    final now = DateTime.now();
    if (widget.type == 'ADT') {
      return DateTime(now.year - 12, now.month, now.day);
    } else if (_isChildType) {
      if (widget.exactAge != null) {
        return DateTime(now.year - widget.exactAge!, now.month, now.day);
      }
      return DateTime(now.year - 2, now.month, now.day); // Exactly 2
    } else {
      return now;
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.prefillData != null) prefill(widget.prefillData!);
  }

  @override
  void didUpdateWidget(covariant TravelerForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.type != widget.type) {
      final currentTitle = _selectedTitle.value;
      final isValid = _titles.contains(currentTitle);
      if (!isValid) {
        _selectedTitle.value = _titles.first;
      }
    }
  }

  void prefill(CreateTravelerRequestModel data) {
    if (!mounted) return;
    setState(() {
      _firstNameCtrl.text = NameSanitizer.sanitize(data.midName?.toString());
      _lastNameCtrl.text = NameSanitizer.sanitize(data.surName?.toString());

      _dobCtrl.text = data.dateOfBirth != null ? DateFormat('dd/MM/yyyy').format(data.dateOfBirth!) : '';
      _passportCtrl.text = data.passportNumber?.toString() ?? '';
      _expiryCtrl.text = data.passportExpireDate != null ? DateFormat('dd/MM/yyyy').format(data.passportExpireDate!) : '';

      _contactNumberCtrl.text = data.phone?.toString() ?? '';
      _contactEmailCtrl.text = data.email?.toString() ?? '';

      _ffAirlineCtrl.text = ''; // Not supported
      _ffNumberCtrl.text = ''; // Not supported

      // No visaFilePath in CreateTravelerRequestModel
      // No passportFilePath in CreateTravelerRequestModel

      final titleStr = data.reference?.toString();
      if (titleStr != null && titleStr.isNotEmpty) {
        final mapped = _mapTitle(titleStr);
        if (mapped != null && _titles.contains(mapped)) {
          _selectedTitle.value = mapped;
        }
      }

      final genderStr = data.gender?.toString();
      if (genderStr != null && genderStr.isNotEmpty) {
        _selectedGender.value = _mapGender(genderStr);
      }

      final nationalityId = _toInt(data.country);
      if (nationalityId != null) {
        final state = context.read<GetCountryBloc>().state;
        if (state is GetCountrySuccessState) {
          final countries = state.getCountryResponse.data ?? [];
          try {
            _selectedNationality.value = countries.firstWhere((c) => c.id == nationalityId);
            _selectedIssuingCountry.value = _selectedNationality.value;
          } catch (_) {
            _selectedNationality.value = null;
            _selectedIssuingCountry.value = null;
          }
        }
      }
    });
  }

  TravelerTitle? _mapTitle(String value) {
    debugPrint('🔥 _mapTitle received: $value');
    final v = value.toLowerCase().replaceAll('.', '').trim();

    if (v == 'mr' || v == '1' || v == 'mr ') return TravelerTitle.mr;
    if (v == 'ms' || v == '2' || v == 'ms ') return TravelerTitle.ms;
    if (v == 'mrs' || v == '3' || v == 'mrs ') return TravelerTitle.mrs;
    if (v == 'master' || v == 'mstr' || v == '4') return TravelerTitle.mstr;
    if (v == 'miss' || v == '5') return TravelerTitle.miss;

    for (final title in TravelerTitle.values) {
      if (title.label.toLowerCase() == v) {
        return title;
      }
    }

    debugPrint('🔥 _mapTitle failed to map: $value');
    return null;
  }

  String? _mapGender(String value) {
    final v = value.toLowerCase().trim();

    if (v == 'male') return 'Male';
    if (v == 'female') return 'Female';

    return null;
  }

  int? _toInt(dynamic value) {
    if (value == null) return null;

    if (value is int) return value;
    if (value is num) return value.toInt();

    if (value is String) {
      return int.tryParse(value);
    }

    return int.tryParse(value.toString());
  }

  bool validate() {
    final isFormValid = _formKey.currentState?.validate() ?? false;

    final isGenderValid = _selectedGender.value != null;
    _genderError.value = isGenderValid ? null : 'Please select gender';

    bool isNationalityValid = true;
    bool isPassportCopyValid = true;

    if (!widget.isDomestic) {
      isNationalityValid = _selectedNationality.value != null;
      _nationalityError.value = isNationalityValid ? null : 'Please select nationality';

      _issuingCountryError.value = null;

      isPassportCopyValid = _passportCopyPath.value != null || _passportRemoteUrl.value != null;
      _passportCopyError.value = isPassportCopyValid ? null : 'Please upload passport copy';

      _visaCopyError.value = null;
    }

    return isFormValid && isGenderValid && isNationalityValid && isPassportCopyValid;
  }

  DateTime? _parseDate(String value) {
    try {
      final parts = value.split('/');
      if (parts.length != 3) return null;
      final day = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final year = int.parse(parts[2]);
      return DateTime(year, month, day);
    } catch (_) {
      return null;
    }
  }

  String? _validateDob(String? value) {
    if (value == null || value.trim().isEmpty) return 'Select date of birth';
    final dob = _parseDate(value);
    if (dob == null) return 'Invalid date format';

    final today = DateTime.now();
    final age = today.year - dob.year;

    if (widget.type == 'ADT') {
      if (age < 12) return 'Adult must be 12 years or older';
    } else if (_isChildType) {
      if (widget.exactAge != null) {
        final childMinCutoff = DateTime(today.year - widget.exactAge! - 1, today.month, today.day + 1);
        final childMaxCutoff = DateTime(today.year - widget.exactAge!, today.month, today.day);
        if (dob.isBefore(childMinCutoff) || dob.isAfter(childMaxCutoff)) {
          return 'Child must be exactly ${widget.exactAge} years old.';
        }
      } else {
        final childMinCutoff = DateTime(today.year - 12, today.month, today.day + 1);
        final childMaxCutoff = DateTime(today.year - 2, today.month, today.day);
        if (dob.isBefore(childMinCutoff) || dob.isAfter(childMaxCutoff)) {
          return 'Children must be between 2 and 11 years old.';
        }
      }
    } else if (widget.type == 'INF') {
      if (age >= 2) return 'Infant must be under 2 years';
      final infantCutoff = DateTime(today.year - 2, today.month, today.day);
      if (dob.isBefore(infantCutoff) || dob.isAfter(today)) {
        return 'Infants must be under 2 years old.';
      }
    }
    return null;
  }

  String? _validatePassportExpiry(String? value) {
    if (value == null || value.trim().isEmpty) return null; // optional
    final expiry = _parseDate(value);
    if (expiry == null) return 'Invalid date format';

    final today = DateTime.now();
    final minExpiryDate = DateTime(today.year, today.month + 6, today.day);
    if (expiry.isBefore(minExpiryDate)) {
      return 'At least 6 months validity required.';
    }
    return null;
  }

  Future<void> _pickImageSimple(bool isPassport) async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    if (isPassport) {
      _passportCopyPath.value = picked.path;
      _passportRemoteUrl.value = null;
      _passportCopyError.value = null;
    } else {
      _visaCopyPath.value = picked.path;
      _visaRemoteUrl.value = null;
      _visaCopyError.value = null;
    }
  }

  String _mapApiType() {
    if (widget.type.startsWith('C') && widget.type.length == 3 && int.tryParse(widget.type.substring(1)) != null) {
      return widget.type;
    }

    switch (widget.type) {
      case 'ADT':
        return 'ADT';
      case 'INF':
        return 'INF';
      default:
        if (_isChildType) {
          final dob = _parseDate(_dobCtrl.text);
          if (dob == null) return 'C02';
          final age = DateTime.now().year - dob.year;
          final clampedAge = age.clamp(2, 11);
          return 'C${clampedAge.toString().padLeft(2, '0')}';
        }
        return widget.type;
    }
  }

  String _formatDateForApi(String ddmmyyyy) {
    if (ddmmyyyy.isEmpty) return '';
    final parts = ddmmyyyy.split('/');
    if (parts.length != 3) return ddmmyyyy;
    return '${parts[2]}-${parts[1]}-${parts[0]}'; // DD/MM/YYYY → YYYY-MM-DD
  }

  Map<String, dynamic> getRequestBody() {
    final int nationalityId = widget.isDomestic ? 18 : (_selectedNationality.value?.id ?? 18);
    final int issuingCountryId = widget.isDomestic ? 18 : (_selectedIssuingCountry.value?.id ?? nationalityId);

    final body = <String, dynamic>{
      'reference': _selectedTitle.value?.label,
      'first_name': NameSanitizer.sanitize(_firstNameCtrl.text),
      'last_name': NameSanitizer.sanitize(_lastNameCtrl.text),
      'type': _mapApiType(),
      'gender': _selectedGender.value,
      'date_of_birth': _formatDateForApi(_dobCtrl.text.trim()),
      'issuing_country': issuingCountryId,
      'nationality': nationalityId,
    };

    if (_passportCtrl.text.trim().isNotEmpty) {
      body['passport_number'] = _passportCtrl.text.trim();
    }
    if (_expiryCtrl.text.trim().isNotEmpty) {
      body['passport_expiry_date'] = _formatDateForApi(_expiryCtrl.text.trim());
    }
    if (_contactNumberCtrl.text.trim().isNotEmpty) {
      body['contact_number'] = _contactNumberCtrl.text.trim();
    }
    if (_contactEmailCtrl.text.trim().isNotEmpty) {
      body['contact_email'] = _contactEmailCtrl.text.trim();
    }
    if (_ffAirlineCtrl.text.trim().isNotEmpty) {
      body['frequent_flyer_airline'] = _ffAirlineCtrl.text.trim();
    }
    if (_ffNumberCtrl.text.trim().isNotEmpty) {
      body['frequent_flyer_number'] = _ffNumberCtrl.text.trim();
    }
    if (_passportCopyPath.value != null) {
      body['passport_file'] = _passportCopyPath.value;
    }
    if (_visaCopyPath.value != null) {
      body['visa_file'] = _visaCopyPath.value;
    }

    return body;
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _dobCtrl.dispose();
    _passportCtrl.dispose();
    _expiryCtrl.dispose();
    _contactNumberCtrl.dispose();
    _contactEmailCtrl.dispose();
    _ffAirlineCtrl.dispose();
    _ffNumberCtrl.dispose();
    _selectedTitle.dispose();
    _passportCopyPath.dispose();
    _visaCopyPath.dispose();
    _selectedGender.dispose();
    _genderError.dispose();
    _selectedNationality.dispose();
    _selectedIssuingCountry.dispose();
    _nationalityError.dispose();
    _issuingCountryError.dispose();
    _passportCopyError.dispose();
    _visaCopyError.dispose();
    _passportRemoteUrl.dispose();
    _visaRemoteUrl.dispose();
    _saveTraveler.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('Title *'),
          ValueListenableBuilder<TravelerTitle?>(
            valueListenable: _selectedTitle,
            builder: (context, title, _) {
              return DropdownButtonFormField<TravelerTitle>(
                value: title,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                decoration: _inputDecoration('Select title'),
                items: _titles.map((t) => DropdownMenuItem(value: t, child: Text(t.label))).toList(),
                onChanged: (v) => _selectedTitle.value = v,
                validator: (v) => v == null ? 'Please select a title' : null,
              );
            },
          ),
          const SizedBox(height: AppSizes.paddingInside),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _textField('First Name *', _firstNameCtrl, isRequired: true, isNameField: true)),
              const SizedBox(width: AppSizes.paddingInside),
              Expanded(child: _textField('Last Name *', _lastNameCtrl, isRequired: true, isNameField: true)),
            ],
          ),
          const SizedBox(height: AppSizes.paddingInside),

          _label('Gender *'),
          ValueListenableBuilder<String?>(
            valueListenable: _selectedGender,
            builder: (context, gender, _) {
              return ValueListenableBuilder<String?>(
                valueListenable: _genderError,
                builder: (context, error, _) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _genderOption(
                              label: 'Male',
                              value: 'Male',
                              selected: gender == 'Male',
                              icon: Icons.male_rounded,
                              hasError: error != null,
                            ),
                          ),
                          const SizedBox(width: AppSizes.paddingInside),
                          Expanded(
                            child: _genderOption(
                              label: 'Female',
                              value: 'Female',
                              selected: gender == 'Female',
                              icon: Icons.female_rounded,
                              hasError: error != null,
                            ),
                          ),
                        ],
                      ),
                      if (error != null) _errorText(error),
                    ],
                  );
                },
              );
            },
          ),
          const SizedBox(height: AppSizes.paddingInside),

          _label('Date of Birth *'),
          _dateField('DD/MM/YYYY', _dobCtrl, validator: _validateDob, firstDate: _dobFirstDate, lastDate: _dobLastDate, initialDate: _dobLastDate),
          const SizedBox(height: AppSizes.paddingInside),

          if (!widget.isDomestic) ...[
            _label('Passport Number *'),
            _textField('Passport Number', _passportCtrl, isRequired: true),
            const SizedBox(height: AppSizes.paddingInside),
            _label('Nationality *'),
            ValueListenableBuilder<GetCountryDataEntities?>(
              valueListenable: _selectedNationality,
              builder: (context, country, _) {
                return ValueListenableBuilder<String?>(
                  valueListenable: _nationalityError,
                  builder: (context, error, _) {
                    return _countrySelectField(
                      hint: 'Select Nationality',
                      value: country?.name,
                      hasError: error != null,
                      errorText: error,
                      onTap: () {
                        CountrySearchBottomSheet.show(
                          context,
                          title: "Select Nationality",
                          onSelected: (selectedCountry) {
                            _selectedNationality.value = selectedCountry;
                            _nationalityError.value = null;
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
            const SizedBox(height: AppSizes.paddingInside),

            // ── Issuing Country ──
            _label('Issuing Country (Optional)'),
            ValueListenableBuilder<GetCountryDataEntities?>(
              valueListenable: _selectedIssuingCountry,
              builder: (context, country, _) {
                return ValueListenableBuilder<String?>(
                  valueListenable: _issuingCountryError,
                  builder: (context, error, _) {
                    return _countrySelectField(
                      hint: 'Select Issuing Country',
                      value: country?.name,
                      hasError: error != null,
                      errorText: error,
                      onTap: () {
                        CountrySearchBottomSheet.show(
                          context,
                          title: "Select Issuing Country",
                          onSelected: (selectedCountry) {
                            _selectedIssuingCountry.value = selectedCountry;
                            _issuingCountryError.value = null;
                          },
                        );
                      },
                      onClear: country != null
                          ? () {
                              _selectedIssuingCountry.value = null;
                              _issuingCountryError.value = null;
                            }
                          : null,
                    );
                  },
                );
              },
            ),
            const SizedBox(height: AppSizes.paddingInside),

            _label('Passport Expiry Date *'),
            _dateField(
              'DD/MM/YYYY',
              _expiryCtrl,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'This field is required';
                return _validatePassportExpiry(v);
              },
              firstDate: DateTime.now(),
              lastDate: DateTime(DateTime.now().year + 50),
              initialDate: DateTime.now(),
            ),
            const SizedBox(height: AppSizes.paddingInside),
            _label('Passport Copy *'),
            ValueListenableBuilder<String?>(
              valueListenable: _passportCopyPath,
              builder: (context, localPath, _) {
                return ValueListenableBuilder<String?>(
                  valueListenable: _passportRemoteUrl,
                  builder: (context, remoteUrl, _) {
                    return ValueListenableBuilder<String?>(
                      valueListenable: _passportCopyError,
                      builder: (context, error, _) {
                        return _filePickerCard(
                          label: 'Passport Copy',
                          localPath: localPath,
                          remoteUrl: remoteUrl,
                          onUpload: () => _pickImageSimple(true),
                          onView: localPath != null ? () => _viewImage(context, localPath) : null,
                          errorText: error,
                        );
                      },
                    );
                  },
                );
              },
            ),
            const SizedBox(height: AppSizes.paddingInside),

            _label('Visa Copy (Optional)'),
            ValueListenableBuilder<String?>(
              valueListenable: _visaCopyPath,
              builder: (context, localPath, _) {
                return ValueListenableBuilder<String?>(
                  valueListenable: _visaRemoteUrl,
                  builder: (context, remoteUrl, _) {
                    return ValueListenableBuilder<String?>(
                      valueListenable: _visaCopyError,
                      builder: (context, error, _) {
                        return _filePickerCard(
                          label: 'Visa Copy',
                          localPath: localPath,
                          remoteUrl: remoteUrl,
                          isRequired: false,
                          onUpload: () => _pickImageSimple(false),
                          onView: localPath != null ? () => _viewImage(context, localPath) : null,
                          onRemove: (localPath != null || remoteUrl != null)
                              ? () {
                                  _visaCopyPath.value = null;
                                  _visaRemoteUrl.value = null;
                                  _visaCopyError.value = null;
                                }
                              : null,
                          errorText: error,
                        );
                      },
                    );
                  },
                );
              },
            ),
            const SizedBox(height: AppSizes.paddingInside),
          ],

          if (isAdult) ...[
            _label('Contact Number *'),
            _textField('Contact Number', _contactNumberCtrl, keyboardType: TextInputType.phone, isRequired: true),
            const SizedBox(height: AppSizes.paddingInside),

            _label('Contact Email *'),
            _textField('Contact Email', _contactEmailCtrl, keyboardType: TextInputType.emailAddress, isRequired: true, emailValidation: true),
            const SizedBox(height: AppSizes.paddingInside),
          ],

          _label('Frequent Flyer (Optional)'),
          Row(
            children: [
              Expanded(child: _textField('FF Airline', _ffAirlineCtrl, isRequired: false)),
              const SizedBox(width: AppSizes.paddingInside),
              Expanded(child: _textField('FF Number', _ffNumberCtrl, isRequired: false)),
            ],
          ),
          const SizedBox(height: 16),
          ValueListenableBuilder<bool>(
            valueListenable: _saveTraveler,
            builder: (context, isSaved, _) {
              return GestureDetector(
                onTap: () => _saveTraveler.value = !isSaved,
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        value: isSaved,
                        onChanged: (v) {
                          _saveTraveler.value = v ?? false;
                        },
                        activeColor: Theme.of(context).colorScheme.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Add this to my travellers list',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurface),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _countrySelectField({
    required String hint,
    required String? value,
    required bool hasError,
    required String? errorText,
    required VoidCallback onTap,
    VoidCallback? onClear,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: onTap,
          child: InputDecorator(
            decoration: _inputDecoration(hint).copyWith(
              suffixIcon: onClear != null
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: onClear,
                          child: Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Icon(Icons.close_rounded, size: 18, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5)),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
                        const SizedBox(width: 8),
                      ],
                    )
                  : const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
              errorText: null,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radius),
                borderSide: BorderSide(
                  color: hasError ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                  width: hasError ? 1.5 : 1.0,
                ),
              ),
            ),
            child: Text(
              value ?? hint,
              style: TextStyle(
                fontSize: 13,
                color: value == null ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4) : Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ),
        if (hasError) _errorText(errorText),
      ],
    );
  }

  Widget _genderOption({required String label, required String value, required bool selected, required IconData icon, required bool hasError}) {
    return GestureDetector(
      onTap: () {
        _selectedGender.value = value;
        _genderError.value = null;
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          color: selected ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSizes.radius.r),
          border: Border.all(
            color: hasError
                ? Theme.of(context).colorScheme.error
                : selected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
            width: selected || hasError ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18.sp,
              color: selected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: selected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
  );

  Widget _errorText(String? text) => Padding(
    padding: const EdgeInsets.only(top: 6, left: 4),
    child: Text(text ?? '', style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12)),
  );

  Widget _textField(
    String hint,
    TextEditingController ctrl, {
    TextInputType? keyboardType,
    AutovalidateMode autovalidateMode = AutovalidateMode.onUserInteraction,
    bool isRequired = false,
    bool emailValidation = false,
    bool isNameField = false,
  }) => TextFormField(
    controller: ctrl,
    keyboardType: keyboardType,
    smartQuotesType: SmartQuotesType.disabled,
    smartDashesType: SmartDashesType.disabled,
    inputFormatters: isNameField ? [PassengerNameInputFormatter()] : null,
    autovalidateMode: autovalidateMode,
    decoration: _inputDecoration(hint),
    validator: (v) {
      if (isRequired && (v == null || v.trim().isEmpty)) {
        return 'This field is required';
      }
      if (emailValidation && v != null && v.trim().isNotEmpty) {
        final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
        if (!emailRegex.hasMatch(v.trim())) return 'Enter a valid email';
      }
      if (isNameField && v != null && v.trim().isNotEmpty) {
        if (!NameSanitizer.isValid(v)) {
          return 'Only English letters, hyphens (-), and apostrophes (\') allowed';
        }
      }
      return null;
    },
  );

  Widget _dateField(
    String hint,
    TextEditingController ctrl, {
    required FormFieldValidator<String> validator,
    required DateTime firstDate,
    required DateTime lastDate,
    required DateTime initialDate,
  }) => FormField<String>(
    initialValue: ctrl.text.isNotEmpty ? ctrl.text : null,
    autovalidateMode: AutovalidateMode.onUserInteraction,
    validator: validator,
    builder: (state) {
      return GestureDetector(
        onTap: () async {
          var validInitial = initialDate;
          if (validInitial.isBefore(firstDate)) validInitial = firstDate;
          if (validInitial.isAfter(lastDate)) validInitial = lastDate;

          final picked = await showDatePicker(context: context, initialDate: validInitial, firstDate: firstDate, lastDate: lastDate);
          if (picked != null) {
            final dateStr = '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
            ctrl.text = dateStr;
            state.didChange(dateStr);
          }
        },
        child: InputDecorator(
          decoration: _inputDecoration(hint).copyWith(suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18), errorText: state.errorText),
          child: Text(
            ctrl.text.isEmpty ? hint : ctrl.text,
            style: TextStyle(
              fontSize: 13,
              color: ctrl.text.isEmpty ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4) : Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      );
    },
  );

  Widget _filePickerCard({
    required String label,
    required String? localPath,
    required String? remoteUrl,
    required VoidCallback onUpload,
    required VoidCallback? onView,
    VoidCallback? onRemove,
    String? errorText,
    bool isRequired = true,
  }) {
    Widget child;
    if (localPath != null) {
      child = _previewCard(
        label: label,
        child: Image.file(File(localPath), width: double.infinity, height: 140.h, fit: BoxFit.cover),
        onView: onView,
        onReupload: onUpload,
        onRemove: onRemove,
        hasError: errorText != null,
      );
    } else if (remoteUrl != null) {
      final fullUrl = '${AppUrls.baseUrl}/$remoteUrl';
      child = _previewCard(
        label: label,
        child: Image.network(
          fullUrl,
          width: double.infinity,
          height: 140.h,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(
            height: 140.h,
            color: Colors.grey.shade100,
            child: const Center(child: Icon(Icons.broken_image_outlined)),
          ),
        ),
        onView: null,
        onReupload: onUpload,
        onRemove: onRemove,
        hasError: errorText != null,
      );
    } else {
      child = _uploadCard(label: label, onTap: onUpload, hasError: errorText != null, isRequired: isRequired);
    }

    if (errorText != null) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [child, _errorText(errorText)]);
    }
    return child;
  }

  Widget _uploadCard({required String label, required VoidCallback onTap, bool hasError = false, bool isRequired = true}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
        decoration: BoxDecoration(
          border: Border.all(color: hasError ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.outline.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(AppSizes.radius.r),
        ),
        child: Column(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: hasError
                    ? Theme.of(context).colorScheme.error.withValues(alpha: 0.1)
                    : Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.cloud_upload_outlined,
                size: 24.sp,
                color: hasError ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.primary,
              ),
            ),
            SizedBox(height: 10.h),
            Text(
              isRequired ? 'Upload $label *' : 'Upload $label (Optional)',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: hasError ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              'Tap to select file',
              style: TextStyle(
                fontSize: 11.sp,
                color: hasError
                    ? Theme.of(context).colorScheme.error.withValues(alpha: 0.6)
                    : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _previewCard({
    required String label,
    required Widget child,
    required VoidCallback? onView,
    required VoidCallback onReupload,
    VoidCallback? onRemove,
    bool hasError = false,
  }) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSizes.radius.r),
        border: Border.all(color: hasError ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.outline.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          ClipRRect(borderRadius: BorderRadius.circular(8.r), child: child),
          SizedBox(height: 10.h),
          Row(
            children: [
              if (onView != null)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onView,
                    icon: Icon(Icons.visibility_outlined, size: 14.sp),
                    label: Text('View', style: TextStyle(fontSize: 11.sp)),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.4)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                    ),
                  ),
                ),
              if (onView != null) SizedBox(width: 8.w),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onReupload,
                  icon: Icon(Icons.refresh_outlined, size: 14.sp),
                  label: Text('Reupload', style: TextStyle(fontSize: 11.sp)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                  ),
                ),
              ),
              if (onRemove != null) ...[
                SizedBox(width: 8.w),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onRemove,
                    icon: Icon(Icons.delete_outline, size: 14.sp, color: Theme.of(context).colorScheme.error),
                    label: Text(
                      'Remove',
                      style: TextStyle(fontSize: 11.sp, color: Theme.of(context).colorScheme.error),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Theme.of(context).colorScheme.error.withValues(alpha: 0.3)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _viewImage(BuildContext context, String imagePath) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: Image.file(File(imagePath), fit: BoxFit.cover),
            ),
            Positioned(
              top: 8.w,
              right: 8.w,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 36.w,
                  height: 36.w,
                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.6), shape: BoxShape.circle),
                  child: Icon(Icons.close_rounded, size: 20.sp, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSizes.radius),
      borderSide: BorderSide(color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.4)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSizes.radius),
      borderSide: BorderSide(color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3)),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSizes.radius),
      borderSide: BorderSide(color: Theme.of(context).colorScheme.error),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSizes.radius),
      borderSide: BorderSide(color: Theme.of(context).colorScheme.error, width: 1.5),
    ),
  );
}
