import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/entities/money_receipt_response_entities.dart';
import '../bloc/money_receipt_bloc.dart';
import '../widgets/money_receipt_card.dart';

class MoneyReceiptListPage extends StatefulWidget {
  const MoneyReceiptListPage({super.key});

  @override
  State<MoneyReceiptListPage> createState() => _MoneyReceiptListPageState();
}

class _MoneyReceiptListPageState extends State<MoneyReceiptListPage> {
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<String> _searchQueryNotifier = ValueNotifier<String>('');

  @override
  void initState() {
    super.initState();
    context.read<MoneyReceiptBloc>().add(const GetMoneyReceiptEvent());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchQueryNotifier.dispose();
    super.dispose();
  }

  List<MoneyReceiptResponseDataEntities> _filterReceipts(List<MoneyReceiptResponseDataEntities> receipts, String searchQuery) {
    if (searchQuery.trim().isEmpty) return receipts;
    final query = searchQuery.toLowerCase().trim();

    return receipts.where((item) {
      final trx = item.transactionId?.toString().toLowerCase() ?? '';
      final inv = item.invoiceNumber?.toString().toLowerCase() ?? '';
      final pnr = item.pnrCode?.toString().toLowerCase() ?? '';
      final ref = item.bookingRef?.toString().toLowerCase() ?? '';
      final user = item.username?.toString().toLowerCase() ?? '';
      final phone = item.phoneNumber?.toString().toLowerCase() ?? '';
      final gateway = item.paymentType?.toString().toLowerCase() ?? '';

      return trx.contains(query) ||
          inv.contains(query) ||
          pnr.contains(query) ||
          ref.contains(query) ||
          user.contains(query) ||
          phone.contains(query) ||
          gateway.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Money Receipts'),
      body: SafeArea(
        child: BlocBuilder<MoneyReceiptBloc, MoneyReceiptState>(
          builder: (context, state) {
            if (state is MoneyReceiptLoadingState) {
              return Center(child: AppLoader.showLoadingWidget(context));
            } else if (state is MoneyReceiptFailureState) {
              return _buildErrorState(context, state.message);
            } else if (state is MoneyReceiptSuccessState) {
              final allReceipts = state.moneyReceiptResponseEntities.data ?? [];

              if (allReceipts.isEmpty) {
                return _buildEmptyState(context);
              }

              return ValueListenableBuilder<String>(
                valueListenable: _searchQueryNotifier,
                builder: (context, searchQuery, _) {
                  final filteredReceipts = _filterReceipts(allReceipts, searchQuery);

                  return RefreshIndicator(
                    color: AppColors.seed,
                    onRefresh: () async {
                      context.read<MoneyReceiptBloc>().add(const GetMoneyReceiptEvent());
                    },
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(
                          child: Padding(padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h), child: _buildSearchBar(searchQuery)),
                        ),
                        if (filteredReceipts.isEmpty)
                          SliverFillRemaining(hasScrollBody: false, child: _buildSearchNoResultsState())
                        else
                          SliverPadding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate((context, index) {
                                return MoneyReceiptCard(receipt: filteredReceipts[index]);
                              }, childCount: filteredReceipts.length),
                            ),
                          ),
                        SliverToBoxAdapter(child: SizedBox(height: 24.h)),
                      ],
                    ),
                  );
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildSearchBar(String searchQuery) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) {
          _searchQueryNotifier.value = val;
        },
        decoration: InputDecoration(
          hintText: 'Search by TrxID, Invoice, PNR...',
          hintStyle: TextStyle(fontSize: 13.sp, color: Colors.grey.shade400),
          prefixIcon: Icon(Icons.search, size: 20.r, color: Colors.grey.shade500),
          suffixIcon: searchQuery.isNotEmpty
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
              'No matches found',
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            SizedBox(height: 6.h),
            Text(
              'Try searching with a different keyword or Transaction ID.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade600),
            ),
            SizedBox(height: 16.h),
            TextButton(
              onPressed: () {
                _searchController.clear();
                _searchQueryNotifier.value = '';
              },
              child: const Text('Clear Search'),
            ),
          ],
        ),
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
              child: Icon(Icons.receipt_long_outlined, size: 60.r, color: Colors.grey.shade400),
            ),
            SizedBox(height: 16.h),
            Text(
              'No Money Receipts Found',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            SizedBox(height: 8.h),
            Text(
              'You do not have any payment receipts recorded yet.',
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
                context.read<MoneyReceiptBloc>().add(const GetMoneyReceiptEvent());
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
              'Failed to load money receipts',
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
                context.read<MoneyReceiptBloc>().add(const GetMoneyReceiptEvent());
              },
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
