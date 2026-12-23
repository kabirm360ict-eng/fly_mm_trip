import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constant/app_sizes.dart';
import '../../../../core/utilities/name_sanitizer.dart';
import '../../../traveler/data/models/create_traveler_request_model.dart';
import '../../../traveler/domain/entities/get_travelers_entities.dart';
import '../../../traveler/presentation/bloc/get_travelers/get_travelers_bloc.dart';

class FavoriteTravelerDropdown extends StatefulWidget {
  final ValueChanged<CreateTravelerRequestModel> onSelected;
  final String travelerType; // 'ADT', 'C02-C11', 'INF'

  const FavoriteTravelerDropdown({super.key, required this.onSelected, required this.travelerType});

  @override
  State<FavoriteTravelerDropdown> createState() => _FavoriteTravelerDropdownState();
}

class _FavoriteTravelerDropdownState extends State<FavoriteTravelerDropdown> {
  final ValueNotifier<String?> _selectedKeyNotifier = ValueNotifier<String?>(null);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<GetTravelersBloc>().state;
      if (state is! GetTravelersSuccessState) {
        context.read<GetTravelersBloc>().add(const FetchGetTravelersEvent(limit: 50));
      }
    });
  }

  @override
  void dispose() {
    _selectedKeyNotifier.dispose();
    super.dispose();
  }

  CreateTravelerRequestModel _mapEntityToModel(BuildContext context, GetTravelersDataEntities entity) {
    return CreateTravelerRequestModel(
      midName: NameSanitizer.sanitize(entity.midName?.toString()),
      surName: NameSanitizer.sanitize(entity.surName?.toString()),
      dateOfBirth: entity.dateOfBirth,
      passportNumber: entity.passportNumber?.toString() ?? '',
      passportExpireDate: entity.passportExpireDate,
      phone: entity.phone?.toString() ?? '',
      email: entity.email?.toString() ?? '',
      reference: entity.reference?.toString() ?? '', // Title
      gender: entity.gender?.toString() ?? '',
      country: entity.nationality?.toString() ?? '',
      // city: '',
    );
  }

  bool _isAdultType(String? type) {
    if (type == null || type.isEmpty) return true;
    final upper = type.toUpperCase().trim();
    return upper == 'ADT' || upper == 'ADULT';
  }

  bool _isChildType(String? type) {
    if (type == null) return false;
    final upper = type.toUpperCase().trim();
    if (upper == 'CHD' || upper == 'CHILD') return true;
    final childTypes = ['C02', 'C03', 'C04', 'C05', 'C06', 'C07', 'C08', 'C09', 'C10', 'C11'];
    return childTypes.contains(upper);
  }

  bool _isInfantType(String? type) {
    if (type == null) return false;
    final upper = type.toUpperCase().trim();
    return upper == 'INF' || upper == 'INFANT';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetTravelersBloc, GetTravelersState>(
      builder: (context, travelersState) {
        final travelers = (travelersState is GetTravelersSuccessState)
            ? travelersState.getTravelersEntities.data ?? []
            : <GetTravelersDataEntities>[];

        final dataMap = <String, Map<String, dynamic>>{};
        final Set<String> seenNames = {};

        dataMap['new'] = {'name': 'New Traveler', 'model': const CreateTravelerRequestModel()};

        for (var i = 0; i < travelers.length; i++) {
          final t = travelers[i];
          final tType = t.type?.toString() ?? '';

          bool matches = false;
          if (_isAdultType(widget.travelerType)) {
            matches = _isAdultType(tType);
          } else if (_isChildType(widget.travelerType)) {
            matches = _isChildType(tType);
          } else if (_isInfantType(widget.travelerType)) {
            matches = _isInfantType(tType);
          }

          if (matches) {
            final name = '${t.midName ?? ''} ${t.surName ?? ''}'.trim();
            final nameLower = name.toLowerCase();

            if (nameLower.isNotEmpty && !seenNames.contains(nameLower)) {
              seenNames.add(nameLower);
              final key = t.id?.toString() ?? 'traveler_$i';
              dataMap[key] = {'model': _mapEntityToModel(context, t), 'name': name};
            }
          }
        }

        if (_selectedKeyNotifier.value == null || !dataMap.containsKey(_selectedKeyNotifier.value)) {
          _selectedKeyNotifier.value = dataMap.keys.first;
          final initialData = dataMap[_selectedKeyNotifier.value]!;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            widget.onSelected(initialData['model'] as CreateTravelerRequestModel);
          });
        }

        return ValueListenableBuilder<String?>(
          valueListenable: _selectedKeyNotifier,
          builder: (context, selectedKey, _) {
            return DropdownButtonFormField<String>(
              isExpanded: true,
              // ignore: deprecated_member_use
              value: selectedKey,
              decoration: InputDecoration(
                hintText: 'Select from favourite travelers',
                hintStyle: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radius),
                  borderSide: BorderSide(color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.4)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radius),
                  borderSide: BorderSide(color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3)),
                ),
              ),
              items: dataMap.entries.map((entry) {
                return DropdownMenuItem<String>(
                  value: entry.key,
                  child: Text(
                    entry.value['name'] as String,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13),
                  ),
                );
              }).toList(),
              onChanged: (key) {
                if (key != null && dataMap.containsKey(key)) {
                  _selectedKeyNotifier.value = key;
                  widget.onSelected(dataMap[key]!['model'] as CreateTravelerRequestModel);
                }
              },
            );
          },
        );
      },
    );
  }
}