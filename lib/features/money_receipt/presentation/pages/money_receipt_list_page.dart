import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constant/app_colors.dart';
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

  List<MoneyReceiptResponseDataEntities> _filterReceipts(
    List<MoneyReceiptResponseDataEntities> receipts,
    String searchQuery,
  ) {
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
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: const CustomAppBar(title: 'Money Receipts'),
        body: SafeArea(
          top: false,
          child: BlocBuilder<MoneyReceiptBloc, MoneyReceiptState>(
            builder: (context, state) {
              Widget child;

              if (state is MoneyReceiptLoadingState ||
                  (state is! MoneyReceiptSuccessState && state is! MoneyReceiptFailureState)) {
                child = KeyedSubtree(
                  key: const ValueKey('receipt_list_loading'),
                  child: _buildLoadingState(),
                );
              } else if (state is MoneyReceiptFailureState) {
                child = KeyedSubtree(
                  key: const ValueKey('receipt_list_error'),
                  child: _buildErrorState(context, state.message),
                );
              } else {
                final allReceipts = (state as MoneyReceiptSuccessState).moneyReceiptResponseEntities.data ?? [];

                if (allReceipts.isEmpty) {
                  child = KeyedSubtree(
                    key: const ValueKey('receipt_list_empty'),
                    child: _buildEmptyState(context),
                  );
                } else {
                  child = KeyedSubtree(
                    key: const ValueKey('receipt_list_content'),
                    child: ValueListenableBuilder<String>(
                      valueListenable: _searchQueryNotifier,
                      builder: (context, searchQuery, _) {
                        final filteredReceipts = _filterReceipts(allReceipts, searchQuery);

                        return RefreshIndicator(
                          color: AppColors.seed,
                          onRefresh: () async {
                            context.read<MoneyReceiptBloc>().add(const GetMoneyReceiptEvent());
                          },
                          child: CustomScrollView(
                            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                            slivers: [
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 6.h),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _buildSearchBar(searchQuery),
                                      SizedBox(height: 12.h),
                                      Text(
                                        '${filteredReceipts.length} ${filteredReceipts.length == 1 ? 'Receipt' : 'Receipts'}',
                                        style: GoogleFonts.montserrat(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textSecondary,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (filteredReceipts.isEmpty)
                                SliverFillRemaining(hasScrollBody: false, child: _buildSearchNoResultsState())
                              else
                                SliverPadding(
                                  padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 24.h),
                                  sliver: SliverList.separated(
                                    itemCount: filteredReceipts.length,
                                    separatorBuilder: (context, index) => SizedBox(height: 12.h),
                                    itemBuilder: (context, index) => MoneyReceiptCard(receipt: filteredReceipts[index]),
                                  ),
                                ),
                            ],
                          ),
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
      ),
    );
  }

  Widget _buildSearchBar(String searchQuery) {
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
        onChanged: (val) => _searchQueryNotifier.value = val,
        style: GoogleFonts.montserrat(
          fontSize: 13.sp,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: 'Search by TrxID, Invoice, PNR...',
          hintStyle: GoogleFonts.montserrat(
            fontSize: 12.5.sp,
            color: AppColors.textSecondary.withValues(alpha: 0.7),
          ),
          prefixIcon: Icon(Icons.search_rounded, size: 20.sp, color: AppColors.textSecondary),
          suffixIcon: searchQuery.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.close_rounded, size: 18.sp, color: AppColors.textSecondary),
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
              'No matches found',
              style: GoogleFonts.montserrat(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              'Try searching with a different keyword or Transaction ID.',
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(
                fontSize: 13.sp,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            SizedBox(height: 16.h),
            TextButton(
              onPressed: () {
                _searchController.clear();
                _searchQueryNotifier.value = '';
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
            'Loading receipts...',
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
      onRefresh: () async {
        context.read<MoneyReceiptBloc>().add(const GetMoneyReceiptEvent());
      },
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
                child: Icon(Icons.receipt_outlined, size: 34.sp, color: AppColors.textSecondary),
              ),
              SizedBox(height: 16.h),
              Text(
                'No money receipts yet',
                style: GoogleFonts.montserrat(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                'Your payment receipts will appear here once a payment is completed.',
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
                onPressed: () => context.read<MoneyReceiptBloc>().add(const GetMoneyReceiptEvent()),
                child: Text(
                  'Refresh',
                  style: GoogleFonts.montserrat(fontSize: 13.5.sp, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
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
              child: Icon(Icons.error_outline_rounded, color: AppColors.seed, size: 32.sp),
            ),
            SizedBox(height: 16.h),
            Text(
              'Unable to load receipts',
              style: GoogleFonts.montserrat(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              message,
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
              onPressed: () => context.read<MoneyReceiptBloc>().add(const GetMoneyReceiptEvent()),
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
