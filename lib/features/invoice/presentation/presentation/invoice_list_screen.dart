import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../bloc/invoice_bloc.dart';
import '../bloc/invoice_event.dart';
import '../bloc/invoice_state.dart';
import '../widgets/invoice_card.dart';

class InvoiceListScreen extends StatefulWidget {
  const InvoiceListScreen({super.key});

  @override
  State<InvoiceListScreen> createState() => _InvoiceListScreenState();
}

class _InvoiceListScreenState extends State<InvoiceListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<InvoiceBloc>().add(const GetInvoicesEvent());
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
        appBar: const CustomAppBar(title: 'Payment Invoices'),
        body: SafeArea(
          top: false,
          child: BlocBuilder<InvoiceBloc, InvoiceState>(
            builder: (context, state) {
              Widget child;

              if (state is InvoiceLoadingState ||
                  (state is! InvoiceLoadedState && state is! InvoiceErrorState)) {
                child = KeyedSubtree(
                  key: const ValueKey('invoice_list_loading'),
                  child: _buildLoadingState(),
                );
              } else if (state is InvoiceErrorState) {
                child = KeyedSubtree(
                  key: const ValueKey('invoice_list_error'),
                  child: _buildErrorState(state.message),
                );
              } else {
                final dataList = (state as InvoiceLoadedState).invoiceResponseEntity.data;
                if (dataList == null || dataList.isEmpty) {
                  child = KeyedSubtree(
                    key: const ValueKey('invoice_list_empty'),
                    child: _buildEmptyState(context),
                  );
                } else {
                  child = KeyedSubtree(
                    key: const ValueKey('invoice_list_content'),
                    child: RefreshIndicator(
                      color: AppColors.seed,
                      onRefresh: () async {
                        context.read<InvoiceBloc>().add(const GetInvoicesEvent());
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 6.h),
                            child: Text(
                              '${dataList.length} ${dataList.length == 1 ? 'Invoice' : 'Invoices'}',
                              style: GoogleFonts.montserrat(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                          Expanded(
                            child: ListView.separated(
                              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                              padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 24.h),
                              itemCount: dataList.length,
                              separatorBuilder: (context, index) => SizedBox(height: 12.h),
                              itemBuilder: (context, index) {
                                final invoice = dataList[index];
                                return InvoiceCard(
                                  invoice: invoice,
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.invoiceDetailsScreen,
                                      arguments: invoice.id,
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ],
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
            'Loading invoices...',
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

  Widget _buildErrorState(String message) {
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
              'Unable to load invoices',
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
              onPressed: () => context.read<InvoiceBloc>().add(const GetInvoicesEvent()),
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

  Widget _buildEmptyState(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.seed,
      onRefresh: () async {
        context.read<InvoiceBloc>().add(const GetInvoicesEvent());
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
                child: Icon(Icons.receipt_long_outlined, size: 34.sp, color: AppColors.textSecondary),
              ),
              SizedBox(height: 16.h),
              Text(
                'No invoices yet',
                style: GoogleFonts.montserrat(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                'Your payment invoices will appear here once you make a booking.',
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
}
