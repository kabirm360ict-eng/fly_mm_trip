import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../widgets/traveler_form.dart';
import 'flight_details_tab.dart';
import 'fare_details_tab.dart';

class ReviewAndPaymentStep extends StatefulWidget {
  final dynamic flight;
  final int adultCount;
  final int childCount;
  final int infantCount;
  final List<GlobalKey<TravelerFormState>> adultKeys;
  final List<GlobalKey<TravelerFormState>> childKeys;
  final List<GlobalKey<TravelerFormState>> infantKeys;
  final ValueChanged<String>? onPaymentMethodChanged;
  final VoidCallback? onSubmit;

  const ReviewAndPaymentStep({
    super.key,
    required this.flight,
    required this.adultCount,
    required this.childCount,
    required this.infantCount,
    required this.adultKeys,
    required this.childKeys,
    required this.infantKeys,
    this.onPaymentMethodChanged,
    this.onSubmit,
  });

  @override
  State<ReviewAndPaymentStep> createState() => _ReviewAndPaymentStepState();
}

class _ReviewAndPaymentStepState extends State<ReviewAndPaymentStep> {
  final ValueNotifier<String> _selectedPaymentMethod = ValueNotifier<String>('CASH');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onPaymentMethodChanged?.call('CASH');
    });
  }

  @override
  void dispose() {
    _selectedPaymentMethod.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      physics: const ClampingScrollPhysics(),
      shrinkWrap: true,
      children: [
        _buildPaymentMethodCard(),
        SizedBox(height: 24.h),

        _buildSectionHeader('Flight Details'),
        FlightDetailsTab(flight: widget.flight),
        SizedBox(height: 24.h),

        _buildSectionHeader('Fare Breakdown'),
        FareDetailsTab(flight: widget.flight, adultCount: widget.adultCount, childCount: widget.childCount, infantCount: widget.infantCount),
        SizedBox(height: 24.h),

        _buildSectionHeader('Passenger Information'),
        _buildPassengerList(),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Text(
        title,
        style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87),
      ),
    );
  }

  Widget _buildPaymentMethodCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: ValueListenableBuilder<String>(
        valueListenable: _selectedPaymentMethod,
        builder: (context, selectedMethod, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SELECT PAYMENT METHOD',
                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: Colors.grey.shade600, letterSpacing: 0.5),
              ),
              SizedBox(height: 12.h),

              _buildPaymentOptionTile(
                value: 'CASH',
                title: 'Cash / Bank Transfer',
                subtitle: 'Direct bank transfer or cash deposit',
                assetPath: AppImages.cash,
                isSelected: selectedMethod == 'CASH',
              ),
              SizedBox(height: 10.h),

              _buildPaymentOptionTile(
                value: 'SSL',
                title: 'Online Payment (SSLCommerz)',
                subtitle: 'Cards, bKash, Nagad & internet banking',
                assetPath: AppImages.ssl,
                isSelected: selectedMethod == 'SSL',
              ),
              SizedBox(height: 12.h),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.verified_user_outlined, size: 14.sp, color: const Color(0xFF2E7D32)),
                  SizedBox(width: 6.w),
                  Text(
                    'Your data is encrypted & secure',
                    style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPaymentOptionTile({
    required String value,
    required String title,
    required String subtitle,
    required String assetPath,
    required bool isSelected,
  }) {
    return Material(
      color: isSelected ? AppColors.seedLightest.withValues(alpha: 0.45) : Colors.white,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: () {
          if (_selectedPaymentMethod.value != value) {
            _selectedPaymentMethod.value = value;
            widget.onPaymentMethodChanged?.call(value);
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: isSelected ? AppColors.seed : Colors.grey.shade200,
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Image.asset(assetPath, fit: BoxFit.contain),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade500),
                    ),
                  ],
                ),
              ),
              Container(
                width: 22.w,
                height: 22.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? AppColors.seed : Colors.grey.shade300,
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? Center(
                        child: Container(
                          width: 11.w,
                          height: 11.w,
                          decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.seed),
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPassengerList() {
    final List<Widget> items = [];
    int index = 1;

    for (var key in widget.adultKeys) {
      final data = key.currentState?.getRequestBody();
      if (data != null) {
        items.add(_buildPassengerCard(index, 'Adult', data));
        index++;
      }
    }

    for (var key in widget.childKeys) {
      final data = key.currentState?.getRequestBody();
      if (data != null) {
        items.add(_buildPassengerCard(index, 'Child', data));
        index++;
      }
    }

    for (var key in widget.infantKeys) {
      final data = key.currentState?.getRequestBody();
      if (data != null) {
        items.add(_buildPassengerCard(index, 'Infant', data));
        index++;
      }
    }

    if (items.isEmpty) {
      return const Text('No passenger information available.');
    }

    return Column(children: items);
  }

  Widget _buildPassengerCard(int index, String type, Map<String, dynamic> data) {
    final title = data['reference'] ?? '';
    final firstName = data['first_name'] ?? '';
    final lastName = data['last_name'] ?? '';
    final fullName = '$title $firstName $lastName'.trim().toUpperCase();
    final passport = data['passport_number'];
    final expiry = data['passport_expiry_date'];
    final dob = data['date_of_birth'];
    final email = data['contact_email'];
    final phone = data['contact_number'];
    final ffAirline = data['frequent_flyer_airline'];
    final ffNumber = data['frequent_flyer_number'];

    final List<Widget> details = [];
    if (phone != null) details.add(_buildInfoItem(Icons.phone_rounded, phone.toString()));
    if (email != null) details.add(_buildInfoItem(Icons.email_rounded, email.toString()));
    if (passport != null) details.add(_buildInfoItem(Icons.credit_card_rounded, 'PP: $passport'));
    if (dob != null) details.add(_buildInfoItem(Icons.cake_rounded, 'DOB: $dob'));
    if (expiry != null) details.add(_buildInfoItem(Icons.event_available_rounded, 'Expiry: $expiry'));
    if (ffAirline != null) details.add(_buildInfoItem(Icons.flight_rounded, 'FF: $ffAirline'));
    if (ffNumber != null) details.add(_buildInfoItem(Icons.card_membership_rounded, 'FF No: $ffNumber'));

    final List<Widget> detailRows = [];
    for (int i = 0; i < details.length; i += 2) {
      detailRows.add(
        Padding(
          padding: EdgeInsets.only(bottom: 8.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: details[i]),
              Expanded(child: (i + 1 < details.length) ? details[i + 1] : const SizedBox.shrink()),
            ],
          ),
        ),
      );
    }

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4.r)),
                child: Text(
                  'Passenger $index',
                  style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.bold, color: AppColors.seed),
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                '($type)',
                style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            fullName,
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          SizedBox(height: 12.h),
          ...detailRows,
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13.sp, color: Colors.grey.shade400),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
