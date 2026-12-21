import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fly_mm_trip/core/widgets/custom_app_bar.dart';
import '../../../../app/routes/app_routes.dart';
import 'visa_details_page.dart';
import '../bloc/visa_bloc.dart';
import '../widgets/visa_card.dart';
import '../../domain/entities/get_visa_list_response_entities.dart';

class VisaListPageArgs {
  final String countryId;
  final String visaType;
  final String countryName;
  final int adultsCount;
  final int childrenCount;
  final int infantsCount;

  VisaListPageArgs({
    required this.countryId,
    required this.visaType,
    required this.countryName,
    this.adultsCount = 1,
    this.childrenCount = 0,
    this.infantsCount = 0,
  });
}

class VisaListPage extends StatefulWidget {
  final VisaListPageArgs args;

  const VisaListPage({super.key, required this.args});

  @override
  State<VisaListPage> createState() => _VisaListPageState();
}

class _VisaListPageState extends State<VisaListPage> {
  @override
  void initState() {
    super.initState();
    context.read<VisaBloc>().add(GetVisaListEvent(countryId: widget.args.countryId, visaType: widget.args.visaType));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: "Visa options for ${widget.args.countryName.toUpperCase()}"),
      body: BlocBuilder<VisaBloc, VisaState>(
        buildWhen: (previous, current) {
          return current is VisaListLoadingState || current is VisaListFailureState || current is VisaListSuccessState;
        },
        builder: (context, state) {
          if (state is VisaListLoadingState) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is VisaListFailureState) {
            return Center(
              child: Text(state.message, style: const TextStyle(color: Colors.red)),
            );
          } else if (state is VisaListSuccessState) {
            final visaList = state.getVisaListResponseEntities.data ?? [];
            if (visaList.isEmpty) {
              return Center(
                child: Text(
                  "No visa options available.",
                  style: TextStyle(fontSize: 16.sp, color: Colors.grey),
                ),
              );
            }

            return ListView.builder(
              padding: EdgeInsets.all(16.w),
              itemCount: visaList.length,
              itemBuilder: (context, index) {
                final visa = visaList[index];
                return _buildVisaCard(visa);
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildVisaCard(GetVisaListResponseDataEntities visa) {
    return VisaCard(
      visa: visa,
      countryName: widget.args.countryName,
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.visaDetailsPage,
          arguments: VisaDetailsPageArgs(
            visaId: visa.id.toString(),
            countryName: widget.args.countryName,
            adultsCount: widget.args.adultsCount,
            childrenCount: widget.args.childrenCount,
            infantsCount: widget.args.infantsCount,
          ),
        );
      },
    );
  }
}
