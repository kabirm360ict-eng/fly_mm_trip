import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/widgets/app_loader.dart';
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
  final ValueNotifier<int> _sortColumnIndex = ValueNotifier(3);
  final ValueNotifier<bool> _sortAscending = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    context.read<BookingSupportBloc>().add(const GetBookingSupportListEvent());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchQuery.dispose();
    _sortColumnIndex.dispose();
    _sortAscending.dispose();
    super.dispose();
  }

  void _onSort(int index) {
    if (_sortColumnIndex.value == index) {
      _sortAscending.value = !_sortAscending.value;
    } else {
      _sortColumnIndex.value = index;
      _sortAscending.value = true;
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
      int cmp = 0;
      switch (_sortColumnIndex.value) {
        case 0:
          cmp = (a.pnrCode?.toString() ?? '').compareTo(b.pnrCode?.toString() ?? '');
          break;
        case 1:
          cmp = (a.supportType?.toString() ?? '').compareTo(b.supportType?.toString() ?? '');
          break;
        case 2:
          cmp = (a.status?.toString() ?? '').compareTo(b.status?.toString() ?? '');
          break;
        case 3:
          final aD = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bD = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          cmp = aD.compareTo(bD);
          break;
      }
      return _sortAscending.value ? cmp : -cmp;
    });
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Booking Support'),
      body: SafeArea(
        child: BlocBuilder<BookingSupportBloc, BookingSupportState>(
          builder: (context, state) {
            if (state is BookingSupportLoadingState) {
              return Center(child: AppLoader.showLoadingWidget(context));
            }
            if (state is BookingSupportFailureState) {
              return _buildErrorState(context, state.message);
            }
            if (state is BookingSupportSuccessState) {
              final all = state.bookingSupportListEntities.data ?? [];
              if (all.isEmpty) return _buildEmptyState(context);

              return RefreshIndicator(
                color: AppColors.seed,
                onRefresh: () async => context.read<BookingSupportBloc>().add(const GetBookingSupportListEvent()),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 24.h),
                  children: [
                    _buildSearchBar(),
                    SizedBox(height: 10.h),
                    AnimatedBuilder(
                      animation: Listenable.merge([_searchQuery, _sortColumnIndex, _sortAscending]),
                      builder: (context, _) {
                        final displayList = _filterAndSort(all);
                        if (displayList.isEmpty) {
                          return _buildNoSearchResult();
                        }
                        return _buildCompactTable(displayList);
                      },
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 42.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: TextField(
        controller: _searchController,
        style: TextStyle(fontSize: 12.5.sp),
        onChanged: (val) => _searchQuery.value = val,
        decoration: InputDecoration(
          hintText: 'Search by PNR, support type, status...',
          hintStyle: TextStyle(fontSize: 12.sp, color: Colors.grey.shade400),
          prefixIcon: Icon(Icons.search_rounded, color: Colors.grey.shade400, size: 18.r),
          suffixIcon: ValueListenableBuilder<String>(
            valueListenable: _searchQuery,
            builder: (context, query, _) {
              if (query.isEmpty) return const SizedBox.shrink();
              return IconButton(
                icon: Icon(Icons.close_rounded, size: 16.r, color: Colors.grey.shade500),
                onPressed: () {
                  _searchController.clear();
                  _searchQuery.value = '';
                },
              );
            },
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 9.h),
        ),
      ),
    );
  }

  Widget _buildCompactTable(List<GetbookingSupportListDataEntities> list) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: Column(
          children: [
            // Header
            _buildTableHeader(),

            // Data Rows
            ...list.asMap().entries.map((e) => _buildTableRow(e.value, isLast: e.key == list.length - 1)),
          ],
        ),
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      color: const Color(0xFFFAFAFA),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
      child: Row(
        children: [
          _buildHeaderItem('PNR', 0, flex: 22),
          _buildHeaderItem('Type', 1, flex: 26),
          _buildHeaderItem('Status', 2, flex: 20),
          _buildHeaderItem('Created', 3, flex: 21),
          Expanded(
            flex: 17,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'View',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w700, color: Colors.black87),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderItem(String title, int index, {required int flex}) {
    final isSelected = _sortColumnIndex.value == index;
    return Expanded(
      flex: flex,
      child: InkWell(
        onTap: () => _onSort(index),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w700, color: isSelected ? AppColors.seed : Colors.black87),
              ),
              SizedBox(width: 2.w),
              Icon(
                isSelected ? (_sortAscending.value ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded) : Icons.unfold_more_rounded,
                size: 11.r,
                color: isSelected ? AppColors.seed : Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTableRow(GetbookingSupportListDataEntities item, {required bool isLast}) {
    final pnr = item.pnrCode?.toString().trim();
    final type = item.supportType?.toString().trim();
    final status = (item.status?.toString().trim() ?? '').toLowerCase();
    final isPending = status == 'pending';
    final isClosed = status == 'closed';

    String dateStr = '';
    String timeStr = '';
    if (item.createdAt != null) {
      final dt = item.createdAt!.toLocal();
      dateStr = DateFormat('dd MMM yy').format(dt);
      timeStr = DateFormat('HH:mm').format(dt);
    }

    return InkWell(
      onTap: () => _showDetailsDialog(context, item),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
        decoration: BoxDecoration(
          border: isLast ? null : const Border(bottom: BorderSide(color: Color(0xFFF3F4F6), width: 1)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // PNR Code (Green)
            Expanded(
              flex: 22,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  (pnr != null && pnr.isNotEmpty && pnr != 'null') ? pnr : '',
                  style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w700, color: const Color(0xFF55B324)),
                ),
              ),
            ),

            // Support Type
            Expanded(
              flex: 26,
              child: Padding(
                padding: EdgeInsets.only(right: 3.w),
                child: Text(
                  (type != null && type.isNotEmpty && type != 'null') ? type : '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w500, color: const Color(0xFF374151)),
                ),
              ),
            ),

            // Status Badge
            Expanded(
              flex: 20,
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.5.h),
                    decoration: BoxDecoration(
                      color: isPending ? const Color(0xFF52B022) : (isClosed ? const Color(0xFFF1F3F5) : Colors.blue.shade50),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                        color: isPending ? Colors.white : (isClosed ? const Color(0xFF374151) : Colors.blue.shade700),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Created Date & Time (Stacked)
            Expanded(
              flex: 21,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (dateStr.isNotEmpty)
                      Text(
                        dateStr,
                        style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.w600, color: const Color(0xFF374151)),
                      ),
                    if (timeStr.isNotEmpty)
                      Text(
                        timeStr,
                        style: TextStyle(fontSize: 9.5.sp, color: Colors.grey.shade500),
                      ),
                  ],
                ),
              ),
            ),

            // Open Button
            Expanded(
              flex: 17,
              child: Center(
                child: InkWell(
                  onTap: () {
                    if (item.id != null) {
                      Navigator.pushNamed(context, AppRoutes.bookingSupportDetailsPage, arguments: item.id);
                    }
                  },
                  borderRadius: BorderRadius.circular(6.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 3.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey.shade300, width: 1),
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.chat_bubble_outline_rounded, size: 11.r, color: Colors.black87),
                          SizedBox(width: 2.w),
                          Text(
                            'Open',
                            style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w600, color: Colors.black87),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoSearchResult() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 40.h),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.search_off_rounded, size: 44.r, color: Colors.grey.shade400),
            SizedBox(height: 8.h),
            Text(
              'No matching requests found',
              style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () {
                _searchController.clear();
                _searchQuery.value = '';
              },
              child: const Text('Clear Search'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetailsDialog(BuildContext context, GetbookingSupportListDataEntities item) {
    final pnr = item.pnrCode?.toString().trim();
    final type = item.supportType?.toString().trim();
    final status = (item.status?.toString().trim() ?? '').toLowerCase();
    final bookingId = item.bookingId?.toString().trim();
    final ticketNumbers = item.ticketNumbers?.toString().trim();
    final createdBy = item.createdBy?.toString().trim();
    final closedBy = item.closedBy?.toString().trim();
    final dtStr = item.createdAt != null ? DateFormat('dd MMM yyyy, hh:mm a').format(item.createdAt!.toLocal()) : null;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(18.r)),
          ),
          padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36.w,
                  height: 4.h,
                  decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10.r)),
                ),
              ),
              SizedBox(height: 14.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Support Request Details',
                    style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  if (status.isNotEmpty && status != 'null')
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                      decoration: BoxDecoration(
                        color: status == 'pending' ? const Color(0xFF52B022) : const Color(0xFFF1F3F5),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          fontWeight: FontWeight.w600,
                          color: status == 'pending' ? Colors.white : const Color(0xFF374151),
                        ),
                      ),
                    ),
                ],
              ),
              Divider(height: 20.h, color: Colors.grey.shade200),
              if (pnr != null && pnr.isNotEmpty && pnr != 'null') _buildDetailItem('PNR Code', pnr, isGreen: true),
              if (type != null && type.isNotEmpty && type != 'null') _buildDetailItem('Support Type', type),
              if (bookingId != null && bookingId.isNotEmpty && bookingId != 'null') _buildDetailItem('Booking ID', bookingId),
              if (ticketNumbers != null && ticketNumbers.isNotEmpty && ticketNumbers != 'null') _buildDetailItem('Ticket Numbers', ticketNumbers),
              if (dtStr != null && dtStr.isNotEmpty) _buildDetailItem('Created At', dtStr),
              if (createdBy != null && createdBy.isNotEmpty && createdBy != 'null') _buildDetailItem('Created By', createdBy),
              if (closedBy != null && closedBy.isNotEmpty && closedBy != 'null') _buildDetailItem('Closed By', closedBy),
              SizedBox(height: 14.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.seed,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailItem(String label, String val, {bool isGreen = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12.5.sp, color: Colors.grey.shade600),
          ),
          Flexible(
            child: Text(
              val,
              textAlign: TextAlign.end,
              style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w600, color: isGreen ? const Color(0xFF55B324) : Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.support_agent_outlined, size: 52.r, color: Colors.grey.shade400),
            SizedBox(height: 12.h),
            Text(
              'No Booking Support Requests',
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 6.h),
            Text(
              'You have not submitted any booking support requests yet.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600),
            ),
            SizedBox(height: 16.h),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
              ),
              onPressed: () => context.read<BookingSupportBloc>().add(const GetBookingSupportListEvent()),
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Refresh'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String msg) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: 48.r, color: Colors.red.shade400),
            SizedBox(height: 12.h),
            Text(
              'Failed to load',
              style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4.h),
            Text(
              msg,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600),
            ),
            SizedBox(height: 16.h),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
              ),
              onPressed: () => context.read<BookingSupportBloc>().add(const GetBookingSupportListEvent()),
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
