import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppDateTime {
  static String? formatDateTime({dynamic dateTime, String? format}) {
    if (dateTime == null) {
      return null;
    }

    try {
      final dateFormatter = DateFormat(format ?? 'dd MMM yyyy');
      if (dateTime is DateTime) {
        return dateFormatter.format(dateTime.toLocal());
      }

      final DateTime parsedDate = DateTime.parse(dateTime).toLocal();
      return dateFormatter.format(parsedDate);
    } catch (e) {
      debugPrint("object convertDateTime e: $e");
      return null;
    }
  }
}
