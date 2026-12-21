import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constant/app_colors.dart';

class TermsAndConditionsSheet extends StatelessWidget {
  final ScrollController scrollController;

  const TermsAndConditionsSheet({super.key, required this.scrollController});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: EdgeInsets.only(top: 12.h, bottom: 12.h),
              height: 4.h,
              width: 40.w,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
          ),

          // Title
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Terms & Conditions",
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close_rounded, color: Colors.black54),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          Divider(height: 1, color: Colors.grey.shade200),

          // Content
          Expanded(
            child: SingleChildScrollView(
              controller: scrollController,
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(
                    "Welcome to Fly MM Trip",
                    isFirst: true,
                  ),
                  _buildText(
                    "By accessing and using our website and services, you agree to comply with the following terms and conditions. Please read them carefully before making any booking, payment, or travel arrangement through our platform.",
                  ),

                  _buildSectionTitle("Use of Our Website"),
                  _buildText(
                    "By using this website, you are granted a limited and non-transferable right to access and use our platform for personal travel-related purposes only.\n\nYou may not reproduce, copy, modify, distribute, resell, or commercially exploit any part of this website without prior written permission from Fly MM Trip.\n\nAny misuse of our services, including fraudulent activity, unauthorized access, or data extraction, may result in immediate suspension of access and legal action where applicable.",
                  ),

                  _buildSectionTitle("General Disclaimer"),
                  _buildText(
                    "All information provided on this website is published in good faith and for general informational purposes only. While we aim to keep information accurate and updated, we do not guarantee the completeness, reliability, or availability of any content or travel service.\n\nFlight schedules, fares, airline policies, and travel regulations may change at any time without prior notice.",
                  ),

                  _buildSectionTitle("Intellectual Property Rights"),
                  _buildText(
                    "All content, branding, logos, graphics, text, and materials on this website are the property of Fly MM Trip unless otherwise stated. Unauthorized use, duplication, or redistribution of any material is strictly prohibited.",
                  ),

                  _buildSectionTitle("Booking Information"),
                  _buildText(
                    "All bookings are subject to airline availability, fare changes, and final confirmation.\n\nTravelers must ensure that all passenger information, including names and travel documents, exactly match official passports or identification documents. Any mismatch may result in additional charges or denied boarding by the airline.\n\nWe reserve the right to cancel suspicious or fraudulent bookings without prior notice.",
                  ),

                  _buildSectionTitle("Payments & Transactions"),
                  _buildText(
                    "Online payments are processed securely through trusted payment gateways. However, all transactions remain subject to validation and approval by the issuing bank or financial institution.\n\n• Payment confirmation does not automatically guarantee ticket issuance.\n• In case of payment failure or declined transactions, bookings may remain incomplete.\n• Customers are responsible for providing accurate payment information during checkout.",
                  ),

                  _buildSectionTitle("Cancellation & Refund Policy"),
                  _buildText(
                    "Refunds and cancellations are governed by the policies of the respective airlines and service providers.\n\nService charges applied by Fly MM Trip are generally non-refundable unless otherwise stated.",
                  ),
                  SizedBox(height: 12.h),

                  // Table
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Column(
                      children: [
                        _buildTableRow(
                          "Service Category",
                          "Within Booking Date",
                          "After Booking Date",
                          isHeader: true,
                        ),
                        _buildTableRow(
                          "Domestic Flights",
                          "BDT 500",
                          "BDT 1000",
                        ),
                        _buildTableRow(
                          "International Flights",
                          "BDT 1000",
                          "BDT 2000",
                          isLast: true,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12.h),
                  _buildText(
                    "Refund processing times may vary depending on airline approval and payment method.",
                  ),

                  _buildSectionTitle("Ticket Changes & Reissues"),
                  _buildText(
                    "Any modification, reissue, or date change request is subject to airline rules, seat availability, fare differences, and additional service charges where applicable.",
                  ),

                  _buildSectionTitle(
                    "Airline Schedule Changes & Flight Cancellations",
                  ),
                  _buildText(
                    "Airlines may change schedules, routes, or cancel flights due to operational, weather-related, or regulatory reasons beyond our control.\n\nWe will make reasonable efforts to notify travelers as soon as updates are received from the airline.",
                  ),

                  _buildSectionTitle("Common Reasons for Flight Changes"),
                  _buildText(
                    "• Weather conditions\n• Airport operational issues\n• Aircraft technical problems\n• Air traffic restrictions\n• Security concerns\n• Airline operational changes\n• Regulatory requirements\n• Strikes or unforeseen disruptions",
                  ),

                  _buildSectionTitle("Refund Payment Process"),
                  _buildText(
                    "Approved refunds will be processed back to the original payment method used during booking.\n\nRefund timelines may vary depending on airline processing and banking procedures.",
                  ),

                  _buildSectionTitle("Acceptance of Terms"),
                  _buildText(
                    "By continuing to use our website and services, you acknowledge that you have read, understood, and agreed to these Terms & Conditions.\n\nFly MM Trip reserves the right to modify or update these terms at any time without prior notice.\n\nThese terms shall be governed in accordance with the laws of Bangladesh, and any disputes shall be subject to the exclusive jurisdiction of the courts of Bangladesh.",
                  ),

                  SizedBox(height: 60.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, {bool isFirst = false}) {
    return Padding(
      padding: EdgeInsets.only(top: isFirst ? 0 : 24.h, bottom: 8.h),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.seed,
        ),
      ),
    );
  }

  Widget _buildText(String text) {
    return Text(
      text,
      style: TextStyle(fontSize: 13.sp, color: Colors.black87, height: 1.5),
    );
  }

  Widget _buildTableRow(
    String col1,
    String col2,
    String col3, {
    bool isHeader = false,
    bool isLast = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isHeader ? Colors.grey.shade50 : Colors.transparent,
        border: Border(
          bottom: BorderSide(
            color: isLast ? Colors.transparent : Colors.grey.shade200,
          ),
        ),
      ),
      padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 12.w),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              col1,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: isHeader ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              col2,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: isHeader ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              col3,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: isHeader ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
