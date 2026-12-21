import 'package:flutter/material.dart';

class FlightBookingFareNotifier {
  final ValueNotifier<bool> isEditingFare = ValueNotifier<bool>(false);
  final ValueNotifier<bool> isCustomFareSaved = ValueNotifier<bool>(false);
  final ValueNotifier<bool> isGrossFareSelected = ValueNotifier<bool>(false);

  final TextEditingController baseFareController = TextEditingController();
  final TextEditingController taxesController = TextEditingController();
  final TextEditingController aitController = TextEditingController();
  final TextEditingController discountController = TextEditingController();

  double? customBaseFare;
  double? customTaxes;
  double? customAit;
  double? customDiscount;

  void dispose() {
    isEditingFare.dispose();
    isCustomFareSaved.dispose();
    isGrossFareSelected.dispose();
    baseFareController.dispose();
    taxesController.dispose();
    aitController.dispose();
    discountController.dispose();
  }

  double parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }
}
