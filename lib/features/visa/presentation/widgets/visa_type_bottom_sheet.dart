import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import '../bloc/visa_bloc.dart';
import '../../domain/entities/visa_type_response_entities.dart';

class VisaTypeBottomSheet extends StatefulWidget {
  final Function(String name, String id) onSelect;

  const VisaTypeBottomSheet({super.key, required this.onSelect});

  static void show(BuildContext context, {required Function(String name, String id) onSelect}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
      builder: (context) => VisaTypeBottomSheet(onSelect: onSelect),
    );
  }

  @override
  State<VisaTypeBottomSheet> createState() => _VisaTypeBottomSheetState();
}

class _VisaTypeBottomSheetState extends State<VisaTypeBottomSheet> {
  final TextEditingController _searchController = TextEditingController();

  final ValueNotifier<List<VisaTypeResponseDataEntities>> _allTypes = ValueNotifier([]);
  final ValueNotifier<List<VisaTypeResponseDataEntities>> _filteredTypes = ValueNotifier([]);

  @override
  void initState() {
    super.initState();
    context.read<VisaBloc>().add(const GetVisaTypesEvent());
  }

  void _filterTypes(String query) {
    if (query.isEmpty) {
      _filteredTypes.value = List.from(_allTypes.value);
    } else {
      _filteredTypes.value = _allTypes.value.where((type) {
        final searchStr = (type.name ?? '').toLowerCase();
        return searchStr.contains(query.toLowerCase());
      }).toList();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _allTypes.dispose();
    _filteredTypes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      child: Padding(
        padding: EdgeInsets.only(top: 24.h, left: 20.w, right: 20.w, bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Select Visa Type",
                    style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: EdgeInsets.all(4.w),
                      decoration: BoxDecoration(color: Colors.grey.shade200, shape: BoxShape.circle),
                      child: Icon(Icons.close, size: 20.sp, color: Colors.black87),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              Container(
                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12.r)),
                child: TextField(
                  controller: _searchController,
                  onChanged: _filterTypes,
                  decoration: InputDecoration(
                    hintText: "Search type...",
                    hintStyle: TextStyle(color: Colors.grey, fontSize: 14.sp),
                    prefixIcon: Icon(Icons.search, color: Colors.grey, size: 22.sp),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Flexible(
                child: BlocConsumer<VisaBloc, VisaState>(
                  listener: (context, state) {
                    if (state is VisaTypeSuccessState) {
                      _allTypes.value = state.visaTypeResponseEntities.data ?? [];
                      _filterTypes(_searchController.text);
                    }
                  },
                  buildWhen: (previous, current) =>
                      current is VisaTypeLoadingState || current is VisaTypeSuccessState || current is VisaTypeFailureState,
                  builder: (context, state) {
                    if (state is VisaTypeLoadingState) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24.0),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    } else if (state is VisaTypeFailureState) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24.0),
                        child: Center(
                          child: Text(state.message, style: const TextStyle(color: Colors.red)),
                        ),
                      );
                    }

                    return ValueListenableBuilder<List<VisaTypeResponseDataEntities>>(
                      valueListenable: _filteredTypes,
                      builder: (context, filteredList, child) {
                        return filteredList.isEmpty
                            ? Padding(
                                padding: EdgeInsets.symmetric(vertical: 24.h),
                                child: Center(
                                  child: Text(
                                    "No visa type found",
                                    style: TextStyle(color: Colors.grey, fontSize: 14.sp),
                                  ),
                                ),
                              )
                            : ListView.separated(
                                shrinkWrap: true,
                                padding: EdgeInsets.only(bottom: 24.h),
                                itemCount: filteredList.length,
                                separatorBuilder: (context, index) => Divider(color: Colors.grey.shade200, height: 1),
                                itemBuilder: (context, index) {
                                  final type = filteredList[index];
                                  return ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: Container(
                                      padding: EdgeInsets.all(8.w),
                                      decoration: BoxDecoration(color: AppColors.seedLightest, shape: BoxShape.circle),
                                      child: HugeIcon(icon: HugeIcons.strokeRoundedPassport, color: AppColors.seed, size: 20.sp),
                                    ),
                                    title: Text(
                                      type.name ?? '',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp, color: Colors.black87),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    onTap: () {
                                      widget.onSelect(type.name ?? '', type.name ?? '');
                                      Navigator.pop(context);
                                    },
                                  );
                                },
                              );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
