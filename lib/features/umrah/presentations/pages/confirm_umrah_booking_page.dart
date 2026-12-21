import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/utilities/amount_formatter.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/widgets/navigation_service.dart';
import '../../../auth/presentation/pages/sign_in_page.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../domain/entities/book_umrah_package_request_entities.dart';
import '../../domain/entities/umrah_package_details_response_entities.dart';
import '../bloc/umrah_bloc.dart';

class ConfirmUmrahBookingPage extends StatefulWidget {
  final UmrahPackageDetailsResponseDataEntities? packageData;

  const ConfirmUmrahBookingPage({super.key, this.packageData});

  @override
  State<ConfirmUmrahBookingPage> createState() => _ConfirmUmrahBookingPageState();
}

class _ConfirmUmrahBookingPageState extends State<ConfirmUmrahBookingPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  final ValueNotifier<DateTime?> _travelDateNotifier = ValueNotifier<DateTime?>(null);
  final ValueNotifier<int> _adultsNotifier = ValueNotifier<int>(1);
  final ValueNotifier<int> _childrenNotifier = ValueNotifier<int>(0);
  final ValueNotifier<int> _doubleRoomsNotifier = ValueNotifier<int>(1);
  final ValueNotifier<int> _twinRoomsNotifier = ValueNotifier<int>(0);

  UmrahPackageDetailsResponseDataEntities? _packageData;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _packageData = widget.packageData;
    _initializeDefaultTravelDate();
  }

  void _initializeDefaultTravelDate() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (_packageData?.journeyStartDate != null && !_packageData!.journeyStartDate!.isBefore(today)) {
      _travelDateNotifier.value = _packageData!.journeyStartDate;
    } else {
      _travelDateNotifier.value = today.add(const Duration(days: 7));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_packageData == null) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is UmrahPackageDetailsResponseDataEntities) {
        _packageData = args;
        _initializeDefaultTravelDate();
      }
    }
    if (!_isInitialized) {
      _isInitialized = true;
      _prefillProfileData();
    }
  }

  void _prefillProfileData() {
    try {
      final profileState = context.read<ProfileBloc>().state;
      if (profileState is ProfileSuccessState && profileState.profileEntities.data != null) {
        final p = profileState.profileEntities.data!;
        final fullName = [p.firstName?.toString() ?? '', p.lastName?.toString() ?? ''].join(' ').trim();
        if (fullName.isNotEmpty && _nameController.text.isEmpty) {
          _nameController.text = fullName;
        }
        if ((p.phoneNumber?.toString() ?? '').isNotEmpty && _phoneController.text.isEmpty) {
          _phoneController.text = p.phoneNumber.toString();
        }
        if ((p.email?.toString() ?? '').isNotEmpty && _emailController.text.isEmpty) {
          _emailController.text = p.email.toString();
        }
      }
    } catch (_) {}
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
    _doubleRoomsNotifier.dispose();
    _twinRoomsNotifier.dispose();
    super.dispose();
  }

  double _getCalculatedUnitPrice() {
    final package = _packageData ?? widget.packageData;
    final double adultPrice = double.tryParse(package?.b2CPricePerPerson?.toString() ?? '0') ?? 0.0;
    final double discount = double.tryParse(package?.b2CDiscount?.toString() ?? '0') ?? 0.0;
    final String discountType = package?.b2CDiscountType?.toString().toUpperCase() ?? '';

    double finalPrice = adultPrice;
    if (discount > 0) {
      if (discountType == 'PERCENTAGE') {
        finalPrice = adultPrice - (adultPrice * discount / 100);
      } else {
        finalPrice = adultPrice - discount;
      }
      if (finalPrice < 0) finalPrice = 0;
    }
    return finalPrice;
  }

  Future<void> _selectTravelDate(BuildContext context) async {
    final now = DateTime.now();
    final firstDate = DateTime(now.year, now.month, now.day);
    final package = _packageData ?? widget.packageData;
    final lastDate = package?.validTillDate?.toLocal() ?? firstDate.add(const Duration(days: 730));
    final effectiveLastDate = lastDate.isBefore(firstDate) ? firstDate.add(const Duration(days: 365)) : lastDate;

    final candidateDate = _travelDateNotifier.value ?? firstDate.add(const Duration(days: 7));
    final validInitialDate = candidateDate.isBefore(firstDate)
        ? firstDate
        : candidateDate.isAfter(effectiveLastDate)
            ? effectiveLastDate
            : candidateDate;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: validInitialDate,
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

  void _onConfirmBooking() {
    if (!AuthService.isLoggedIn) {
      final package = _packageData ?? widget.packageData;
      Navigator.pushNamed(
        context,
        AppRoutes.signIn,
        arguments: SignInPageArgs(
          targetRoute: AppRoutes.confirmUmrahBookingPage,
          targetArguments: package,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_travelDateNotifier.value == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Please select your travel date"),
          backgroundColor: AppColors.seed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        ),
      );
      return;
    }

    final package = _packageData ?? widget.packageData;
    final bookingParams = BookUmrahPackageRequestEntities(
      umrahId: package?.id,
      travelerAdult: _adultsNotifier.value,
      travelerChild: _childrenNotifier.value,
      noteFromCustomer: _notesController.text.trim().isNotEmpty ? _notesController.text.trim() : null,
      travelDate: _travelDateNotifier.value,
      doubleRoom: _doubleRoomsNotifier.value,
      twinRoom: _twinRoomsNotifier.value,
      bookingInfo: BookingInfoEntities(
        firstName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim().isNotEmpty ? _addressController.text.trim() : null,
      ),
    );

    context.read<UmrahBloc>().add(BookUmrahPackageEvent(params: bookingParams));
  }

  @override
  Widget build(BuildContext context) {
    final package = _packageData ?? widget.packageData;
    final String title = package?.packageName?.toString() ?? 'Holy Umrah Package';
    final String duration = package?.duration?.toString() ?? '';
    final String groupSize = package?.groupSize?.toString() ?? '';
    final double adultPrice = double.tryParse(package?.b2CPricePerPerson?.toString() ?? '0') ?? 0.0;
    final double unitPrice = _getCalculatedUnitPrice();
    final double discount = double.tryParse(package?.b2CDiscount?.toString() ?? '0') ?? 0.0;
    final String discountType = package?.b2CDiscountType?.toString().toUpperCase() ?? '';

    return BlocConsumer<UmrahBloc, UmrahState>(
      listener: (context, state) {
        if (state is BookUmrahPackageSuccessState) {
          final message = state.response.message?.toString() ?? "Umrah package booked successfully!";
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: Colors.green.shade700,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
          );
          Navigator.pop(context, true);
        } else if (state is BookUmrahPackageFailureState) {
          final isAuthError = state.message.toLowerCase().contains("authentication") ||
              state.message.toLowerCase().contains("unauthorized") ||
              state.message.toLowerCase().contains("not yet been provided") ||
              state.message.contains("401");

          if (isAuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text("Authentication required. Please sign in to book."),
                backgroundColor: Colors.red.shade700,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                action: SnackBarAction(
                  label: "SIGN IN",
                  textColor: Colors.white,
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.signIn,
                      arguments: SignInPageArgs(
                        targetRoute: AppRoutes.confirmUmrahBookingPage,
                        targetArguments: package,
                      ),
                    );
                  },
                ),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red.shade700,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              ),
            );
          }
        }
      },
      builder: (context, state) {
        final isLoading = state is BookUmrahPackageLoadingState;

        return Scaffold(
          backgroundColor: Colors.grey.shade50,
          appBar: const CustomAppBar(title: "Confirm Umrah Booking", centerTitle: true),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              children: [
                // Package Mini Summary Header Card
                _buildPackageSummary(title, duration, groupSize),
                SizedBox(height: 16.h),

                // Contact Information Section
                _buildContactInfoCard(),
                SizedBox(height: 16.h),

                // Travel Date Selection Card
                _buildTravelDateCard(),
                SizedBox(height: 16.h),

                // Travelers Counter Card
                _buildTravelerInfoCard(),
                SizedBox(height: 16.h),

                // Room Preferences Card
                _buildRoomPreferencesCard(),
                SizedBox(height: 16.h),

                // Special Notes Card
                _buildSpecialNotesCard(),
                SizedBox(height: 16.h),

                // Price Summary Section
                _buildPriceSummaryCard(adultPrice: adultPrice, unitPrice: unitPrice, discount: discount, discountType: discountType),
                SizedBox(height: 24.h),

                // Submit Button
                _buildSubmitButton(isLoading),
                SizedBox(height: 24.h),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPackageSummary(String title, String duration, String groupSize) {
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
            child: HugeIcon(icon: HugeIcons.strokeRoundedAlAqsaMosque, color: AppColors.seed, size: 24.sp),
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
                        "$duration Days",
                        style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                      ),
                    ],
                    if (groupSize.isNotEmpty) ...[
                      if (duration.isNotEmpty) Text(" • ", style: TextStyle(color: Colors.grey.shade400)),
                      Text(
                        "$groupSize Persons",
                        style: TextStyle(fontSize: 12.sp, color: AppColors.seed, fontWeight: FontWeight.w600),
                      ),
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
          _buildCardHeader("Contact Information", HugeIcons.strokeRoundedContact01),
          SizedBox(height: 14.h),

          _buildInputField(
            controller: _nameController,
            hintText: "Full Name",
            prefixIcon: HugeIcons.strokeRoundedUser,
            validator: (value) => (value == null || value.trim().isEmpty) ? "Please enter your full name" : null,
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

          _buildInputField(
            controller: _addressController,
            hintText: "Address (optional)",
            prefixIcon: HugeIcons.strokeRoundedLocation01,
          ),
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
          _buildCardHeader("Expected Travel Date", HugeIcons.strokeRoundedCalendar01),
          SizedBox(height: 14.h),

          ValueListenableBuilder<DateTime?>(
            valueListenable: _travelDateNotifier,
            builder: (context, travelDate, _) {
              final isSelected = travelDate != null;
              final formattedDate = isSelected ? DateFormat('dd MMM yyyy').format(travelDate) : "Select Travel Date";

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
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedCalendar03,
                            color: isSelected ? AppColors.seed : Colors.grey.shade500,
                            size: 20.sp,
                          ),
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
                      label: "Children",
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

  Widget _buildRoomPreferencesCard() {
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
          _buildCardHeader("Room Preferences", HugeIcons.strokeRoundedBedDouble),
          SizedBox(height: 14.h),

          Row(
            children: [
              Expanded(
                child: ValueListenableBuilder<int>(
                  valueListenable: _doubleRoomsNotifier,
                  builder: (context, count, _) {
                    return _buildCounterBox(
                      label: "Double Room",
                      subLabel: "1 Bed for 2",
                      count: count,
                      onDecrement: count > 0 ? () => _doubleRoomsNotifier.value-- : null,
                      onIncrement: () => _doubleRoomsNotifier.value++,
                    );
                  },
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: ValueListenableBuilder<int>(
                  valueListenable: _twinRoomsNotifier,
                  builder: (context, count, _) {
                    return _buildCounterBox(
                      label: "Twin Room",
                      subLabel: "2 Separate Beds",
                      count: count,
                      onDecrement: count > 0 ? () => _twinRoomsNotifier.value-- : null,
                      onIncrement: () => _twinRoomsNotifier.value++,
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
            style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.bold, color: Colors.black87),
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
          _buildCardHeader("Special Requests or Notes", HugeIcons.strokeRoundedNote01),
          SizedBox(height: 14.h),

          TextFormField(
            controller: _notesController,
            maxLines: 3,
            style: TextStyle(fontSize: 13.sp, color: Colors.black87),
            decoration: InputDecoration(
              hintText: "Add any special requests, mobility needs, or preferences (optional)...",
              hintStyle: TextStyle(fontSize: 13.sp, color: Colors.grey.shade400),
              filled: true,
              fillColor: Colors.grey.shade50,
              contentPadding: EdgeInsets.all(14.w),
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

  Widget _buildPriceSummaryCard({
    required double adultPrice,
    required double unitPrice,
    required double discount,
    required String discountType,
  }) {
    return ValueListenableBuilder<int>(
      valueListenable: _adultsNotifier,
      builder: (context, adults, _) {
        final double adultSubTotal = adultPrice * adults;
        final double finalPayable = unitPrice * adults;
        final double totalDiscount = adultSubTotal - finalPayable;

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
              _buildCardHeader("Your Price Summary", HugeIcons.strokeRoundedInvoice02),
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

              _buildPriceRow("$adults X Adult Price", "${amountFormatter(adultSubTotal)} BDT"),
              if (discount > 0 && totalDiscount > 0) ...[
                SizedBox(height: 8.h),
                _buildPriceRow(
                  "Discount (${discountType == 'PERCENTAGE' ? '${discount.toInt()}%' : 'BDT ${amountFormatter(discount)}'})",
                  "- ${amountFormatter(totalDiscount)} BDT",
                  isDiscount: true,
                ),
              ],
              SizedBox(height: 10.h),
              Divider(color: Colors.grey.shade200, height: 1),
              SizedBox(height: 10.h),

              _buildPriceRow("Payable Price", "${amountFormatter(finalPayable)} BDT", isBold: true, isHighlight: true),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPriceRow(String label, String amount, {bool isBold = false, bool isHighlight = false, bool isDiscount = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 14.sp : 13.sp,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            color: isHighlight
                ? AppColors.seed
                : isDiscount
                    ? Colors.green.shade700
                    : Colors.grey.shade800,
          ),
        ),
        Text(
          amount,
          style: TextStyle(
            fontSize: isBold ? 14.sp : 13.sp,
            fontWeight: isBold ? FontWeight.bold : FontWeight.bold,
            color: isHighlight
                ? AppColors.seed
                : isDiscount
                    ? Colors.green.shade700
                    : Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(bool isLoading) {
    return SizedBox(
      width: double.infinity,
      height: 48.h,
      child: ElevatedButton(
        onPressed: isLoading ? null : _onConfirmBooking,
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
                "Confirm Booking",
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
      ),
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
