import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constant/app_sizes.dart';
import '../widgets/favorite_traveler_dropdown.dart';
import '../widgets/traveler_form.dart';

class PassengerStep extends StatelessWidget {
  final bool isDomestic;
  final int adultCount;
  final int childCount;
  final int infantCount;
  final List<int?> childAges;
  final List<String> childTypes;
  final List<GlobalKey<TravelerFormState>> adultKeys;
  final List<GlobalKey<TravelerFormState>> childKeys;
  final List<GlobalKey<TravelerFormState>> infantKeys;

  const PassengerStep({
    super.key,
    required this.isDomestic,
    required this.adultCount,
    required this.childCount,
    required this.infantCount,
    required this.childAges,
    required this.childTypes,
    required this.adultKeys,
    required this.childKeys,
    required this.infantKeys,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      physics: const ClampingScrollPhysics(),
      shrinkWrap: true,
      children: [
        if (adultCount > 0) _TravelerSection(title: 'Adult', count: adultCount, type: 'ADT', keys: adultKeys, isDomestic: isDomestic),
        if (childCount > 0)
          _TravelerSection(
            title: 'Child',
            count: childCount,
            type: 'CHD',
            keys: childKeys,
            isDomestic: isDomestic,
            exactAges: childAges,
            exactTypes: childTypes,
          ),
        if (infantCount > 0) _TravelerSection(title: 'Infant', count: infantCount, type: 'INF', keys: infantKeys, isDomestic: isDomestic),
      ],
    );
  }
}

class _TravelerSection extends StatelessWidget {
  final String title;
  final int count;
  final String type;
  final List<GlobalKey<TravelerFormState>> keys;
  final bool isDomestic;
  final List<int?>? exactAges;
  final List<String>? exactTypes;

  const _TravelerSection({
    required this.title,
    required this.count,
    required this.type,
    required this.keys,
    required this.isDomestic,
    this.exactAges,
    this.exactTypes,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(count, (index) {
        final formKey = keys[index];
        final childAge = (exactAges != null && exactAges!.length > index) ? exactAges![index] : null;
        final specificType = (exactTypes != null && exactTypes!.length > index) ? exactTypes![index] : type;

        return Padding(
          padding: EdgeInsets.only(bottom: 12.h),
          child: _TravelerCard(
            title: '$title ${index + 1}',
            type: specificType,
            index: index,
            formKey: formKey,
            isDomestic: isDomestic,
            exactAge: childAge,
          ),
        );
      }),
    );
  }
}

class _TravelerCard extends StatefulWidget {
  final String title;
  final String type;
  final int index;
  final GlobalKey<TravelerFormState> formKey;
  final bool isDomestic;
  final int? exactAge;

  const _TravelerCard({
    required this.title,
    required this.type,
    required this.index,
    required this.formKey,
    required this.isDomestic,
    this.exactAge,
  });

  @override
  State<_TravelerCard> createState() => _TravelerCardState();
}

class _TravelerCardState extends State<_TravelerCard> {
  late final ValueNotifier<bool> _isExpandedNotifier;

  @override
  void initState() {
    super.initState();
    final initialExpanded = (widget.type == 'ADT' && widget.index == 0);
    _isExpandedNotifier = ValueNotifier<bool>(initialExpanded);
  }

  @override
  void dispose() {
    _isExpandedNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSizes.radius.r),
        border: Border.all(color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ValueListenableBuilder<bool>(
        valueListenable: _isExpandedNotifier,
        builder: (context, isExpanded, child) {
          return Column(
            children: [
              InkWell(
                onTap: () {
                  _isExpandedNotifier.value = !_isExpandedNotifier.value;
                },
                borderRadius: BorderRadius.circular(AppSizes.radius.r),
                child: Padding(
                  padding: EdgeInsets.all(AppSizes.paddingBody.w),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.person_outline_rounded, size: 20.sp, color: Theme.of(context).colorScheme.primary),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          widget.title,
                          style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface),
                        ),
                      ),
                      Icon(
                        isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedCrossFade(
                firstChild: const SizedBox(width: double.infinity, height: 0),
                secondChild: Padding(
                  padding: EdgeInsets.only(left: AppSizes.paddingBody.w, right: AppSizes.paddingBody.w, bottom: AppSizes.paddingBody.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FavoriteTravelerDropdown(
                        travelerType: widget.type,
                        onSelected: (model) {
                          widget.formKey.currentState?.prefill(model);
                        },
                      ),
                      SizedBox(height: 16.h),
                      TravelerForm(
                        key: widget.formKey,
                        type: widget.type,
                        index: widget.index,
                        isDomestic: widget.isDomestic,
                        exactAge: widget.exactAge,
                      ),
                    ],
                  ),
                ),
                crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 300),
              ),
            ],
          );
        },
      ),
    );
  }
}
