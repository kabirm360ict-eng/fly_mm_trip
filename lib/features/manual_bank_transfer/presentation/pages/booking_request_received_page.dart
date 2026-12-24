import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/utilities/amount_formatter.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/entities/bank_details_response_entities.dart';
import '../bloc/manual_bank_transfer_bloc.dart';
import '../bloc/manual_bank_transfer_event.dart';
import '../bloc/manual_bank_transfer_state.dart';

class BookingRequestReceivedArgs {
  final String invoiceId;
  final String? invoiceNumber;
  final double payableAmount;
  final String? bookingRef;
  final dynamic bookingId;

  const BookingRequestReceivedArgs({
    required this.invoiceId,
    this.invoiceNumber,
    required this.payableAmount,
    this.bookingRef,
    this.bookingId,
  });
}

class BookingRequestReceivedPage extends StatelessWidget {
  final BookingRequestReceivedArgs args;

  const BookingRequestReceivedPage({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ManualBankTransferBloc>()..add(const GetBankDetailsEvent()),
      child: _BookingRequestReceivedView(args: args),
    );
  }
}

class _BookingRequestReceivedView extends StatelessWidget {
  final BookingRequestReceivedArgs args;

  const _BookingRequestReceivedView({required this.args});

  static const String _supportEmail = 'info@flymmtrip.com';
  static const String _supportPhone = '+8801329718450';

  void _copyToClipboard(BuildContext context, String text, String label) {
    HapticFeedback.selectionClick();
    Clipboard.setData(ClipboardData(text: text));
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle_rounded, color: AppColors.surface, size: 17.sp),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  '$label copied!',
                  style: GoogleFonts.montserrat(
                    color: AppColors.surface,
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.textPrimary,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          duration: const Duration(milliseconds: 1500),
        ),
      );
  }

  void _copyBankCard(BuildContext context, BankDetailItemEntity bank) {
    final buffer = StringBuffer();
    if ((bank.bankName ?? '').isNotEmpty) buffer.writeln('Bank: ${bank.bankName}');
    if ((bank.accountHolder ?? '').isNotEmpty) buffer.writeln('Account Name: ${bank.accountHolder}');
    if ((bank.accountNumber ?? '').isNotEmpty) buffer.writeln('Account Number: ${bank.accountNumber}');
    if ((bank.routingNumber ?? '').isNotEmpty) buffer.writeln('Routing Number: ${bank.routingNumber}');
    if ((bank.branch ?? '').isNotEmpty) buffer.writeln('Branch: ${bank.branch}');
    _copyToClipboard(context, buffer.toString().trim(), 'Bank details');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const CustomAppBar(title: 'Booking Confirmation'),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 28.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Success Summary Card
              _buildSuccessHeaderCard(),
              SizedBox(height: 14.h),

              // 2. Contact Support Card
              _buildSupportCard(context),
              SizedBox(height: 16.h),

              // 3. Dynamic Bank Details from API
              _buildBankDetailsSection(context),
              SizedBox(height: 14.h),

              // 4. Payment Instructions Card
              _buildPaymentInstructionsCard(),
              SizedBox(height: 16.h),

              // 5. Compact Side-by-Side Navigation Actions
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44.h,
                      child: OutlinedButton(
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            AppRoutes.home,
                            (route) => false,
                            arguments: {'initialIndex': 2, 'showGreeting': false},
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: AppColors.border, width: 1.2),
                          padding: EdgeInsets.symmetric(horizontal: 10.w),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
                        ),
                        child: Text(
                          'My Bookings',
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.montserrat(fontSize: 12.5.sp, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: SizedBox(
                      height: 44.h,
                      child: ElevatedButton(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.seed,
                          foregroundColor: AppColors.surface,
                          elevation: 0,
                          shadowColor: Colors.transparent,
                          padding: EdgeInsets.symmetric(horizontal: 10.w),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
                        ),
                        child: Text(
                          'Back to Home',
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.montserrat(fontSize: 12.5.sp, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessHeaderCard() {
    final invoiceDisplay = (args.invoiceNumber != null && args.invoiceNumber!.isNotEmpty)
        ? args.invoiceNumber!
        : args.invoiceId;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 22.h),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: Column(
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: const BoxDecoration(
              color: AppColors.seedLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_circle_outline_rounded,
              color: AppColors.seed,
              size: 30.sp,
            ),
          ),
          SizedBox(height: 14.h),
          Text(
            'Request Sent Successfully.',
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(
              fontSize: 20.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.seed,
              letterSpacing: -0.3,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            'Please contact FlymmTrip Travels support team for booking information and payment.',
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(
              fontSize: 12.5.sp,
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          if (invoiceDisplay.isNotEmpty || args.payableAmount > 0) ...[
            SizedBox(height: 16.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              alignment: WrapAlignment.center,
              children: [
                if (invoiceDisplay.isNotEmpty)
                  _buildSummaryChip(
                    label: 'Invoice: $invoiceDisplay',
                    bgColor: AppColors.scaffoldBg,
                    textColor: AppColors.textPrimary,
                    borderColor: AppColors.border,
                  ),
                if (args.payableAmount > 0)
                  _buildSummaryChip(
                    label: 'Payable: ৳${amountFormatter(args.payableAmount.round())}',
                    bgColor: AppColors.success.withValues(alpha: 0.10),
                    textColor: AppColors.success,
                    borderColor: AppColors.success.withValues(alpha: 0.25),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryChip({
    required String label,
    required Color bgColor,
    required Color textColor,
    required Color borderColor,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: borderColor, width: 1.0),
      ),
      child: Text(
        label,
        style: GoogleFonts.montserrat(
          fontSize: 11.5.sp,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildSupportCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.headset_mic_outlined, color: AppColors.seed, size: 19.sp),
              SizedBox(width: 8.w),
              Text(
                'For Any Query or Contact Support',
                style: GoogleFonts.montserrat(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          _buildContactRow(
            icon: Icons.email_outlined,
            label: 'Email',
            value: _supportEmail,
            onTap: () => launchUrl(Uri.parse('mailto:$_supportEmail')),
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: const Divider(height: 1, color: AppColors.borderLight),
          ),
          _buildContactRow(
            icon: Icons.phone_outlined,
            label: 'Phone',
            value: _supportPhone,
            onTap: () => launchUrl(Uri.parse('tel:$_supportPhone')),
          ),
        ],
      ),
    );
  }

  Widget _buildContactRow({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 2.h),
        child: Row(
          children: [
            Container(
              width: 34.w,
              height: 34.w,
              decoration: BoxDecoration(
                color: AppColors.scaffoldBg,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: AppColors.borderLight, width: 1.0),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 17.sp, color: AppColors.textSecondary),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.montserrat(
                      fontSize: 10.5.sp,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    value,
                    style: GoogleFonts.montserrat(
                      fontSize: 13.sp,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 13.sp, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _buildBankDetailsSection(BuildContext context) {
    return BlocBuilder<ManualBankTransferBloc, ManualBankTransferState>(
      builder: (context, state) {
        if (state is BankDetailsLoadingState || state is ManualBankTransferInitialState) {
          return Container(
            padding: EdgeInsets.symmetric(vertical: 28.h),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: AppColors.border, width: 1.0),
            ),
            child: const Center(
              child: CircularProgressIndicator(color: AppColors.seed, strokeWidth: 2.5),
            ),
          );
        }

        if (state is BankDetailsFailureState) {
          return Container(
            padding: EdgeInsets.all(18.w),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: AppColors.border, width: 1.0),
            ),
            child: Column(
              children: [
                Icon(Icons.error_outline_rounded, color: AppColors.seed, size: 26.sp),
                SizedBox(height: 8.h),
                Text(
                  state.message,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                    fontSize: 12.5.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: 12.h),
                TextButton.icon(
                  onPressed: () => context.read<ManualBankTransferBloc>().add(const GetBankDetailsEvent()),
                  icon: Icon(Icons.refresh_rounded, size: 17.sp, color: AppColors.seed),
                  label: Text(
                    'Retry',
                    style: GoogleFonts.montserrat(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.seed,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        if (state is BankDetailsLoadedState) {
          final banks = (state.response.data ?? []).where((b) => b.status != false).toList();
          if (banks.isEmpty) {
            return Container(
              padding: EdgeInsets.all(18.w),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: AppColors.border, width: 1.0),
              ),
              child: Text(
                'No bank accounts available right now. Please contact support.',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  fontSize: 12.5.sp,
                  color: AppColors.textSecondary,
                ),
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(left: 4.w, bottom: 8.h),
                child: Text(
                  'BANK TRANSFER DETAILS',
                  style: GoogleFonts.montserrat(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              ...banks.map((bank) => Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: _buildBankCard(context, bank),
                  )),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildBankCard(BuildContext context, BankDetailItemEntity bank) {
    final logoUrl = (bank.bankLogo != null && bank.bankLogo!.trim().isNotEmpty)
        ? '${AppUrls.imageBaseUrl}/${bank.bankLogo!.trim()}'
        : null;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Logo + Bank Name + Bank Transfer badge + Copy All button
          Row(
            children: [
              Container(
                width: 38.w,
                height: 38.w,
                decoration: BoxDecoration(
                  color: AppColors.scaffoldBg,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: AppColors.borderLight, width: 1.0),
                ),
                clipBehavior: Clip.antiAlias,
                alignment: Alignment.center,
                child: logoUrl != null
                    ? CachedNetworkImage(
                        imageUrl: logoUrl,
                        fit: BoxFit.contain,
                        errorWidget: (_, __, ___) => Icon(
                          Icons.account_balance_rounded,
                          size: 19.sp,
                          color: AppColors.textPrimary,
                        ),
                      )
                    : Icon(
                        Icons.account_balance_rounded,
                        size: 19.sp,
                        color: AppColors.textPrimary,
                      ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bank.bankName ?? 'Bank Account',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.montserrat(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: AppColors.seedLight,
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        'Bank Transfer',
                        style: GoogleFonts.montserrat(
                          fontSize: 9.5.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.seed,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Material(
                color: AppColors.seedLightest,
                borderRadius: BorderRadius.circular(10.r),
                child: InkWell(
                  onTap: () => _copyBankCard(context, bank),
                  borderRadius: BorderRadius.circular(10.r),
                  child: Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(color: AppColors.seed.withValues(alpha: 0.25), width: 1.0),
                    ),
                    child: Icon(Icons.copy_rounded, size: 16.sp, color: AppColors.seed),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          const Divider(height: 1, color: AppColors.borderLight),
          SizedBox(height: 10.h),

          // Bank Detail Fields
          if ((bank.accountHolder ?? '').isNotEmpty)
            _buildBankFieldRow(context, 'Account Name', bank.accountHolder!),
          if ((bank.accountNumber ?? '').isNotEmpty)
            _buildBankFieldRow(context, 'Account Number', bank.accountNumber!, isBold: true),
          if ((bank.routingNumber ?? '').isNotEmpty)
            _buildBankFieldRow(context, 'Routing Number', bank.routingNumber!),
          if ((bank.branch ?? '').isNotEmpty)
            _buildBankFieldRow(context, 'Branch', bank.branch!),
        ],
      ),
    );
  }

  Widget _buildBankFieldRow(
    BuildContext context,
    String label,
    String value, {
    bool isBold = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.h),
      child: Row(
        children: [
          Text(
            '$label:',
            style: GoogleFonts.montserrat(
              fontSize: 12.sp,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.montserrat(
                fontSize: 12.sp,
                color: AppColors.textPrimary,
                fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          GestureDetector(
            onTap: () => _copyToClipboard(context, value, label),
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: EdgeInsets.all(5.w),
              decoration: BoxDecoration(
                color: AppColors.scaffoldBg,
                borderRadius: BorderRadius.circular(6.r),
                border: Border.all(color: AppColors.borderLight, width: 1.0),
              ),
              child: Icon(Icons.copy_rounded, size: 13.sp, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentInstructionsCard() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.seedLightest,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.seed.withValues(alpha: 0.25), width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 6.w,
                height: 6.w,
                decoration: const BoxDecoration(color: AppColors.seed, shape: BoxShape.circle),
              ),
              SizedBox(width: 6.w),
              Text(
                'Payment Instructions',
                style: GoogleFonts.montserrat(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            'Transfer the booking amount to any bank account above and keep the receipt. Our team will verify and send your ticket within 24 hours.',
            style: GoogleFonts.montserrat(
              fontSize: 11.sp,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
