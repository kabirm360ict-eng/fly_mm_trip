import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/entities/manual_bank_transfer_list_response_entities.dart';
import '../bloc/manual_bank_transfer_bloc.dart';
import '../bloc/manual_bank_transfer_event.dart';
import '../bloc/manual_bank_transfer_state.dart';
import '../widgets/manual_bank_transfer_card.dart';

class ManualBankTransferListPage extends StatefulWidget {
  const ManualBankTransferListPage({super.key});

  @override
  State<ManualBankTransferListPage> createState() => _ManualBankTransferListPageState();
}

class _ManualBankTransferListPageState extends State<ManualBankTransferListPage> {
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<String> _searchQueryNotifier = ValueNotifier<String>('');
  final ValueNotifier<String> _statusFilterNotifier = ValueNotifier<String>('ALL');

  @override
  void initState() {
    super.initState();
    context.read<ManualBankTransferBloc>().add(const GetManualBankTransferListEvent());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchQueryNotifier.dispose();
    _statusFilterNotifier.dispose();
    super.dispose();
  }

  List<ManualBankTransferItemEntities> _filterItems(
    List<ManualBankTransferItemEntities> items,
    String query,
    String statusFilter,
  ) {
    var result = items;
    if (statusFilter != 'ALL') {
      result = result.where((e) => (e.status?.toString().toUpperCase() ?? '') == statusFilter).toList();
    }
    if (query.trim().isEmpty) return result;
    final q = query.toLowerCase().trim();
    return result.where((e) {
      final bank = e.bankName?.toString().toLowerCase() ?? '';
      final amount = e.amount?.toString().toLowerCase() ?? '';
      final invoiceId = e.invoiceId?.toString().toLowerCase() ?? '';
      final refType = e.refType?.toString().toLowerCase() ?? '';
      final status = e.status?.toString().toLowerCase() ?? '';
      final user = e.username?.toString().toLowerCase() ?? '';
      final firstName = e.firstName?.toString().toLowerCase() ?? '';
      final lastName = e.lastName?.toString().toLowerCase() ?? '';
      final id = e.id?.toString().toLowerCase() ?? '';

      return bank.contains(q) ||
          amount.contains(q) ||
          invoiceId.contains(q) ||
          refType.contains(q) ||
          status.contains(q) ||
          user.contains(q) ||
          firstName.contains(q) ||
          lastName.contains(q) ||
          id.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const CustomAppBar(title: 'Manual Bank Transfers'),
      body: SafeArea(
        child: BlocBuilder<ManualBankTransferBloc, ManualBankTransferState>(
          builder: (context, state) {
            Widget child;

            if (state is ManualBankTransferListLoadingState ||
                (state is! ManualBankTransferListLoadedState && state is! ManualBankTransferListFailureState)) {
              child = KeyedSubtree(
                key: const ValueKey('bank_transfer_loading'),
                child: _buildLoadingState(),
              );
            } else if (state is ManualBankTransferListFailureState) {
              child = KeyedSubtree(
                key: const ValueKey('bank_transfer_error'),
                child: _buildErrorState(context, state.message),
              );
            } else {
              final allItems = (state as ManualBankTransferListLoadedState).response.data ?? [];

              if (allItems.isEmpty) {
                child = KeyedSubtree(
                  key: const ValueKey('bank_transfer_empty'),
                  child: _buildEmptyState(context),
                );
              } else {
                child = KeyedSubtree(
                  key: const ValueKey('bank_transfer_content'),
                  child: ValueListenableBuilder<String>(
                    valueListenable: _statusFilterNotifier,
                    builder: (context, selectedStatus, _) {
                      return ValueListenableBuilder<String>(
                        valueListenable: _searchQueryNotifier,
                        builder: (context, searchQuery, _) {
                          final filteredItems = _filterItems(allItems, searchQuery, selectedStatus);

                          return RefreshIndicator(
                            color: AppColors.seed,
                            onRefresh: () async {
                              context.read<ManualBankTransferBloc>().add(const GetManualBankTransferListEvent());
                            },
                            child: CustomScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              slivers: [
                                SliverToBoxAdapter(
                                  child: Padding(
                                    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 10.h),
                                    child: _buildSearchAndFilters(allItems),
                                  ),
                                ),
                                if (filteredItems.isEmpty)
                                  SliverFillRemaining(
                                    hasScrollBody: false,
                                    child: _buildSearchNoResultsState(),
                                  )
                                else
                                  SliverPadding(
                                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                                    sliver: SliverList(
                                      delegate: SliverChildBuilderDelegate(
                                        (context, index) {
                                          return ManualBankTransferCard(transfer: filteredItems[index]);
                                        },
                                        childCount: filteredItems.length,
                                      ),
                                    ),
                                  ),
                                SliverToBoxAdapter(child: SizedBox(height: 24.h)),
                              ],
                            ),
                          );
                        },
                      );
                    },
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
    );
  }

  Widget _buildSearchAndFilters(List<ManualBankTransferItemEntities> allItems) {
    final pendingCount = allItems.where((e) => e.status?.toString().toLowerCase() == 'pending').length;
    final approvedCount = allItems.where((e) => e.status?.toString().toLowerCase() == 'approved').length;
    final rejectedCount = allItems.where((e) => e.status?.toString().toLowerCase() == 'rejected').length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search bar
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: Colors.grey.shade300),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: _searchController,
            onChanged: (val) => _searchQueryNotifier.value = val,
            decoration: InputDecoration(
              hintText: 'Search by Bank, Amount, Invoice ID...',
              hintStyle: TextStyle(fontSize: 13.sp, color: Colors.grey.shade400),
              prefixIcon: Icon(Icons.search, size: 20.r, color: Colors.grey.shade500),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.clear, size: 18.r, color: Colors.grey.shade600),
                      onPressed: () {
                        _searchController.clear();
                        _searchQueryNotifier.value = '';
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            ),
          ),
        ),
        SizedBox(height: 12.h),

        // Filter chips (ALL, PENDING, APPROVED, REJECTED)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              _buildFilterChip('ALL', 'All (${allItems.length})'),
              SizedBox(width: 8.w),
              _buildFilterChip('PENDING', 'Pending ($pendingCount)'),
              SizedBox(width: 8.w),
              _buildFilterChip('APPROVED', 'Approved ($approvedCount)'),
              if (rejectedCount > 0) ...[
                SizedBox(width: 8.w),
                _buildFilterChip('REJECTED', 'Rejected ($rejectedCount)'),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String filterKey, String label) {
    final isSelected = _statusFilterNotifier.value == filterKey;
    return InkWell(
      onTap: () {
        _statusFilterNotifier.value = filterKey;
      },
      borderRadius: BorderRadius.circular(20.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.seed : Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: isSelected ? AppColors.seed : Colors.grey.shade300),
          boxShadow: isSelected
              ? [BoxShadow(color: AppColors.seed.withValues(alpha: 0.2), blurRadius: 4, offset: const Offset(0, 2))]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : Colors.grey.shade700,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchNoResultsState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 64.r, color: Colors.grey.shade400),
            SizedBox(height: 14.h),
            Text(
              'No matching transfers found',
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            SizedBox(height: 6.h),
            Text(
              'Try adjusting your search query or filter options.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade600),
            ),
            SizedBox(height: 16.h),
            TextButton(
              onPressed: () {
                _searchController.clear();
                _searchQueryNotifier.value = '';
                _statusFilterNotifier.value = 'ALL';
              },
              child: const Text('Clear Filters'),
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
            'Loading bank transfers...',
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
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.7,
        alignment: Alignment.center,
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(20.r),
              decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
              child: Icon(Icons.account_balance_outlined, size: 60.r, color: Colors.grey.shade400),
            ),
            SizedBox(height: 16.h),
            Text(
              'No Bank Transfers Yet',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            SizedBox(height: 8.h),
            Text(
              'You have not submitted any manual bank transfers yet.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade600),
            ),
            SizedBox(height: 20.h),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
              ),
              onPressed: () {
                context.read<ManualBankTransferBloc>().add(const GetManualBankTransferListEvent());
              },
              icon: const Icon(Icons.refresh, color: Colors.white, size: 18),
              label: const Text('Refresh', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, color: AppColors.seed, size: 56.r),
            SizedBox(height: 14.h),
            Text(
              'Failed to load bank transfers',
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            SizedBox(height: 6.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, color: Colors.black54),
            ),
            SizedBox(height: 20.h),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
              ),
              onPressed: () {
                context.read<ManualBankTransferBloc>().add(const GetManualBankTransferListEvent());
              },
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
