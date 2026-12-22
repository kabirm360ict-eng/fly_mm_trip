import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:fly_mm_trip/core/widgets/app_alert_dialog.dart';
import 'package:fly_mm_trip/features/home/presentation/widgets/home_header.dart';
import 'package:fly_mm_trip/features/home/presentation/widgets/home_service_tabs.dart';
import 'package:fly_mm_trip/features/home/presentation/widgets/home_exclusive_deals.dart';
import 'package:fly_mm_trip/features/home/presentation/widgets/home_latest_travel_guides.dart';
import 'package:fly_mm_trip/features/home/presentation/widgets/home_popular_destinations.dart';
import 'package:fly_mm_trip/features/home/presentation/widgets/home_bottom_nav_bar.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/navigation_service.dart';
import '../../../account/presentation/pages/account_page.dart';
import '../../../auth/presentation/pages/sign_in_page.dart';
import '../../../flight_booking_history/presentation/pages/my_booking_lists.dart';
import '../../../flight/presentation/bloc/airlines/airlines_bloc.dart';
import '../bloc/article/article_bloc.dart';
import '../bloc/my_review/my_review_bloc.dart';
import '../bloc/special_offer/special_offer_bloc.dart';
import '../../../update/presentation/bloc/version_bloc.dart';
import '../../../update/presentation/utilities/update_dialog.dart';
// import '../widgets/greeting_dialog.dart';
import '../widgets/home_customer_reviews.dart';
import '../widgets/home_why_choose_us.dart';
import 'offer_page.dart';

class HomePage extends StatefulWidget {
  final int initialIndex;
  final bool showGreeting;
  const HomePage({super.key, this.initialIndex = 0, this.showGreeting = false});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late int _currentIndex;
  final Set<int> _loadedTabs = {0};
  late final ScrollController _homeScrollController;
  final ValueNotifier<bool> _isStickyVisible = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _loadedTabs.add(_currentIndex);
    _homeScrollController = ScrollController();
    _homeScrollController.addListener(_onHomeScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<VersionBloc>().add(GetAppVersion());
      context.read<AirlinesBloc>().add(const GetAirlinesEvent(limit: 50));
      context.read<MyReviewBloc>().add(const GetMyReviewEvent());
      context.read<SpecialOfferBloc>().add(const GetSpecialOfferEvent());
      context.read<ArticleBloc>().add(const GetArticlesEvent());

      // if (widget.showGreeting) {
      //   Future.delayed(const Duration(milliseconds: 350), () {
      //     if (mounted) {
      //       GreetingDialog.show(context);
      //     }
      //   });
      // }
    });
  }

  void _onHomeScroll() {
    if (!_homeScrollController.hasClients) return;
    final shouldShow = _homeScrollController.offset >= 210.h;
    if (_isStickyVisible.value != shouldShow) {
      _isStickyVisible.value = shouldShow;
    }
  }

  @override
  void dispose() {
    _homeScrollController.removeListener(_onHomeScroll);
    _homeScrollController.dispose();
    _isStickyVisible.dispose();
    super.dispose();
  }

  void _onTabChanged(int index) {
    if (index == 2 && !AuthService.isLoggedIn) {
      Navigator.pushNamed(context, AppRoutes.signIn, arguments: SignInPageArgs(targetRoute: AppRoutes.myBookingLists));
      return;
    }
    if (_currentIndex == index && index == 0) {
      if (_homeScrollController.hasClients && _homeScrollController.offset > 0) {
        _homeScrollController.animateTo(0, duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
      }
      return;
    }
    setState(() {
      _currentIndex = index;
      _loadedTabs.add(index);
    });
  }

  void _showExitDialog(BuildContext context) {
    AppAlertDialog.show(
      context,
      type: AppAlertType.warning,
      title: 'Exit App',
      message: 'Are you sure you want to exit the app?',
      confirmText: 'Exit',
      cancelText: 'Cancel',
      icon: Icons.exit_to_app_rounded,
      onConfirm: () {
        SystemNavigator.pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_currentIndex != 0) {
          setState(() {
            _currentIndex = 0;
          });
        } else {
          _showExitDialog(context);
        }
      },
      child: BlocListener<VersionBloc, VersionState>(
        listener: (context, state) {
          if (state is AppPausedState || state is AppForceUpdateState || state is UpdateAvailableState) {
            showUpdateDialog(state: state, context: context);
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.scaffoldBg,
          body: SafeArea(
            top: false,
            child: Stack(
              children: [
                IndexedStack(
                  index: _currentIndex,
                  children: [
                    _buildHomeContent(),
                    _loadedTabs.contains(1) ? const OfferPage(fromBottomNav: true) : const SizedBox.shrink(),
                    _loadedTabs.contains(2) ? const MyBookingLists(showBackButton: false, fromBottomNav: true) : const SizedBox.shrink(),
                    _loadedTabs.contains(3) ? const AccountPage(fromBottomNav: true) : const SizedBox.shrink(),
                  ],
                ),
                _buildStickyServiceBar(),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: HomeBottomNavBar(currentIndex: _currentIndex, onIndexChanged: _onTabChanged),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStickyServiceBar() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: ValueListenableBuilder<bool>(
        valueListenable: _isStickyVisible,
        builder: (context, isVisible, child) {
          final showSticky = isVisible && _currentIndex == 0;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: showSticky
                ? const SystemUiOverlayStyle(
                    statusBarColor: Colors.transparent,
                    statusBarIconBrightness: Brightness.dark,
                    statusBarBrightness: Brightness.light,
                  )
                : const SystemUiOverlayStyle(
                    statusBarColor: Colors.transparent,
                    statusBarIconBrightness: Brightness.light,
                    statusBarBrightness: Brightness.dark,
                  ),
            child: AnimatedSlide(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              offset: showSticky ? Offset.zero : const Offset(0, -1.0),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                opacity: showSticky ? 1.0 : 0.0,
                child: IgnorePointer(
                  ignoring: !showSticky,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: const Border(bottom: BorderSide(color: AppColors.borderLight, width: 1.0)),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3))],
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 4.h),
                        child: const HomeServiceTabs(isSticky: true),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHomeContent() {
    return SingleChildScrollView(
      controller: _homeScrollController,
      padding: EdgeInsets.only(bottom: 100.h),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HomeHeader(),
          SizedBox(height: 18.h),
          const HomePopularDestinationsSection(),
          SizedBox(height: 12.h),
          const HomeExclusiveDealsSection(),
          SizedBox(height: 12.h),
          const HomeWhyChooseUsSection(),
          SizedBox(height: 12.h),
          const HomeLatestTravelGuidesSection(),
          SizedBox(height: 14.h),
          const HomeCustomerReviewsSection(),
        ],
      ),
    );
  }
}
