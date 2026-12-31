import 'package:flutter/material.dart';

class MultiCityLeg {
  final String from;
  final String fromCode;
  final String to;
  final String toCode;
  final DateTime date;

  MultiCityLeg({required this.from, required this.fromCode, required this.to, required this.toCode, required this.date});
}

class FlightSearchStateManager {
  late final ValueNotifier<DateTime> returnDate;
  final ValueNotifier<List<MultiCityLeg>> multiCityLegs;

  FlightSearchStateManager({required DateTime initialDate, required this.multiCityLegs}) {
    returnDate = ValueNotifier<DateTime>(initialDate.add(const Duration(days: 2)));
  }

  void dispose() {
    returnDate.dispose();
  }

  void swapLocations({
    required ValueNotifier<String> fromCity,
    required ValueNotifier<String> fromCode,
    required ValueNotifier<String> toCity,
    required ValueNotifier<String> toCode,
  }) {
    final tempCity = fromCity.value;
    final tempCode = fromCode.value;

    fromCity.value = toCity.value;
    fromCode.value = toCode.value;

    toCity.value = tempCity;
    toCode.value = tempCode;
  }

  void swapMultiCityLocations(int index) {
    final legs = List<MultiCityLeg>.from(multiCityLegs.value);
    final leg = legs[index];
    legs[index] = MultiCityLeg(from: leg.to, fromCode: leg.toCode, to: leg.from, toCode: leg.fromCode, date: leg.date);
    multiCityLegs.value = legs;
  }

  void updateMultiCityLeg(int index, MultiCityLeg updatedLeg) {
    final legs = List<MultiCityLeg>.from(multiCityLegs.value);
    legs[index] = updatedLeg;
    multiCityLegs.value = legs;
  }

  void addMultiCityLeg() {
    if (multiCityLegs.value.length < 6) {
      final legs = List<MultiCityLeg>.from(multiCityLegs.value);
      final lastLeg = legs.last;
      legs.add(
        MultiCityLeg(
          from: lastLeg.to,
          fromCode: lastLeg.toCode,
          to: "Select Destination",
          toCode: "",
          date: lastLeg.date.add(const Duration(days: 2)),
        ),
      );
      multiCityLegs.value = legs;
    }
  }

  void removeMultiCityLeg(int index) {
    if (multiCityLegs.value.length > 2) {
      final legs = List<MultiCityLeg>.from(multiCityLegs.value);
      legs.removeAt(index);
      multiCityLegs.value = legs;
    }
  }

  Future<void> selectDatePicker(BuildContext context, ValueNotifier<DateTime> dateNotifier, {DateTime? minDate}) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final effectiveMinDate = minDate ?? today;

    var effectiveInitialDate = dateNotifier.value;
    if (effectiveInitialDate.isBefore(effectiveMinDate)) {
      effectiveInitialDate = effectiveMinDate;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: effectiveInitialDate,
      firstDate: effectiveMinDate,
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(
            context,
          ).copyWith(colorScheme: Theme.of(context).colorScheme.copyWith(primary: Theme.of(context).colorScheme.primary)),
          child: child!,
        );
      },
    );
    if (picked != null && picked != dateNotifier.value) {
      dateNotifier.value = picked;
    }
  }

  Future<void> selectMultiCityDate(int index, BuildContext context) async {
    final legs = List<MultiCityLeg>.from(multiCityLegs.value);
    final currentLeg = legs[index];

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final minDate = index == 0 ? today : legs[index - 1].date;

    var effectiveInitialDate = currentLeg.date;
    if (effectiveInitialDate.isBefore(minDate)) {
      effectiveInitialDate = minDate;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: effectiveInitialDate,
      firstDate: minDate,
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(
            context,
          ).copyWith(colorScheme: Theme.of(context).colorScheme.copyWith(primary: Theme.of(context).colorScheme.primary)),
          child: child!,
        );
      },
    );

    if (picked != null && picked != currentLeg.date) {
      legs[index] = MultiCityLeg(
        from: currentLeg.from,
        fromCode: currentLeg.fromCode,
        to: currentLeg.to,
        toCode: currentLeg.toCode,
        date: picked,
      );

      // Keep a 2-day gap for any subsequent leg that is on or before the previous leg's date.
      var previousDate = picked;
      for (int i = index + 1; i < legs.length; i++) {
        if (!legs[i].date.isAfter(previousDate)) {
          final adjustedDate = previousDate.add(const Duration(days: 2));
          legs[i] = MultiCityLeg(
            from: legs[i].from,
            fromCode: legs[i].fromCode,
            to: legs[i].to,
            toCode: legs[i].toCode,
            date: adjustedDate,
          );
        }
        previousDate = legs[i].date;
      }

      multiCityLegs.value = legs;
    }
  }
}
