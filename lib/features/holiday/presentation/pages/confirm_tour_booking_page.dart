import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import 'package:fly_mm_trip/app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/utilities/amount_formatter.dart';
import '../../../../core/widgets/app_show_message.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../domain/entities/holiday_booking_request_entities.dart';
import '../../domain/entities/single_tour_package_entities.dart';
import '../bloc/holiday_bloc.dart';

class ConfirmTourBookingPage extends StatefulWidget {
  final SingleTourPackageDataEntities? packageData;

  const ConfirmTourBookingPage({super.key, this.packageData});

  @override
  State<ConfirmTourBookingPage> createState() => _ConfirmTourBookingPageState();
}

class _ConfirmTourBookingPageState extends State<ConfirmTourBookingPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  final ValueNotifier<DateTime?> _travelDateNotifier = ValueNotifier<DateTime?>(null);
  final ValueNotifier<int> _adultsNotifier = ValueNotifier<int>(1);
  final ValueNotifier<int> _childrenNotifier = ValueNotifier<int>(0);

  SingleTourPackageDataEntities? _packageData;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _packageData = widget.packageData;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_packageData == null) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is SingleTourPackageDataEntities) {
        _packageData = args;
      }
    }
    if (!_isInitialized) {
      _isInitialized = true;
      _prefillProfileData();
    }
  }

  String _cleanProfileValue(dynamic val) {
    if (val == null) return '';
    final s = val.toString().trim();
    final lower = s.toLowerCase();
    return (lower == 'null' || lower == 'undefined' || lower == '--') ? '' : s;
  }

  void _applyProfileData(ProfileSuccessState profileState) {
    final p = profileState.profileEntities.data;
    if (p == null) return;

    final firstName = _cleanProfileValue(p.firstName);
    final lastName = _cleanProfileValue(p.lastName);
    final fullName = [if (firstName.isNotEmpty) firstName, if (lastName.isNotEmpty) lastName].join(' ').trim();
    final phone = _cleanProfileValue(p.phoneNumber);
    final email = _cleanProfileValue(p.email);

    if (fullName.isNotEmpty && _nameController.text.trim().isEmpty) {
      _nameController.text = fullName;
    }
    if (phone.isNotEmpty && _phoneController.text.trim().isEmpty) {
      _phoneController.text = phone;
    }
    if (email.isNotEmpty && _emailController.text.trim().isEmpty) {
      _emailController.text = email;
    }
  }

  void _prefillProfileData() {
    final profileBloc = context.read<ProfileBloc>();
    final profileState = profileBloc.state;
    if (profileState is ProfileSuccessState) {
      _applyProfileData(profileState);
    } else if (profileState is! ProfileLoadingState) {
      profileBloc.add(GetProfileEvent());
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    _travelDateNotifier.dispose();
    _adultsNotifier.dispose();
    _childrenNotifier.dispose();
    super.dispose();
  }

  Future<void> _selectTravelDate(BuildContext context) async {
    final now = DateTime.now();
    final firstDate = now;
    final package = _packageData ?? widget.packageData;
    final lastDate = package?.validTillDate?.toLocal() ?? now.add(const Duration(days: 730));

    final effectiveLastDate = lastDate.isBefore(firstDate) ? firstDate.add(const Duration(days: 365)) : lastDate;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _travelDateNotifier.value ?? firstDate,
      firstDate: firstDate,
      lastDate: effectiveLastDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: AppColors.seed, onPrimary: Colors.white, onSurface: Colors.black87),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      _travelDateNotifier.value = picked;
    }
  }

  void _onSubmit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_travelDateNotifier.value == null) {
      AppShowMessage.snackbar(context, "Please select your travel date", isError: true);
      return;
    }

    final package = _packageData ?? widget.packageData;
    final request = HolidayBookingRequestEntities(
      tourId: package?.id,
      travelerAdult: _adultsNotifier.value,
      travelerChild: _childrenNotifier.value,
      travelDate: _travelDateNotifier.value,
      noteFromCustomer: _notesController.text.trim().isNotEmpty ? _notesController.text.trim() : null,
      bookingInfo: BookingInfo(
        firstName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim().isNotEmpty ? _addressController.text.trim() : null,
      ),
    );

    context.read<HolidayBloc>().add(CreateHolidayBookingEvent(request: request));
  }

  @override
  Widget build(BuildContext context) {
    final package = _packageData ?? widget.packageData;
    final String title = package?.title?.toString() ?? 'Tour Package';
    final String durationDays = _cleanProfileValue(package?.duration);
    final String durationNights = _cleanProfileValue(package?.durationNight);
    final String durationLabel;
    if (durationDays.isNotEmpty && durationNights.isNotEmpty) {
      durationLabel = '$durationDays ${durationDays == '1' ? 'Day' : 'Days'} / $durationNights ${durationNights == '1' ? 'Night' : 'Nights'}';
    } else if (durationDays.isNotEmpty) {
      durationLabel = '$durationDays ${durationDays == '1' ? 'Day' : 'Days'}';
    } else if (durationNights.isNotEmpty) {
      durationLabel = '$durationNights ${durationNights == '1' ? 'Night' : 'Nights'}';
    } else {
      durationLabel = '';
    }
    final String tourType = package?.tourType?.toString() ?? package?.type?.toString() ?? '';
    final double adultPrice = double.tryParse(package?.b2CAdultPrice?.toString() ?? package?.b2BAdultPrice?.toString() ?? '0') ?? 0.0;
    final double childPrice = double.tryParse(package?.b2CChildPrice?.toString() ?? package?.b2BChildPrice?.toString() ?? '0') ?? 0.0;

    return BlocListener<ProfileBloc, ProfileState>(
      listener: (context, profileState) {
        if (profileState is ProfileSuccessState) {
          _applyProfileData(profileState);
        }
      },
      child: BlocListener<HolidayBloc, HolidayState>(
      listenWhen: (previous, current) => current is HolidayBookingSuccessState || current is HolidayBookingFailureState,
      listener: (context, state) {
        if (state is HolidayBookingSuccessState) {
          final invoiceNumber = state.response.invoiceNumber ?? state.response.invoiceId ?? '';
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
              contentPadding: EdgeInsets.all(24.w),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(color: Colors.green.shade50, shape: BoxShape.circle),
                    child: Icon(Icons.check_circle_rounded, color: Colors.green.shade600, size: 48.sp),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    "Booking Successful!",
                    style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    state.response.message?.toString() ?? "Your tour package booking request has been submitted successfully.",
                    style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade600),
                    textAlign: TextAlign.center,
                  ),
                  if (invoiceNumber.toString().isNotEmpty) ...[
                    SizedBox(height: 12.h),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8.r)),
                      child: Text(
                        "Invoice: $invoiceNumber",
                        style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: AppColors.seed),
                      ),
                    ),
                  ],
                  SizedBox(height: 20.h),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx); // Close dialog
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          AppRoutes.tourPackageBookingListPage,
                          (route) => route.settings.name == AppRoutes.home,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.seed,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                      ),
                      child: const Text("Done"),
                    ),
                  ),
                ],
              ),
            ),
          );
        } else if (state is HolidayBookingFailureState) {
          AppShowMessage.snackbar(context, state.message, isError: true);
        }
      },
      child: Scaffold(
        appBar: const CustomAppBar(title: "Confirm Booking", centerTitle: true),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            children: [
              // Package mini summary header
              _buildPackageSummary(title, durationLabel, tourType),
              SizedBox(height: 16.h),

              // Contact Info Section
              _buildContactInfoCard(),
              SizedBox(height: 16.h),

              // Travel Date Section
              _buildTravelDateCard(),
              SizedBox(height: 16.h),

              // Traveler Information Section
              _buildTravelerInfoCard(),
              SizedBox(height: 16.h),

              // Special Notes Section
              _buildSpecialNotesCard(),
              SizedBox(height: 16.h),

              // Price Summary Section
              _buildPriceSummaryCard(adultPrice, childPrice),
              SizedBox(height: 32.h),

              // Submit Button
              _buildSubmitButton(),
              SizedBox(height: 24.h),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildPackageSummary(String title, String duration, String tourType) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12.r)),
            child: HugeIcon(icon: HugeIcons.strokeRoundedAirplane01, color: AppColors.seed, size: 24.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    if (duration.isNotEmpty) ...[
                      Text(
                        duration,
                        style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                      ),
                      if (tourType.isNotEmpty) ...[
                        Text(" • ", style: TextStyle(color: Colors.grey.shade400)),
                        Text(
                          tourType,
                          style: TextStyle(fontSize: 12.sp, color: AppColors.seed, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactInfoCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader("Contact Info", HugeIcons.strokeRoundedContact01),
          SizedBox(height: 14.h),

          _buildInputField(
            controller: _nameController,
            hintText: "Full Name",
            prefixIcon: HugeIcons.strokeRoundedUser,
            validator: (value) => (value == null || value.trim().isEmpty) ? "Please enter your name" : null,
          ),
          SizedBox(height: 12.h),

          _buildInputField(
            controller: _phoneController,
            hintText: "Phone Number",
            keyboardType: TextInputType.phone,
            prefixIcon: HugeIcons.strokeRoundedCall02,
            validator: (value) => (value == null || value.trim().isEmpty) ? "Please enter your phone number" : null,
          ),
          SizedBox(height: 12.h),

          _buildInputField(
            controller: _emailController,
            hintText: "Email Address",
            keyboardType: TextInputType.emailAddress,
            prefixIcon: HugeIcons.strokeRoundedMail01,
            validator: (value) {
              if (value == null || value.trim().isEmpty) return "Please enter your email";
              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) {
                return "Please enter a valid email address";
              }
              return null;
            },
          ),
          SizedBox(height: 12.h),

          _buildInputField(controller: _addressController, hintText: "Address", prefixIcon: HugeIcons.strokeRoundedLocation01),
        ],
      ),
    );
  }

  Widget _buildTravelDateCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader("Your Travel Date *", HugeIcons.strokeRoundedCalendar01),
          SizedBox(height: 14.h),

          ValueListenableBuilder<DateTime?>(
            valueListenable: _travelDateNotifier,
            builder: (context, travelDate, _) {
              final isSelected = travelDate != null;
              final formattedDate = isSelected ? DateFormat('dd/MM/yyyy').format(travelDate) : "Select Travel Date";

              return GestureDetector(
                onTap: () => _selectTravelDate(context),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(color: isSelected ? AppColors.seed.withValues(alpha: 0.5) : Colors.grey.shade300),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          HugeIcon(icon: HugeIcons.strokeRoundedCalendar03, color: isSelected ? AppColors.seed : Colors.grey.shade500, size: 20.sp),
                          SizedBox(width: 10.w),
                          Text(
                            formattedDate,
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: isSelected ? Colors.black87 : Colors.grey.shade500,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                      Icon(Icons.calendar_today_rounded, size: 18.sp, color: Colors.grey.shade600),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTravelerInfoCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader("Traveler Information", HugeIcons.strokeRoundedUserGroup),
          SizedBox(height: 14.h),

          Row(
            children: [
              Expanded(
                child: ValueListenableBuilder<int>(
                  valueListenable: _adultsNotifier,
                  builder: (context, adults, _) {
                    return _buildCounterBox(
                      label: "Adults",
                      subLabel: "Age 12+",
                      count: adults,
                      onDecrement: adults > 1 ? () => _adultsNotifier.value-- : null,
                      onIncrement: () => _adultsNotifier.value++,
                    );
                  },
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: ValueListenableBuilder<int>(
                  valueListenable: _childrenNotifier,
                  builder: (context, children, _) {
                    return _buildCounterBox(
                      label: "Child",
                      subLabel: "Age 2-11",
                      count: children,
                      onDecrement: children > 0 ? () => _childrenNotifier.value-- : null,
                      onIncrement: () => _childrenNotifier.value++,
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCounterBox({
    required String label,
    required String subLabel,
    required int count,
    required VoidCallback? onDecrement,
    required VoidCallback onIncrement,
  }) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          SizedBox(height: 2.h),
          Text(
            subLabel,
            style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade500),
          ),
          SizedBox(height: 10.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: onDecrement,
                child: Container(
                  width: 32.w,
                  height: 32.w,
                  decoration: BoxDecoration(
                    color: onDecrement != null ? Colors.white : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: onDecrement != null ? Colors.grey.shade300 : Colors.transparent),
                  ),
                  child: Icon(Icons.remove, size: 16.sp, color: onDecrement != null ? Colors.black87 : Colors.grey.shade400),
                ),
              ),
              Text(
                '$count',
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              GestureDetector(
                onTap: onIncrement,
                child: Container(
                  width: 32.w,
                  height: 32.w,
                  decoration: BoxDecoration(color: AppColors.seed, borderRadius: BorderRadius.circular(8.r)),
                  child: Icon(Icons.add, size: 16.sp, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSpecialNotesCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader("Special Notes", HugeIcons.strokeRoundedNote01),
          SizedBox(height: 14.h),

          TextFormField(
            controller: _notesController,
            maxLines: 4,
            style: TextStyle(fontSize: 13.sp, color: Colors.black87),
            decoration: InputDecoration(
              hintText: "Enter any special requests or notes...",
              hintStyle: TextStyle(fontSize: 13.sp, color: Colors.grey.shade400),
              filled: true,
              fillColor: Colors.grey.shade50,
              contentPadding: EdgeInsets.all(12.w),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.r),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.r),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.r),
                borderSide: BorderSide(color: AppColors.seed, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSummaryCard(double adultPrice, double childPrice) {
    return AnimatedBuilder(
      animation: Listenable.merge([_adultsNotifier, _childrenNotifier]),
      builder: (context, _) {
        final adults = _adultsNotifier.value;
        final children = _childrenNotifier.value;

        final double adultTotal = adultPrice * adults;
        final double childTotal = childPrice * children;
        final double subTotal = adultTotal + childTotal;
        final double payablePrice = subTotal;

        return Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 2))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCardHeader("Your Price Summary", HugeIcons.strokeRoundedInvoice),
              SizedBox(height: 14.h),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Details",
                    style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: Colors.grey.shade600),
                  ),
                  Text(
                    "Amount",
                    style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: Colors.grey.shade600),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              Divider(color: Colors.grey.shade200, height: 1),
              SizedBox(height: 12.h),

              _buildPriceRow("$adults X Adult Price", "${amountFormatter(adultTotal)} BDT"),
              SizedBox(height: 8.h),
              _buildPriceRow("$children X Child Price", "${amountFormatter(childTotal)} BDT"),
              SizedBox(height: 10.h),
              Divider(color: Colors.grey.shade200, height: 1),
              SizedBox(height: 10.h),

              _buildPriceRow("Total Price", "${amountFormatter(subTotal)} BDT", isBold: true),
              SizedBox(height: 8.h),
              _buildPriceRow("Payable Price", "${amountFormatter(payablePrice)} BDT", isBold: true, isHighlight: true),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPriceRow(String label, String amount, {bool isBold = false, bool isHighlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 14.sp : 13.sp,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            color: isHighlight ? AppColors.seed : Colors.grey.shade800,
          ),
        ),
        Text(
          amount,
          style: TextStyle(
            fontSize: isBold ? 14.sp : 13.sp,
            fontWeight: isBold ? FontWeight.bold : FontWeight.bold,
            color: isHighlight ? AppColors.seed : Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return BlocBuilder<HolidayBloc, HolidayState>(
      buildWhen: (previous, current) =>
          current is HolidayBookingLoadingState || current is HolidayBookingSuccessState || current is HolidayBookingFailureState,
      builder: (context, state) {
        final isLoading = state is HolidayBookingLoadingState;

        return SizedBox(
          width: double.infinity,
          height: 48.h,
          child: ElevatedButton(
            onPressed: isLoading ? null : _onSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.seed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              elevation: 2,
            ),
            child: isLoading
                ? SizedBox(
                    width: 24.w,
                    height: 24.w,
                    child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                  )
                : Text(
                    "Submit",
                    style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildCardHeader(String title, dynamic icon) {
    return Row(
      children: [
        HugeIcon(icon: icon, color: AppColors.seed, size: 20.sp),
        SizedBox(width: 8.w),
        Text(
          title,
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
      ],
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
    dynamic prefixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(fontSize: 13.sp, color: Colors.black87),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(fontSize: 13.sp, color: Colors.grey.shade400),
        filled: true,
        fillColor: Colors.grey.shade50,
        prefixIcon: prefixIcon != null
            ? Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                child: HugeIcon(icon: prefixIcon, color: Colors.grey.shade500, size: 18.sp),
              )
            : null,
        prefixIconConstraints: BoxConstraints(minWidth: 40.w, minHeight: 40.w),
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(color: AppColors.seed, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(color: Colors.red.shade400),
        ),
      ),
    );
  }
}
