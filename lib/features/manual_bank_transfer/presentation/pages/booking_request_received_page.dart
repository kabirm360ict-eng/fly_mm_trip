import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/utilities/amount_formatter.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../bloc/manual_bank_transfer_bloc.dart';
import '../bloc/manual_bank_transfer_event.dart';
import '../bloc/manual_bank_transfer_state.dart';

class BookingRequestReceivedArgs {
  final String invoiceId;
  final String? invoiceNumber;
  final double payableAmount;
  final String? bookingRef;
  final dynamic bookingId;

  const BookingRequestReceivedArgs({required this.invoiceId, this.invoiceNumber, required this.payableAmount, this.bookingRef, this.bookingId});
}

class BookingRequestReceivedPage extends StatelessWidget {
  final BookingRequestReceivedArgs args;

  const BookingRequestReceivedPage({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ManualBankTransferBloc>(),
      child: _BookingRequestReceivedView(args: args),
    );
  }
}

class _BookingRequestReceivedView extends StatefulWidget {
  final BookingRequestReceivedArgs args;

  const _BookingRequestReceivedView({required this.args});

  @override
  State<_BookingRequestReceivedView> createState() => _BookingRequestReceivedViewState();
}

class _BookingRequestReceivedViewState extends State<_BookingRequestReceivedView> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _bankNameController;
  late final TextEditingController _amountController;
  late final TextEditingController _invoiceIdController;
  late final TextEditingController _dateController;

  String? _selectedAccountNumber;
  String? _selectedAccountName;
  File? _receiptFile;
  bool _isSlipSubmitted = false;

  final List<Map<String, String>> _availableBankAccounts = [
    {'bankName': 'INDIAN STATE BANK', 'accountNumber': '2524 2524 3534 2325', 'branch': 'SANIA AIR - Gulshan Branch (G-1)', 'code': 'ISB'},
    {'bankName': 'Standard Chartered Bank', 'accountNumber': '01700453701', 'branch': 'Fly MM Trip - Dhanmondi Branch', 'code': 'SCB'},
  ];

  @override
  void initState() {
    super.initState();
    _bankNameController = TextEditingController();
    _amountController = TextEditingController(text: widget.args.payableAmount.round().toString());
    _invoiceIdController = TextEditingController(text: widget.args.invoiceId);
    _dateController = TextEditingController(text: DateFormat('dd/MM/yyyy').format(DateTime.now()));
  }

  @override
  void dispose() {
    _bankNameController.dispose();
    _amountController.dispose();
    _invoiceIdController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  void _selectBankAccount(Map<String, String> account) {
    setState(() {
      _bankNameController.text = account['bankName'] ?? '';
      _selectedAccountNumber = account['accountNumber'];
      _selectedAccountName = account['branch'];
    });
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Account number "$text" copied!'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
      ),
    );
  }

  Future<void> _pickReceiptImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked != null) {
      setState(() {
        _receiptFile = File(picked.path);
      });
    }
  }

  Future<void> _pickTransferDate() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 7)),
    );
    if (pickedDate != null) {
      setState(() {
        _dateController.text = DateFormat('dd/MM/yyyy').format(pickedDate);
      });
    }
  }

  String _formatDateForApi(String ddmmyyyy) {
    if (ddmmyyyy.isEmpty) return DateFormat('yyyy-MM-dd').format(DateTime.now());
    final parts = ddmmyyyy.split('/');
    if (parts.length == 3) {
      return '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}';
    }
    return ddmmyyyy;
  }

  void _submitTransfer() {
    if (_formKey.currentState?.validate() != true) {
      return;
    }
    if (_receiptFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please upload your bank payment slip or receipt image.'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
        ),
      );
      return;
    }

    context.read<ManualBankTransferBloc>().add(
      SubmitManualBankTransferEvent(
        invoiceId: _invoiceIdController.text.trim(),
        amount: _amountController.text.trim(),
        bankName: _bankNameController.text.trim(),
        accountNumber: _selectedAccountNumber?.replaceAll(' ', '').trim(),
        accountName: _selectedAccountName?.trim(),
        transferDate: _formatDateForApi(_dateController.text.trim()),
        receiptFilePath: _receiptFile!.path,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String invoiceNumberStr = widget.args.invoiceNumber != null && widget.args.invoiceNumber!.isNotEmpty
        ? widget.args.invoiceNumber!
        : 'ATIC-${widget.args.invoiceId.padLeft(7, '0')}';

    return BlocConsumer<ManualBankTransferBloc, ManualBankTransferState>(
      listener: (context, state) {
        if (state is ManualBankTransferSuccessState) {
          setState(() {
            _isSlipSubmitted = true;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.response.message ?? 'Bank transfer slip submitted successfully!'),
              backgroundColor: const Color(0xFF2E7D32),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
            ),
          );
        } else if (state is ManualBankTransferFailureState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Submission failed: ${state.message}'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
            ),
          );
        }
      },
      builder: (context, state) {
        final bool isLoading = state is ManualBankTransferLoadingState;

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false);
          },
          child: Scaffold(
            backgroundColor: const Color(0xFFF6F8FA),
            appBar: const CustomAppBar(title: 'Booking Confirmation'),
            body: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── Card 1: Booking Request Received! ──
                    _buildBookingReceivedCard(invoiceNumberStr),
                    SizedBox(height: 16.h),

                    // ── Card 2: Pay via Manual Bank Transfer (Image 4 / Image 5) ──
                    _buildManualTransferCard(isLoading),
                    SizedBox(height: 16.h),

                    // ── Bottom Cards: Contact Support & Quick Navigation ──
                    _buildSupportAndNavigationCards(),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBookingReceivedCard(String invoiceNumberStr) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          Container(
            width: 54.w,
            height: 54.w,
            decoration: const BoxDecoration(color: Color(0xFFE8F5E9), shape: BoxShape.circle),
            child: Icon(Icons.check_rounded, color: const Color(0xFF2E7D32), size: 32.sp),
          ),
          SizedBox(height: 14.h),
          Text(
            'Booking Request Received!',
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black87, letterSpacing: -0.2),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            'Your flight reservation request has been submitted. Please complete the bank transfer below or contact Fly MM Trip support.',
            style: TextStyle(fontSize: 11.5.sp, color: Colors.grey.shade600, height: 1.4),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.h),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFEBF3FC),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: const Color(0xFFCFE2F9)),
                ),
                child: Text(
                  'Invoice: $invoiceNumberStr',
                  style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E65B8)),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFEBF8EE),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: const Color(0xFFD0EFD7)),
                ),
                child: Text(
                  'Payable: ৳${amountFormatter(widget.args.payableAmount.round())}',
                  style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1F873D)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildManualTransferCard(bool isLoading) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      padding: EdgeInsets.all(18.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 36.w,
                height: 36.w,
                decoration: const BoxDecoration(color: Color(0xFFE8F5E9), shape: BoxShape.circle),
                child: Icon(Icons.account_balance_outlined, color: const Color(0xFF2E7D32), size: 18.sp),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  'Pay via Manual Bank Transfer',
                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
              ),
              if (_isSlipSubmitted) ...[
                SizedBox(width: 6.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: const Color(0xFFC8E6C9)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_rounded, size: 12.sp, color: const Color(0xFF2E7D32)),
                      SizedBox(width: 4.w),
                      Text(
                        'Transfer Slip Submitted',
                        style: TextStyle(fontSize: 9.5.sp, fontWeight: FontWeight.bold, color: const Color(0xFF2E7D32)),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          Padding(
            padding: EdgeInsets.only(left: 46.w, top: 2.h),
            child: Text(
              'Deposit to any of our bank accounts and submit your receipt here',
              style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade500),
            ),
          ),

          // Content: Form (Image 4) OR Success State (Image 5)
          if (_isSlipSubmitted) _buildSubmittedSuccessState() else _buildTransferForm(isLoading),
        ],
      ),
    );
  }

  Widget _buildTransferForm(bool isLoading) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 20.h),

          // Select Bank Account Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Select Bank Account',
                style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              Text(
                'Click to select & auto-fill',
                style: TextStyle(fontSize: 10.5.sp, color: Colors.grey.shade500),
              ),
            ],
          ),
          SizedBox(height: 10.h),

          // Bank Account Cards
          ..._availableBankAccounts.map((account) {
            final isSelected = _bankNameController.text == account['bankName'];
            return GestureDetector(
              onTap: () => _selectBankAccount(account),
              child: Container(
                margin: EdgeInsets.only(bottom: 10.h),
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFF1F8F3) : const Color(0xFFFAFAFA),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: isSelected ? const Color(0xFF2E7D32) : Colors.grey.shade300, width: isSelected ? 1.5 : 1.0),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36.w,
                      height: 36.w,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Center(
                        child: Icon(Icons.account_balance_rounded, size: 20.sp, color: isSelected ? const Color(0xFF2E7D32) : Colors.grey.shade600),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            account['bankName'] ?? '',
                            style: TextStyle(
                              fontSize: 12.5.sp,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? const Color(0xFF2E7D32) : Colors.black87,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            account['accountNumber'] ?? '',
                            style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: Colors.black87, letterSpacing: 0.5),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            account['branch'] ?? '',
                            style: TextStyle(fontSize: 10.sp, color: Colors.grey.shade500),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.copy_rounded, size: 16.sp, color: Colors.grey.shade600),
                      onPressed: () => _copyToClipboard(account['accountNumber'] ?? ''),
                      tooltip: 'Copy Account Number',
                      splashRadius: 18.r,
                    ),
                  ],
                ),
              ),
            );
          }),

          SizedBox(height: 12.h),
          Divider(color: Colors.grey.shade200),
          SizedBox(height: 12.h),

          // Section Title
          Text(
            'PAYMENT DETAILS & RECEIPT UPLOAD',
            style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: Colors.grey.shade600, letterSpacing: 0.5),
          ),
          SizedBox(height: 14.h),

          // Bank Name Field
          _buildFormFieldLabel('Bank Name *'),
          DropdownButtonFormField<String>(
            key: ValueKey(_bankNameController.text),
            initialValue: _bankNameController.text.isNotEmpty ? _bankNameController.text : null,
            decoration: _inputDecoration(hintText: 'Select Deposited Bank'),
            items: [
              ..._availableBankAccounts.map((a) => DropdownMenuItem(value: a['bankName'], child: Text(a['bankName'] ?? ''))),
              const DropdownMenuItem(value: 'Islami Bank Bangladesh', child: Text('Islami Bank Bangladesh')),
              const DropdownMenuItem(value: 'Dutch Bangla Bank', child: Text('Dutch Bangla Bank')),
              const DropdownMenuItem(value: 'Eastern Bank', child: Text('Eastern Bank')),
              const DropdownMenuItem(value: 'City Bank', child: Text('City Bank')),
              const DropdownMenuItem(value: 'BRAC Bank', child: Text('BRAC Bank')),
            ],
            onChanged: (val) {
              if (val != null) {
                setState(() {
                  _bankNameController.text = val;
                  final match = _availableBankAccounts.firstWhere((a) => a['bankName'] == val, orElse: () => {});
                  if (match.isNotEmpty) {
                    _selectedAccountNumber = match['accountNumber'];
                    _selectedAccountName = match['branch'];
                  }
                });
              }
            },
            validator: (val) => val == null || val.isEmpty ? 'Please select a bank' : null,
          ),
          SizedBox(height: 12.h),

          // Amount Paid (BDT) Field
          _buildFormFieldLabel('Amount Paid (BDT) *'),
          TextFormField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: _inputDecoration(hintText: '31385'),
            validator: (val) => val == null || val.trim().isEmpty ? 'Please enter amount paid' : null,
          ),
          SizedBox(height: 12.h),

          // Invoice ID / Number Field
          _buildFormFieldLabel('Invoice ID / Number *'),
          TextFormField(
            controller: _invoiceIdController,
            decoration: _inputDecoration(hintText: '38'),
            validator: (val) => val == null || val.trim().isEmpty ? 'Please enter invoice ID' : null,
          ),
          SizedBox(height: 12.h),

          // Transfer Date Field
          _buildFormFieldLabel('Transfer Date *'),
          TextFormField(
            controller: _dateController,
            readOnly: true,
            onTap: _pickTransferDate,
            decoration: _inputDecoration(hintText: '25/10/2026', suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18)),
            validator: (val) => val == null || val.trim().isEmpty ? 'Please select transfer date' : null,
          ),
          SizedBox(height: 14.h),

          // Upload Payment Slip / Deposit Receipt
          _buildFormFieldLabel('Upload Payment Slip / Deposit Receipt *'),
          GestureDetector(
            onTap: _pickReceiptImage,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              decoration: BoxDecoration(
                color: _receiptFile != null ? const Color(0xFFF1F8F3) : const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: _receiptFile != null ? const Color(0xFF2E7D32) : Colors.grey.shade300, width: 1.2),
              ),
              child: _receiptFile == null
                  ? Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Click to upload bank transfer slip or deposit document (PNG, JPG, JPEG)...',
                            style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade500),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Icon(Icons.cloud_upload_outlined, size: 22.sp, color: Colors.grey.shade500),
                      ],
                    )
                  : Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6.r),
                          child: Image.file(_receiptFile!, width: 44.w, height: 44.w, fit: BoxFit.cover),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _receiptFile!.path.split('/').last,
                                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                '${(_receiptFile!.lengthSync() / 1024).toStringAsFixed(1)} KB • Image ready to upload',
                                style: TextStyle(fontSize: 10.sp, color: const Color(0xFF2E7D32)),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, color: Colors.red),
                          onPressed: () {
                            setState(() {
                              _receiptFile = null;
                            });
                          },
                        ),
                      ],
                    ),
            ),
          ),
          SizedBox(height: 20.h),

          // Submit Button
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton.icon(
              onPressed: isLoading ? null : _submitTransfer,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                elevation: 0,
              ),
              icon: isLoading
                  ? SizedBox(
                      width: 18.w,
                      height: 18.w,
                      child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Icon(Icons.upload_rounded, color: Colors.white),
              label: Text(
                isLoading ? 'Submitting...' : 'Submit Bank Transfer',
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmittedSuccessState() {
    return Column(
      children: [
        SizedBox(height: 28.h),
        Container(
          width: 58.w,
          height: 58.w,
          decoration: const BoxDecoration(color: Color(0xFFE8F5E9), shape: BoxShape.circle),
          child: Icon(Icons.check_rounded, color: const Color(0xFF2E7D32), size: 34.sp),
        ),
        SizedBox(height: 16.h),
        Text(
          'Bank Transfer Slip Submitted Successfully!',
          style: TextStyle(fontSize: 15.5.sp, fontWeight: FontWeight.bold, color: Colors.black87, letterSpacing: -0.2),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 8.h),
        Text(
          'Our verification team will review your payment slip and issue your tickets shortly.',
          style: TextStyle(fontSize: 11.5.sp, color: Colors.grey.shade600, height: 1.4),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 24.h),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: SizedBox(
                height: 44.h,
                child: ElevatedButton(
                  onPressed: () {
                    if (widget.args.bookingId != null) {
                      Navigator.pushNamed(context, AppRoutes.singleFlightBookingScreen, arguments: widget.args.bookingId);
                    } else {
                      Navigator.pushNamed(context, AppRoutes.invoiceDetailsScreen, arguments: widget.args.invoiceId);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                    elevation: 0,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'View Transfer Status',
                          style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(width: 4.w),
                        Icon(Icons.arrow_forward_rounded, size: 15.sp),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 44.h,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.flightBookingListScreen);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black87,
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'My Bookings',
                      style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
      ],
    );
  }

  Widget _buildSupportAndNavigationCards() {
    return Column(
      children: [
        // Contact Support Card
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.support_agent_rounded, size: 18.sp, color: AppColors.seed),
                  SizedBox(width: 8.w),
                  Text(
                    'Contact Support',
                    style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              InkWell(
                onTap: () => launchUrl(Uri.parse('mailto:support@aabrootravels.com')),
                child: Row(
                  children: [
                    Icon(Icons.mail_outline_rounded, size: 14.sp, color: Colors.grey.shade500),
                    SizedBox(width: 8.w),
                    Text(
                      'support@aabrootravels.com',
                      style: TextStyle(fontSize: 11.5.sp, color: Colors.grey.shade700),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 6.h),
              InkWell(
                onTap: () => launchUrl(Uri.parse('tel:09617881182')),
                child: Row(
                  children: [
                    Icon(Icons.phone_outlined, size: 14.sp, color: Colors.grey.shade500),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        '09617881182, 02223311882, 01901929600',
                        style: TextStyle(fontSize: 11.5.sp, color: Colors.grey.shade700),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),

        // Quick Navigation Card
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: const Color(0xFFFBF8F2),
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: const Color(0xFFEFE8DA)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quick Navigation',
                style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              SizedBox(height: 10.h),
              Row(
                children: [
                  Expanded(
                    child: _buildNavChip(
                      icon: Icons.airplane_ticket_outlined,
                      label: 'My Bookings',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.flightBookingListScreen),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: _buildNavChip(
                      icon: Icons.receipt_long_outlined,
                      label: 'Money Receipts',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.moneyReceiptListPage),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: _buildNavChip(
                      icon: Icons.account_balance_outlined,
                      label: 'Bank Transfers',
                      onTap: () {
                        if (widget.args.bookingId != null) {
                          Navigator.pushNamed(context, AppRoutes.singleFlightBookingScreen, arguments: widget.args.bookingId);
                        } else {
                          Navigator.pushNamed(context, AppRoutes.flightBookingListScreen);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNavChip({required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          children: [
            Icon(icon, size: 16.sp, color: Colors.black87),
            SizedBox(height: 4.h),
            Text(
              label,
              style: TextStyle(fontSize: 9.5.sp, fontWeight: FontWeight.w600, color: Colors.black87),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormFieldLabel(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Text(
        text,
        style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w600, color: Colors.black87),
      ),
    );
  }

  InputDecoration _inputDecoration({required String hintText, Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(fontSize: 12.sp, color: Colors.grey.shade400),
      suffixIcon: suffixIcon,
      isDense: true,
      contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      filled: true,
      fillColor: Colors.white,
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
        borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.r),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }
}
