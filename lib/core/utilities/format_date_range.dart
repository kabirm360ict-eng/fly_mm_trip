import 'package:flutter/material.dart';

String formatDateRange(DateTimeRange? range) {
  if (range == null) return 'Date Range';
  const m = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${range.start.day} ${m[range.start.month - 1]} - ${range.end.day} ${m[range.end.month - 1]}';
}
