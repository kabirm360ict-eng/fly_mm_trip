import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/entities/get_booking_support_list_entities.dart';
import '../bloc/booking_support_bloc.dart';

class BookingSupportListPage extends StatefulWidget {
  const BookingSupportListPage({super.key});

  @override
  State<BookingSupportListPage> createState() => _BookingSupportListPageState();
}

class _BookingSupportListPageState extends State<BookingSupportListPage> {
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<String> _searchQuery = ValueNotifier('');
  final ValueNotifier<int> _sortOption = ValueNotifier(0); // 0: Newest, 1: Oldest, 2: PNR, 3: Status

  @override
  void initState() {
    super.initState();
    context.read<BookingSupportBloc>().add(const GetBookingSupportListEvent());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchQuery.dispose();
    _sortOption.dispose();
    super.dispose();
  }

  bool _isValid(dynamic v) {
    if (v == null) return false;
    final s = v.toString().trim().toLowerCase();
    return s.isNotEmpty && s != 'null' && s != 'undefined' && s != '--' && s != 'n/a';
  }

  String _sortLabel(int index) {
    switch (index) {
      case 1:
        return 'Oldest';
      case 2:
        return 'PNR';
      case 3:
        return 'Status';
      default:
        return 'Newest';
    }
  }

  List<GetbookingSupportListDataEntities> _filterAndSort(List<GetbookingSupportListDataEntities> list) {
    var filtered = list;
    if (_searchQuery.value.trim().isNotEmpty) {
      final q = _searchQuery.value.toLowerCase().trim();
      filtered = filtered.where((e) {
        final pnr = e.pnrCode?.toString().toLowerCase() ?? '';
        final type = e.supportType?.toString().toLowerCase() ?? '';
        final st = e.status?.toString().toLowerCase() ?? '';
        return pnr.contains(q) || type.contains(q) || st.contains(q);
      }).toList();
    }

    final sorted = List<GetbookingSupportListDataEntities>.from(filtered);
    sorted.sort((a, b) {
      switch (_sortOption.value) {
        case 1:
          final aD = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bD = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return aD.compareTo(bD);
        case 2:
          return (a.pnrCode?.toString() ?? '').compareTo(b.pnrCode?.toString() ?? '');
        case 3:
          return (a.status?.toString() ?? '').compareTo(b.status?.toString() ?? '');
        default:
          final aD = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bD = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bD.compareTo(aD);
      }
    });
    return sorted;
  }

  void _showSortBottomSheet() {
    HapticFeedback.selectionClick();
    final options = ['Newest First', 'Oldest First', 'PNR (A–Z)', 'Status'];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38.w,
                  height: 4.h,
                  decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2.r)),
                ),
                SizedBox(height: 16.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Sort Requests',
                      style: GoogleFonts.montserrat(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.pop(ctx),
                      borderRadius: BorderRadius.circular(20.r),
                      child: Container(
                        width: 32.w,
                        height: 32.w,
                        decoration: const BoxDecoration(color: AppColors.borderLight, shape: BoxShape.circle),
                        child: Icon(Icons.close_rounded, color: AppColors.textSecondary, size: 18.sp),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                ...options.asMap().entries.map((entry) {
                  final isSelected = _sortOption.value == entry.key;
                  return Material(
                    color: isSelected ? AppColors.seedLightest : Colors.transparent,
                    borderRadius: BorderRadius.circular(12.r),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12.r),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        _sortOption.value = entry.key;
                        Navigator.pop(ctx);
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              entry.value,
                              style: GoogleFonts.montserrat(
                                fontSize: 13.5.sp,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected ? AppColors.seed : AppColors.textPrimary,
                              ),
                            ),
                            Icon(
                              isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
                              color: isSelected ? AppColors.seed : AppColors.border,
                              size: 20.sp,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: const CustomAppBar(title: 'Booking Support'),
        body: SafeArea(
          top: false,
          child: BlocBuilder<BookingSupportBloc, BookingSupportState>(
            builder: (context, state) {
              Widget child;

              if (state is BookingSupportLoadingState ||
                  (state is! BookingSupportSuccessState && state is! BookingSupportFailureState)) {
                child = KeyedSubtree(
                  key: const ValueKey('support_list_loading'),
                  child: _buildLoadingState(),
                );
              } else if (state is BookingSupportFailureState) {
                child = KeyedSubtree(
                  key: const ValueKey('support_list_error'),
                  child: _buildErrorState(context, state.message),
                );
              } else {
                final all = (state as BookingSupportSuccessState).bookingSupportListEntities.data ?? [];
                if (all.isEmpty) {
                  child = KeyedSubtree(
                    key: const ValueKey('support_list_empty'),
                    child: _buildEmptyState(context),
                  );
                } else {
                  child = KeyedSubtree(
                    key: const ValueKey('support_list_content'),
                    child: RefreshIndicator(
                      color: AppColors.seed,
                      onRefresh: () async => context.read<BookingSupportBloc>().add(const GetBookingSupportListEvent()),
                      child: AnimatedBuilder(
                        animation: Listenable.merge([_searchQuery, _sortOption]),
                        builder: (context, _) {
                          final displayList = _filterAndSort(all);

                          return CustomScrollView(
                            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                            slivers: [
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 6.h),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      _buildSearchBar(),
                                      SizedBox(height: 12.h),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            '${displayList.length} ${displayList.length == 1 ? 'Request' : 'Requests'}',
                                            style: GoogleFonts.montserrat(
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textSecondary,
                                              letterSpacing: 0.3,
                                            ),
                                          ),
                                          Material(
                                            color: AppColors.surface,
                                            borderRadius: BorderRadius.circular(20.r),
                                            child: InkWell(
                                              borderRadius: BorderRadius.circular(20.r),
                                              onTap: _showSortBottomSheet,
                                              child: Container(
                                                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                                                decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(20.r),
                                                  border: Border.all(color: AppColors.border),
                                                ),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Icon(Icons.swap_vert_rounded, size: 15.sp, color: AppColors.textPrimary),
                                                    SizedBox(width: 5.w),
                                                    Text(
                                                      _sortLabel(_sortOption.value),
                                                      style: GoogleFonts.montserrat(
                                                        fontSize: 12.sp,
                                                        fontWeight: FontWeight.w600,
                                                        color: AppColors.textPrimary,
                                                      ),
                                                    ),
                                                  ],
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
                              if (displayList.isEmpty)
                                SliverFillRemaining(hasScrollBody: false, child: _buildNoSearchResult())
                              else
                                SliverPadding(
                                  padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 24.h),
                                  sliver: SliverList.separated(
                                    itemCount: displayList.length,
                                    separatorBuilder: (context, index) => SizedBox(height: 12.h),
                                    itemBuilder: (context, index) => _buildSupportCard(context, displayList[index]),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  );
                }
              }

              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: child,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.85)),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        style: GoogleFonts.montserrat(fontSize: 13.sp, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
        onChanged: (val) => _searchQuery.value = val,
        decoration: InputDecoration(
          hintText: 'Search by PNR, support type, status...',
          hintStyle: GoogleFonts.montserrat(
            fontSize: 12.5.sp,
            color: AppColors.textSecondary.withValues(alpha: 0.7),
          ),
          prefixIcon: Icon(Icons.search_rounded, color: AppColors.textSecondary, size: 20.sp),
          suffixIcon: ValueListenableBuilder<String>(
            valueListenable: _searchQuery,
            builder: (context, query, _) {
              if (query.isEmpty) return const SizedBox.shrink();
              return IconButton(
                icon: Icon(Icons.close_rounded, size: 18.sp, color: AppColors.textSecondary),
                onPressed: () {
                  _searchController.clear();
                  _searchQuery.value = '';
                },
              );
            },
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String rawStatus) {
    final status = rawStatus.trim().toLowerCase();
    final isPending = status == 'pending';
    final isClosed = status == 'closed';

    final bgColor = isPending
        ? const Color(0xFFFFFBEB)
        : (isClosed ? AppColors.borderLight : const Color(0xFFEFF6FF));
    final textColor = isPending
        ? const Color(0xFFB45309)
        : (isClosed ? AppColors.textSecondary : const Color(0xFF1D4ED8));
    final dotColor = isPending
        ? const Color(0xFFF59E0B)
        : (isClosed ? const Color(0xFF94A3B8) : const Color(0xFF3B82F6));

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(20.r)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6.r,
            height: 6.r,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          SizedBox(width: 5.w),
          Text(
            status.toUpperCase(),
            style: GoogleFonts.montserrat(
              fontSize: 9.5.sp,
              fontWeight: FontWeight.w700,
              color: textColor,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupportCard(BuildContext context, GetbookingSupportListDataEntities item) {
    final pnr = _isValid(item.pnrCode) ? item.pnrCode.toString().trim().toUpperCase() : '';
    final type = _isValid(item.supportType) ? item.supportType.toString().trim() : 'Support Request';
    final status = _isValid(item.status) ? item.status.toString().trim() : '';
    final dtStr = item.createdAt != null
        ? DateFormat('dd MMM yyyy, hh:mm a').format(item.createdAt!.toLocal())
        : '';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.75), width: 1.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showDetailsSheet(context, item),
          child: Padding(
            padding: EdgeInsets.all(15.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 38.w,
                      height: 38.w,
                      decoration: BoxDecoration(
                        color: AppColors.seedLightest,
                        borderRadius: BorderRadius.circular(11.r),
                      ),
                      child: Icon(Icons.support_agent_rounded, color: AppColors.seed, size: 20.sp),
                    ),
                    SizedBox(width: 11.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pnr.isNotEmpty ? 'PNR: $pnr' : type,
                            style: GoogleFonts.montserrat(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            pnr.isNotEmpty ? type : 'SUPPORT TICKET',
                            style: GoogleFonts.montserrat(
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (status.isNotEmpty) ...[
                      SizedBox(width: 8.w),
                      _buildStatusBadge(status),
                    ],
                  ],
                ),

                Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: Divider(height: 1, thickness: 1, color: AppColors.borderLight),
                ),

                // Footer: Date + Open Chat CTA
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (dtStr.isNotEmpty)
                      Expanded(
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today_outlined, size: 13.sp, color: AppColors.textSecondary),
                            SizedBox(width: 6.w),
                            Flexible(
                              child: Text(
                                dtStr,
                                style: GoogleFonts.montserrat(
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      const Spacer(),
                    SizedBox(width: 8.w),
                    Material(
                      color: AppColors.seedLightest,
                      borderRadius: BorderRadius.circular(10.r),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10.r),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          if (item.id != null) {
                            Navigator.pushNamed(context, AppRoutes.bookingSupportDetailsPage, arguments: item.id);
                          }
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.chat_bubble_outline_rounded, size: 13.sp, color: AppColors.seed),
                              SizedBox(width: 5.w),
                              Text(
                                'Open Chat',
                                style: GoogleFonts.montserrat(
                                  fontSize: 11.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.seed,
                                ),
                              ),
                            ],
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
      ),
    );
  }

  void _showDetailsSheet(BuildContext context, GetbookingSupportListDataEntities item) {
    HapticFeedback.selectionClick();
    final pnr = _isValid(item.pnrCode) ? item.pnrCode.toString().trim().toUpperCase() : '';
    final type = _isValid(item.supportType) ? item.supportType.toString().trim() : '';
    final status = _isValid(item.status) ? item.status.toString().trim() : '';
    final bookingId = _isValid(item.bookingId) ? item.bookingId.toString().trim() : '';
    final ticketNumbers = _isValid(item.ticketNumbers) ? item.ticketNumbers.toString().trim() : '';
    final createdBy = _isValid(item.createdBy) ? item.createdBy.toString().trim() : '';
    final closedBy = _isValid(item.closedBy) ? item.closedBy.toString().trim() : '';
    final dtStr = item.createdAt != null ? DateFormat('dd MMM yyyy, hh:mm a').format(item.createdAt!.toLocal()) : '';

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 38.w,
                    height: 4.h,
                    decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2.r)),
                  ),
                ),
                SizedBox(height: 16.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Support Request Details',
                      style: GoogleFonts.montserrat(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (status.isNotEmpty) _buildStatusBadge(status),
                  ],
                ),
                SizedBox(height: 12.h),
                Divider(height: 1, color: AppColors.borderLight),
                SizedBox(height: 12.h),
                if (pnr.isNotEmpty) _buildDetailRow('PNR Code', pnr),
                if (type.isNotEmpty) _buildDetailRow('Support Type', type),
                if (bookingId.isNotEmpty) _buildDetailRow('Booking ID', bookingId),
                if (ticketNumbers.isNotEmpty) _buildDetailRow('Ticket Numbers', ticketNumbers),
                if (dtStr.isNotEmpty) _buildDetailRow('Created At', dtStr),
                if (createdBy.isNotEmpty) _buildDetailRow('Created By', createdBy),
                if (closedBy.isNotEmpty) _buildDetailRow('Closed By', closedBy),
                SizedBox(height: 18.h),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textSecondary,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                        ),
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(
                          'Close',
                          style: GoogleFonts.montserrat(fontSize: 13.sp, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    if (item.id != null) ...[
                      SizedBox(width: 10.w),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.seed,
                            foregroundColor: AppColors.surface,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                          ),
                          onPressed: () {
                            Navigator.pop(ctx);
                            Navigator.pushNamed(context, AppRoutes.bookingSupportDetailsPage, arguments: item.id);
                          },
                          icon: Icon(Icons.chat_bubble_outline_rounded, size: 16.sp),
                          label: Text(
                            'Open Chat',
                            style: GoogleFonts.montserrat(fontSize: 13.sp, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String val) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.montserrat(fontSize: 12.5.sp, color: AppColors.textSecondary),
          ),
          SizedBox(width: 12.w),
          Flexible(
            child: Text(
              val,
              textAlign: TextAlign.end,
              style: GoogleFonts.montserrat(
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoSearchResult() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 68.w,
              height: 68.w,
              decoration: const BoxDecoration(color: AppColors.borderLight, shape: BoxShape.circle),
              child: Icon(Icons.search_off_rounded, size: 32.sp, color: AppColors.textSecondary),
            ),
            SizedBox(height: 14.h),
            Text(
              'No matching requests found',
              style: GoogleFonts.montserrat(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 10.h),
            TextButton(
              onPressed: () {
                _searchController.clear();
                _searchQuery.value = '';
              },
              child: Text(
                'Clear Search',
                style: GoogleFonts.montserrat(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.seed,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 28.w,
            height: 28.w,
            child: const CircularProgressIndicator(
              strokeWidth: 2.6,
              color: AppColors.seed,
            ),
          ),
          SizedBox(height: 14.h),
          Text(
            'Loading requests...',
            style: GoogleFonts.montserrat(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.seed,
      onRefresh: () async => context.read<BookingSupportBloc>().add(const GetBookingSupportListEvent()),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.65,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: 32.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72.w,
                height: 72.w,
                decoration: const BoxDecoration(color: AppColors.borderLight, shape: BoxShape.circle),
                child: Icon(Icons.support_agent_outlined, size: 34.sp, color: AppColors.textSecondary),
              ),
              SizedBox(height: 16.h),
              Text(
                'No support requests yet',
                style: GoogleFonts.montserrat(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                'When you raise a booking support request, it will appear here.',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  fontSize: 13.sp,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String msg) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 28.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64.w,
              height: 64.w,
              decoration: const BoxDecoration(color: AppColors.seedLightest, shape: BoxShape.circle),
              child: Icon(Icons.error_outline_rounded, size: 32.sp, color: AppColors.seed),
            ),
            SizedBox(height: 16.h),
            Text(
              'Unable to load requests',
              style: GoogleFonts.montserrat(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              msg,
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(
                fontSize: 13.sp,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            SizedBox(height: 22.h),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                foregroundColor: AppColors.surface,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 12.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
              ),
              onPressed: () => context.read<BookingSupportBloc>().add(const GetBookingSupportListEvent()),
              child: Text(
                'Try Again',
                style: GoogleFonts.montserrat(fontSize: 13.5.sp, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
