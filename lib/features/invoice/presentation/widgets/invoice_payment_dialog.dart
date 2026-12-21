import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../../../../core/utilities/amount_formatter.dart';
import '../../../payment/presentation/bloc/payment_bloc.dart';

class InvoicePaymentDialog extends StatelessWidget {
  final String invoiceId;
  final double dueAmount;
  final VoidCallback? onPaymentCompleted;

  const InvoicePaymentDialog({super.key, required this.invoiceId, required this.dueAmount, this.onPaymentCompleted});

  static Future<void> show(BuildContext context, {required String invoiceId, required double dueAmount, VoidCallback? onPaymentCompleted}) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => InvoicePaymentDialog(invoiceId: invoiceId, dueAmount: dueAmount, onPaymentCompleted: onPaymentCompleted),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PaymentBloc, PaymentState>(
      listener: (context, state) {
        if (state is SslPaymentSuccessState) {
          final redirectUrl = state.sslPaymentResponseEntities.redirectUrl?.toString();
          if (redirectUrl != null && redirectUrl.isNotEmpty) {
            Navigator.pop(context);
            Navigator.pushNamed(context, AppRoutes.sslWebviewPage, arguments: redirectUrl).then((_) {
              onPaymentCompleted?.call();
            });
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Payment initialized but no redirect URL received.'),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              ),
            );
          }
        } else if (state is SslPaymentFailureState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Payment failed: ${state.message}'),
              duration: const Duration(seconds: 4),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
          );
        }
      },
      builder: (context, state) {
        final bool isLoading = state is SslPaymentLoadingState;

        return PopScope(
          canPop: !isLoading,
          child: Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
            backgroundColor: Colors.white,
            insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
            child: Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Select payment method',
                        style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      IconButton(
                        onPressed: isLoading ? null : () => Navigator.pop(context),
                        icon: Icon(Icons.close_rounded, size: 20.sp, color: Colors.grey.shade600),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        splashRadius: 20.r,
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),

                  // Subtitle
                  Text(
                    'Choose how you would like to pay. Total due: ৳${amountFormatter(dueAmount.round())} BDT (incl. 1.5% convenience fee).',
                    style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600, height: 1.3),
                  ),
                  SizedBox(height: 20.h),

                  // SSL Commerz Option Card
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                    decoration: BoxDecoration(
                      color: AppColors.seed.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: AppColors.seed, width: 1.5),
                      boxShadow: [BoxShadow(color: AppColors.seed.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 2))],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44.w,
                          height: 44.w,
                          padding: EdgeInsets.all(6.w),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Image.asset(AppImages.ssl, fit: BoxFit.contain),
                        ),
                        SizedBox(width: 14.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Pay with SSL Commerz',
                                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: AppColors.seed),
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                'Credit/Debit Card, Mobile Banking',
                                style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade500),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 20.w,
                          height: 20.w,
                          decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.seed),
                          child: Icon(Icons.check_rounded, size: 13.sp, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24.h),

                  // Buttons (Cancel & Pay)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                            side: BorderSide(color: Colors.grey.shade300),
                          ),
                          onPressed: isLoading ? null : () => Navigator.pop(context),
                          child: Text(
                            'Cancel',
                            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.seed,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                          ),
                          onPressed: isLoading
                              ? null
                              : () {
                                  context.read<PaymentBloc>().add(SslPaymentEvent(invoiceId: invoiceId));
                                },
                          child: isLoading
                              ? SizedBox(
                                  height: 20.h,
                                  width: 20.h,
                                  child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.credit_card_rounded, size: 16.sp),
                                    SizedBox(width: 6.w),
                                    Flexible(
                                      child: Text(
                                        'Pay ৳${amountFormatter(dueAmount.round())}',
                                        style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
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
      },
    );
  }
}
