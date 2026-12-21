import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../domain/entities/get_booking_support_details_entities.dart';
import '../bloc/booking_support_details_bloc.dart';
import '../bloc/send_message_bloc.dart';

class BookingSupportDetailsPage extends StatefulWidget {
  final dynamic id;

  const BookingSupportDetailsPage({super.key, this.id});

  @override
  State<BookingSupportDetailsPage> createState() => _BookingSupportDetailsPageState();
}

class _BookingSupportDetailsPageState extends State<BookingSupportDetailsPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<PlatformFile?> _selectedFile = ValueNotifier(null);
  final ValueNotifier<List<MessageDataEntities>> _localMessages = ValueNotifier([]);

  // Bubble color matching the reference design
  static const Color _userBubbleColor = Color(0xFF5AB600);

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  void _fetchDetails() {
    if (widget.id != null) {
      context.read<BookingSupportDetailsBloc>().add(GetBookingSupportDetailsEvent(widget.id));
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _selectedFile.dispose();
    _localMessages.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
      Future.delayed(const Duration(milliseconds: 150), () {
        if (mounted && _scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      });
    });
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'pdf', 'doc', 'docx'],
      );
      if (result != null && result.files.isNotEmpty) {
        _selectedFile.value = result.files.first;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick file: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          ),
        );
      }
    }
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    final currentSelectedFile = _selectedFile.value;
    if (text.isEmpty && currentSelectedFile == null) return;

    final targetId =
        widget.id ??
        (context.read<BookingSupportDetailsBloc>().state is BookingSupportDetailsSuccessState
            ? (context.read<BookingSupportDetailsBloc>().state as BookingSupportDetailsSuccessState).bookingSupportDetailsEntities.data?.id
            : null);

    if (targetId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Support ticket ID is missing'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        ),
      );
      return;
    }

    final filePath = currentSelectedFile?.path;
    final fileExt = currentSelectedFile?.extension;

    List<AttachmentEntities>? attachments;
    if (filePath != null) {
      attachments = [AttachmentEntities(type: fileExt ?? 'image', file: filePath)];
    }

    final newMessage = MessageDataEntities(
      id: DateTime.now().millisecondsSinceEpoch,
      message: text.isNotEmpty ? text : null,
      attachment: attachments,
      sender: 'User',
      createdAt: DateTime.now(),
    );

    _localMessages.value = [..._localMessages.value, newMessage];
    _messageController.clear();
    _selectedFile.value = null;

    _scrollToBottom();

    // Call Send Message API
    final Map<String, dynamic>? body = text.isNotEmpty ? {'message': text} : null;

    final Map<String, String>? files = filePath != null ? {'file': filePath} : null;

    context.read<SendMessageBloc>().add(SubmitSendMessageEvent(id: targetId, body: body, files: files));
  }

  String _formatDate(dynamic date) {
    if (date == null) return '';
    if (date is DateTime) {
      return DateFormat('dd MMM yyyy').format(date.toLocal());
    }
    final str = date.toString().trim();
    if (str.isEmpty || str.toLowerCase() == 'null') return '';
    final parsed = DateTime.tryParse(str);
    if (parsed != null) {
      return DateFormat('dd MMM yyyy').format(parsed.toLocal());
    }
    return str;
  }

  String _formatDateTime(dynamic date) {
    if (date == null) return '';
    if (date is DateTime) {
      return DateFormat('dd MMM yyyy, HH:mm').format(date.toLocal());
    }
    final str = date.toString().trim();
    if (str.isEmpty || str.toLowerCase() == 'null') return '';
    final parsed = DateTime.tryParse(str);
    if (parsed != null) {
      return DateFormat('dd MMM yyyy, HH:mm').format(parsed.toLocal());
    }
    return str;
  }

  String _getFullUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    final base = AppUrls.imageBaseUrl.endsWith('/')
        ? AppUrls.imageBaseUrl.substring(0, AppUrls.imageBaseUrl.length - 1)
        : AppUrls.imageBaseUrl;
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return '$base/$cleanPath';
  }

  bool _isImageFile(String? path, String? type) {
    if (path == null && type == null) return false;
    final clean = (path ?? type ?? '').toLowerCase();
    return clean.endsWith('.png') ||
        clean.endsWith('.jpg') ||
        clean.endsWith('.jpeg') ||
        clean.endsWith('.webp') ||
        clean.endsWith('.gif') ||
        clean.contains('image');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 18.r, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Support Details',
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, size: 22.r, color: Colors.black87),
            onPressed: _fetchDetails,
            tooltip: 'Refresh',
          ),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1.h),
          child: Container(color: const Color(0xFFE5E7EB), height: 1.h),
        ),
      ),
      body: SafeArea(
        child: MultiBlocListener(
          listeners: [
            BlocListener<BookingSupportDetailsBloc, BookingSupportDetailsState>(
              listener: (context, state) {
                if (state is BookingSupportDetailsSuccessState) {
                  _scrollToBottom();
                }
              },
            ),
            BlocListener<SendMessageBloc, SendMessageState>(
              listener: (context, state) {
                if (state is SendMessageSuccessState) {
                  _localMessages.value = [];
                  _fetchDetails();
                } else if (state is SendMessageFailureState) {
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
            ),
          ],
          child: BlocBuilder<BookingSupportDetailsBloc, BookingSupportDetailsState>(
            builder: (context, state) {
              if (state is BookingSupportDetailsLoadingState) {
                return Center(child: AppLoader.showLoadingWidget(context));
              }

              if (state is BookingSupportDetailsFailureState) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(24.r),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.error_outline_rounded, size: 48.r, color: Colors.red.shade400),
                        SizedBox(height: 12.h),
                        Text(
                          state.message,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14.sp, color: Colors.black87),
                        ),
                        SizedBox(height: 16.h),
                        ElevatedButton.icon(
                          onPressed: _fetchDetails,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Retry'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.seed,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (state is BookingSupportDetailsSuccessState) {
                final data = state.bookingSupportDetailsEntities.data;
                return _buildContent(data);
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent(GetbookingSupportDetailsDataEntities? data) {
    final pnr = data?.pnrCode?.toString().trim();
    final type = data?.supportType?.toString().trim();
    final openedDate = _formatDate(data?.createdAt);
    final status = data?.status?.toString().toLowerCase().trim() ?? '';
    final isClosed = status == 'closed';

    final titleParts = [
      if (pnr != null && pnr.isNotEmpty && pnr != 'null') pnr,
      if (type != null && type.isNotEmpty && type != 'null') type,
    ];
    final headerTitle = titleParts.isNotEmpty ? titleParts.join(' – ') : 'Support Request';

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                headerTitle,
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700, color: Colors.black87, letterSpacing: -0.2),
              ),
              if (openedDate.isNotEmpty || (data?.status != null && data!.status.toString().trim().isNotEmpty && data.status.toString().trim() != 'null')) ...[
                SizedBox(height: 4.h),
                Row(
                  children: [
                    if (openedDate.isNotEmpty)
                      Text(
                        'Opened $openedDate',
                        style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade600, fontWeight: FontWeight.w400),
                      ),
                    if (data?.status != null && data!.status.toString().trim().isNotEmpty && data.status.toString().trim() != 'null') ...[
                      if (openedDate.isNotEmpty) SizedBox(width: 8.w),
                      _buildStatusChip(data.status.toString()),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),

        // Message Thread Area
        Expanded(
          child: ValueListenableBuilder<List<MessageDataEntities>>(
            valueListenable: _localMessages,
            builder: (context, localMessages, _) {
              final List<MessageDataEntities> allMessages = [...?data?.messageData, ...localMessages];

              allMessages.sort((a, b) {
                if (a.createdAt != null && b.createdAt != null) {
                  return a.createdAt!.compareTo(b.createdAt!);
                }
                if (a.createdAt != null) return 1;
                if (b.createdAt != null) return -1;
                if (a.id != null && b.id != null) {
                  final aId = num.tryParse(a.id.toString()) ?? 0;
                  final bId = num.tryParse(b.id.toString()) ?? 0;
                  return aId.compareTo(bId);
                }
                return 0;
              });

              if (allMessages.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.chat_bubble_outline_rounded, size: 48.r, color: Colors.grey.shade300),
                      SizedBox(height: 10.h),
                      Text(
                        'No messages in this support ticket yet.',
                        style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                );
              }

              return ListView.separated(
                controller: _scrollController,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                itemCount: allMessages.length,
                separatorBuilder: (context, index) => SizedBox(height: 12.h),
                itemBuilder: (context, index) {
                  final message = allMessages[index];
                  return _buildMessageBubble(message);
                },
              );
            },
          ),
        ),

        // Bottom Input Area or Closed notice
        if (isClosed) _buildClosedTicketNotice() else _buildBottomInputBar(),
      ],
    );
  }

  Widget _buildStatusChip(String status) {
    final lower = status.toLowerCase();
    final isPending = lower == 'pending';
    final isClosed = lower == 'closed';

    Color bg = const Color(0xFFF1F3F5);
    Color fg = const Color(0xFF374151);

    if (isPending) {
      bg = const Color(0xFF52B022);
      fg = Colors.white;
    } else if (isClosed) {
      bg = const Color(0xFFE5E7EB);
      fg = const Color(0xFF4B5563);
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10.r)),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(fontSize: 9.5.sp, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }

  Widget _buildMessageBubble(MessageDataEntities msg) {
    final senderStr = msg.sender?.toString() ?? 'User';
    final bool isUser = senderStr.toLowerCase().contains('user') || senderStr.toLowerCase() == 'user';
    final messageText = msg.message?.toString().trim() ?? '';
    final hasText = messageText.isNotEmpty;
    final attachments = msg.attachment ?? [];
    final hasAttachments = attachments.isNotEmpty;
    final timeStr = _formatDateTime(msg.createdAt);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78, minWidth: 140.w),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: isUser ? _userBubbleColor : const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(10.r),
            border: isUser ? null : Border.all(color: const Color(0xFFE5E7EB), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header Row: User icon, Name, Time
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.person_outline_rounded, size: 13.5.r, color: isUser ? Colors.white : Colors.black54),
                  SizedBox(width: 4.w),
                  Text(
                    senderStr,
                    style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: isUser ? Colors.white : Colors.black87),
                  ),
                  SizedBox(width: 8.w),
                  Flexible(
                    child: Text(
                      timeStr,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w400,
                        color: isUser ? Colors.white.withValues(alpha: 0.9) : Colors.grey.shade600,
                      ),
                    ),
                  ),
                ],
              ),

              // Message Body Text (if available)
              if (hasText) ...[
                SizedBox(height: 6.h),
                Text(
                  messageText,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    color: isUser ? Colors.white : Colors.black87,
                    height: 1.3,
                  ),
                ),
              ],

              // Attachment(s) (if available)
              if (hasAttachments) ...[SizedBox(height: 8.h), ...attachments.map((att) => _buildAttachmentItem(att, isUser))],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttachmentItem(AttachmentEntities att, bool isUser) {
    final filePath = att.file?.toString() ?? '';
    final fileType = att.type?.toString() ?? '';
    final bool isImage = _isImageFile(filePath, fileType);

    if (isImage) {
      final isLocal = !filePath.startsWith('http://') && !filePath.startsWith('https://') && File(filePath).existsSync();
      final imageUrl = isLocal ? filePath : _getFullUrl(filePath);

      return GestureDetector(
        onTap: () => _openImagePreview(imageUrl, isLocal: isLocal),
        child: Container(
          margin: EdgeInsets.only(top: 4.h),
          constraints: BoxConstraints(maxHeight: 200.h, maxWidth: 220.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: Colors.white.withValues(alpha: 0.9), width: 1.5),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6.5.r),
            child: isLocal
                ? Image.file(File(filePath), fit: BoxFit.cover)
                : Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        height: 120.h,
                        width: 140.w,
                        color: Colors.black12,
                        child: Center(
                          child: SizedBox(
                            width: 20.r,
                            height: 20.r,
                            child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        padding: EdgeInsets.all(12.r),
                        color: Colors.black12,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.broken_image_rounded, size: 20.r, color: Colors.white),
                            SizedBox(width: 6.w),
                            Text(
                              'Image unavailable',
                              style: TextStyle(color: Colors.white, fontSize: 11.sp),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ),
      );
    }

    // Document / non-image attachment
    final fileName = filePath.split('/').last;
    return Container(
      margin: EdgeInsets.only(top: 4.h),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: isUser ? Colors.white.withValues(alpha: 0.15) : Colors.white,
        borderRadius: BorderRadius.circular(6.r),
        border: Border.all(color: isUser ? Colors.white24 : Colors.grey.shade300),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.insert_drive_file_rounded, size: 20.r, color: isUser ? Colors.white : AppColors.seed),
          SizedBox(width: 8.w),
          Flexible(
            child: Text(
              fileName.isNotEmpty ? fileName : 'Attachment',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w500, color: isUser ? Colors.white : Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  void _openImagePreview(String imagePath, {bool isLocal = false}) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.all(12.r),
          child: Stack(
            alignment: Alignment.center,
            children: [
              InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: isLocal
                      ? Image.file(File(imagePath))
                      : Image.network(
                          imagePath,
                          errorBuilder: (context, error, stackTrace) =>
                              const Center(child: Icon(Icons.broken_image_rounded, color: Colors.white, size: 48)),
                        ),
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                  onPressed: () => Navigator.pop(dialogContext),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildClosedTicketNotice() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: const BoxDecoration(
        color: Color(0xFFF9FAFB),
        border: Border(top: BorderSide(color: Color(0xFFE5E7EB), width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Text(
          'This ticket is closed. No new messages can be sent.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w500, color: const Color(0xFF4B5563)),
        ),
      ),
    );
  }

  Widget _buildBottomInputBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5E7EB), width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Preview selected file before sending
            ValueListenableBuilder<PlatformFile?>(
              valueListenable: _selectedFile,
              builder: (context, selectedFile, _) {
                if (selectedFile == null) return const SizedBox.shrink();
                return Container(
                  margin: EdgeInsets.only(bottom: 8.h),
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(6.r),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _isImageFile(selectedFile.name, selectedFile.extension) ? Icons.image_rounded : Icons.insert_drive_file_rounded,
                        size: 16.r,
                        color: AppColors.seed,
                      ),
                      SizedBox(width: 6.w),
                      ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: 200.w),
                        child: Text(
                          selectedFile.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12.sp, color: Colors.black87),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      GestureDetector(
                        onTap: () {
                          _selectedFile.value = null;
                        },
                        child: Icon(Icons.close_rounded, size: 16.r, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                );
              },
            ),

            // Input Row: Paperclip, TextField, Send Button
            Row(
              children: [
                // Attachment Icon Button
                InkWell(
                  onTap: _pickFile,
                  borderRadius: BorderRadius.circular(8.r),
                  child: Container(
                    padding: EdgeInsets.all(10.r),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(Icons.attach_file_rounded, color: Colors.grey.shade600, size: 20.r),
                  ),
                ),
                SizedBox(width: 8.w),

                // Text Input
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                    style: TextStyle(fontSize: 13.sp, color: Colors.black87),
                    decoration: InputDecoration(
                      hintText: 'Type your message...',
                      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13.sp),
                      contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                      isDense: true,
                      filled: true,
                      fillColor: Colors.white,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.r),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.r),
                        borderSide: const BorderSide(color: Color(0xFF9CA3AF), width: 1),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8.w),

                // Red Send Button
                BlocBuilder<SendMessageBloc, SendMessageState>(
                  builder: (context, sendState) {
                    final isLoading = sendState is SendMessageLoadingState;
                    return InkWell(
                      onTap: isLoading ? null : _sendMessage,
                      borderRadius: BorderRadius.circular(8.r),
                      child: Container(
                        padding: EdgeInsets.all(10.r),
                        decoration: BoxDecoration(color: AppColors.seed, borderRadius: BorderRadius.circular(8.r)),
                        child: isLoading
                            ? SizedBox(
                                width: 20.r,
                                height: 20.r,
                                child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : Icon(Icons.send_rounded, color: Colors.white, size: 20.r),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
