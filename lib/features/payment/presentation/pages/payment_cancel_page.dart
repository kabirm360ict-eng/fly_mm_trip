import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../app/routes/app_routes.dart';

class PaymentCancelPage extends StatefulWidget {
  const PaymentCancelPage({super.key});

  @override
  State<PaymentCancelPage> createState() => _PaymentCancelPageState();
}

class _PaymentCancelPageState extends State<PaymentCancelPage> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox.shrink(),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ScaleTransition(
                    scale: Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _animationController, curve: Curves.elasticOut)),
                    child: Container(
                      width: 120.w,
                      height: 120.w,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.orange.withValues(alpha: 0.1)),
                      child: Icon(Icons.warning_amber_rounded, size: 80.w, color: Colors.orange),
                    ),
                  ),
                  SizedBox(height: 32.h),
                  Text(
                    'Payment Cancelled',
                    style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w700, color: Colors.orange),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: 24.h, left: 16.w, right: 16.w),
              child: FilledButton(
                onPressed: () {
                  Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.orange,
                  minimumSize: Size(double.infinity, 48.h),
                ),
                child: Text(
                  'Back to Home',
                  style: TextStyle(fontSize: 14.sp, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
