import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:fly_mm_trip/features/booking_support/presentation/bloc/create_support_booking_bloc.dart';
import 'package:fly_mm_trip/features/flight_booking_history/domain/entities/get_single_flight_booking_entities.dart';

class BookingSupportDialog extends StatefulWidget {
  final GetSingleFlightBookingDataEntities data;

  const BookingSupportDialog({super.key, required this.data});

  @override
  State<BookingSupportDialog> createState() => _BookingSupportDialogState();
}

class _BookingSupportDialogState extends State<BookingSupportDialog> {
  final TextEditingController _messageController = TextEditingController();
  final ValueNotifier<String?> _selectedSupportType = ValueNotifier<String?>(null);
  final ValueNotifier<PlatformFile?> _selectedFile = ValueNotifier<PlatformFile?>(null);
  late final ValueNotifier<Set<int>> _selectedTravelerIndices;

  static const List<String> _supportTypes = [
    'Booking Time Limit',
    'Meal Request',
    'Date Change',
    'Refund',
    'Add Wheel Chair',
    'Add VIP/CIP/MASS',
    'Add Frequent Flyer',
    'Seat Assign Request',
    'Air Ticket Copy',
    'Split PNR',
    'Extra Baggage',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    final travelers = widget.data.traveler ?? [];
    _selectedTravelerIndices = ValueNotifier<Set<int>>({for (int i = 0; i < travelers.length; i++) i});
  }

  @override
  void dispose() {
    _messageController.dispose();
    _selectedSupportType.dispose();
    _selectedFile.dispose();
    _selectedTravelerIndices.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'pdf', 'doc', 'docx']);
      if (result != null && result.files.isNotEmpty) {
        _selectedFile.value = result.files.first;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick file: $e'),
            backgroundColor: AppColors.seed,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          ),
        );
      }
    }
  }

  void _showSupportTypeBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) {
        return Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(bottomSheetContext).size.height * 0.8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 20, offset: const Offset(0, -4))],
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Grab handle
                SizedBox(height: 12.h),
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2.r)),
                  ),
                ),
                SizedBox(height: 12.h),
                // Header
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Select Support Type',
                        style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      IconButton(
                        icon: Icon(Icons.close_rounded, size: 20.sp, color: Colors.grey.shade600),
                        onPressed: () => Navigator.of(bottomSheetContext).pop(),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: Colors.grey.shade200),
                // List of support types
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
                    itemCount: _supportTypes.length,
                    separatorBuilder: (context, index) => Divider(height: 1, color: Colors.grey.shade100),
                    itemBuilder: (context, index) {
                      final type = _supportTypes[index];
                      final isSelected = _selectedSupportType.value == type;

                      return InkWell(
                        onTap: () {
                          _selectedSupportType.value = type;
                          Navigator.of(bottomSheetContext).pop();
                        },
                        borderRadius: BorderRadius.circular(10.r),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.seed.withValues(alpha: 0.06) : Colors.transparent,
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Row(
                            children: [
                              Icon(_getSupportTypeIcon(type), size: 18.sp, color: isSelected ? AppColors.seed : Colors.grey.shade600),
                              SizedBox(width: 14.w),
                              Expanded(
                                child: Text(
                                  type,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                    color: isSelected ? AppColors.seed : Colors.black87,
                                  ),
                                ),
                              ),
                              if (isSelected)
                                Icon(Icons.check_circle_rounded, size: 18.sp, color: AppColors.seed)
                              else
                                Icon(Icons.circle_outlined, size: 18.sp, color: Colors.grey.shade300),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 8.h),
              ],
            ),
          ),
        );
      },
    );
  }

  IconData _getSupportTypeIcon(String type) {
    switch (type) {
      case 'Booking Time Limit':
        return Icons.access_time_rounded;
      case 'Meal Request':
        return Icons.restaurant_rounded;
      case 'Date Change':
        return Icons.calendar_month_rounded;
      case 'Refund':
        return Icons.currency_exchange_rounded;
      case 'Add Wheel Chair':
        return Icons.accessible_rounded;
      case 'Add VIP/CIP/MASS':
        return Icons.stars_rounded;
      case 'Add Frequent Flyer':
        return Icons.card_membership_rounded;
      case 'Seat Assign Request':
        return Icons.airline_seat_recline_extra_rounded;
      case 'Air Ticket Copy':
        return Icons.receipt_long_rounded;
      case 'Split PNR':
        return Icons.call_split_rounded;
      case 'Extra Baggage':
        return Icons.luggage_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }

  void _onSubmit() {
    final supportType = _selectedSupportType.value;
    if (supportType == null || supportType.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a support type'),
          backgroundColor: AppColors.seed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        ),
      );
      return;
    }

    final travelers = widget.data.traveler ?? [];
    final selectedIndices = _selectedTravelerIndices.value;
    if (travelers.isNotEmpty && selectedIndices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select at least one passenger ticket'),
          backgroundColor: AppColors.seed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        ),
      );
      return;
    }

    final message = _messageController.text.trim();
    if (message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter your message'),
          backgroundColor: AppColors.seed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        ),
      );
      return;
    }

    final List<Map<String, dynamic>> tickets = [];
    for (final index in selectedIndices) {
      if (index < travelers.length) {
        final t = travelers[index];
        tickets.add({'traveler_id': t.id, 'ticket_number': t.ticketNumber?.toString() ?? ''});
      }
    }

    final body = <String, dynamic>{
      'booking_id': widget.data.id.toString(),
      'support_type': supportType,
      'message': message,
      'ticket_number': jsonEncode(tickets),
    };

    final file = _selectedFile.value;
    final Map<String, String>? files = (file?.path != null && file!.path!.isNotEmpty) ? {'file': file.path!} : null;

    context.read<CreateSupportBookingBloc>().add(SubmitCreateSupportBookingEvent(body: body, files: files));
  }

  @override
  Widget build(BuildContext context) {
    final travelers = widget.data.traveler ?? [];
    final issuingAirline =
        widget.data.segment?.firstOrNull?.airlineCode?.toString() ?? widget.data.segment?.firstOrNull?.airline?.toString() ?? '';

    return BlocConsumer<CreateSupportBookingBloc, CreateSupportBookingState>(
      listener: (context, state) {
        if (state is CreateSupportBookingSuccessState) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle_outline_rounded, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(child: Text(state.responseEntities.message?.toString() ?? 'Support request submitted successfully!')),
                ],
              ),
              backgroundColor: const Color(0xFF2E7D32),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
          );
        } else if (state is CreateSupportBookingFailureState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error_outline_rounded, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(child: Text(state.message)),
                ],
              ),
              backgroundColor: Colors.red.shade700,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is CreateSupportBookingLoadingState;

        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
          child: Container(
            constraints: BoxConstraints(maxWidth: 500.w, maxHeight: MediaQuery.of(context).size.height * 0.88),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 30, offset: const Offset(0, 10))],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Top Title Bar
                  Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 16.h, 12.w, 14.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Booking Support',
                          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black87, letterSpacing: 0.3),
                        ),
                        IconButton(
                          icon: Icon(Icons.close_rounded, size: 22.sp, color: Colors.grey.shade500),
                          onPressed: isLoading ? null : () => Navigator.of(context).pop(),
                          visualDensity: VisualDensity.compact,
                          splashRadius: 20.r,
                        ),
                      ],
                    ),
                  ),

                  // Subtle pinkish-red accent separator as seen in web screenshot
                  Container(height: 1.5.h, color: const Color(0xFFFFECEB)),

                  // Scrollable Body Content
                  Flexible(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Support Type Section
                          _buildFieldLabel('Support Type', isRequired: true),
                          SizedBox(height: 6.h),
                          ValueListenableBuilder<String?>(
                            valueListenable: _selectedSupportType,
                            builder: (context, selectedType, _) {
                              return InkWell(
                                onTap: isLoading ? null : _showSupportTypeBottomSheet,
                                borderRadius: BorderRadius.circular(8.r),
                                child: Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8.r),
                                    border: Border.all(color: Colors.grey.shade300),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          selectedType ?? 'Select type',
                                          style: TextStyle(
                                            fontSize: 13.sp,
                                            fontWeight: selectedType != null ? FontWeight.w600 : FontWeight.normal,
                                            color: selectedType != null ? Colors.black87 : Colors.grey.shade500,
                                          ),
                                        ),
                                      ),
                                      Icon(Icons.keyboard_arrow_down_rounded, size: 20.sp, color: Colors.grey.shade500),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                          SizedBox(height: 18.h),

                          // 2. Issue Ticket List Section
                          _buildFieldLabel('Issue Ticket List', isRequired: false),
                          SizedBox(height: 8.h),
                          _buildTicketListTable(travelers, issuingAirline, isLoading),
                          SizedBox(height: 18.h),

                          // 3. Message Section
                          _buildFieldLabel('Message', isRequired: true),
                          SizedBox(height: 6.h),
                          TextField(
                            controller: _messageController,
                            enabled: !isLoading,
                            maxLines: 4,
                            style: TextStyle(fontSize: 13.sp, color: Colors.black87),
                            decoration: InputDecoration(
                              hintText: 'Enter your message',
                              hintStyle: TextStyle(fontSize: 13.sp, color: Colors.grey.shade400),
                              contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                              filled: true,
                              fillColor: Colors.white,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                                borderSide: BorderSide(color: Colors.grey.shade300),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                                borderSide: const BorderSide(color: AppColors.seed, width: 1.5),
                              ),
                            ),
                          ),
                          SizedBox(height: 18.h),

                          // 4. Attachment Section
                          _buildFieldLabel('Attachment', isRequired: false),
                          SizedBox(height: 6.h),
                          _buildAttachmentPicker(isLoading),
                          SizedBox(height: 10.h),
                        ],
                      ),
                    ),
                  ),

                  // Bottom Action Buttons (Close & Submit)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(top: BorderSide(color: Colors.grey.shade200)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Close Button
                        OutlinedButton(
                          onPressed: isLoading ? null : () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.grey.shade300),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
                          ),
                          child: Text(
                            'Close',
                            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        // Submit Button
                        FilledButton(
                          onPressed: isLoading ? null : _onSubmit,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFB70014),
                            disabledBackgroundColor: const Color(0xFFB70014).withValues(alpha: 0.6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                            padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 10.h),
                          ),
                          child: isLoading
                              ? SizedBox(
                                  width: 18.w,
                                  height: 18.w,
                                  child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : Text(
                                  'Submit',
                                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFieldLabel(String label, {bool isRequired = false}) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700, color: Colors.black87),
        ),
        if (isRequired) ...[
          SizedBox(width: 3.w),
          Text(
            '*',
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: Colors.red.shade600),
          ),
        ],
      ],
    );
  }

  Widget _buildTicketListTable(List<TravelerEntities> travelers, String issuingAirline, bool isLoading) {
    if (travelers.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Text(
          'No traveler information available.',
          style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          // Table Header
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.vertical(top: Radius.circular(9.r)),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Text(
                    'Pax Name',
                    style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: Colors.grey.shade700),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Issuing Airline',
                    style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: Colors.grey.shade700),
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Center(
                    child: Text(
                      'Ticket Number',
                      style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: Colors.grey.shade700),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: Colors.grey.shade200),

          // Table Rows with ValueListenableBuilder
          ValueListenableBuilder<Set<int>>(
            valueListenable: _selectedTravelerIndices,
            builder: (context, selectedIndices, _) {
              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: travelers.length,
                separatorBuilder: (context, index) => Divider(height: 1, color: Colors.grey.shade100),
                itemBuilder: (context, index) {
                  final traveler = travelers[index];
                  final isChecked = selectedIndices.contains(index);

                  final firstName = traveler.firstName?.toString() ?? '';
                  final lastName = traveler.lastName?.toString() ?? '';
                  final paxName = '$firstName $lastName'.trim();
                  final displayName = paxName.isNotEmpty ? paxName : 'Traveler ${index + 1}';

                  return InkWell(
                    onTap: isLoading
                        ? null
                        : () {
                            final updated = Set<int>.from(_selectedTravelerIndices.value);
                            if (isChecked) {
                              updated.remove(index);
                            } else {
                              updated.add(index);
                            }
                            _selectedTravelerIndices.value = updated;
                          },
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 5,
                            child: Text(
                              displayName,
                              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w500, color: Colors.black87),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              issuingAirline,
                              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w500, color: Colors.black87),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (traveler.ticketNumber != null && traveler.ticketNumber.toString().isNotEmpty) ...[
                                  Flexible(
                                    child: Text(
                                      traveler.ticketNumber.toString(),
                                      style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade700),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  SizedBox(width: 6.w),
                                ],
                                // Custom green check box matching web design
                                Container(
                                  width: 18.w,
                                  height: 18.w,
                                  decoration: BoxDecoration(
                                    color: isChecked ? const Color(0xFF52C41A) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(4.r),
                                    border: Border.all(color: isChecked ? const Color(0xFF52C41A) : Colors.grey.shade400, width: 1.5),
                                  ),
                                  child: isChecked ? Icon(Icons.check_rounded, size: 14.sp, color: Colors.white) : null,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAttachmentPicker(bool isLoading) {
    return ValueListenableBuilder<PlatformFile?>(
      valueListenable: _selectedFile,
      builder: (context, selectedFile, _) {
        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            children: [
              // Choose File Badge
              InkWell(
                onTap: isLoading ? null : _pickFile,
                borderRadius: BorderRadius.circular(6.r),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(6.r),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Text(
                    'Choose File',
                    style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: Colors.black87),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              // File Name Display
              Expanded(
                child: InkWell(
                  onTap: isLoading ? null : _pickFile,
                  child: Text(
                    selectedFile != null ? selectedFile.name : 'No file chosen',
                    style: TextStyle(fontSize: 12.sp, color: selectedFile != null ? Colors.black87 : Colors.grey.shade500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              // Remove File Button
              if (selectedFile != null)
                IconButton(
                  icon: Icon(Icons.close_rounded, size: 16.sp, color: Colors.red.shade600),
                  onPressed: isLoading
                      ? null
                      : () {
                          _selectedFile.value = null;
                        },
                  visualDensity: VisualDensity.compact,
                  splashRadius: 16.r,
                ),
            ],
          ),
        );
      },
    );
  }
}
