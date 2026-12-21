import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MoneyReceiptDateText extends StatelessWidget {
  final dynamic paymentTime;
  final TextStyle? style;
  final String format;

  const MoneyReceiptDateText({super.key, required this.paymentTime, this.style, this.format = 'MMM dd, yyyy, hh:mm a'});

  static const Map<String, int> _monthMap = {
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'aug': 8,
    'sep': 9,
    'oct': 10,
    'nov': 11,
    'dec': 12,
  };

  /// Parses various date formats returned by the backend API:
  /// - Standard ISO-8601 ("2025-09-22T04:39:36.296Z", "2025-03-26 12:46:51")
  /// - JavaScript Date ("Mon Sep 22 2025 11:16:05 GMT+0600 (Bangladesh Standard Time)")
  /// - Slash formats ("20/07/2025 13:14:25" or "20/07/2025")
  /// - Colon milliseconds & GMT ("2025-09-30T12:05:20:954 GMT+0600")
  /// - Compact ISO ("2025-07-10T133307Z")
  static DateTime? parseDateTime(dynamic dateTime) {
    if (dateTime == null) return null;
    if (dateTime is DateTime) return dateTime.toLocal();

    final String raw = dateTime.toString().trim();
    if (raw.isEmpty) return null;

    // 1. Direct standard ISO-8601 parsing
    final direct = DateTime.tryParse(raw);
    if (direct != null) return direct.toLocal();

    // 2. JavaScript Date string: "Mon Sep 22 2025 11:16:05 GMT+0600 (Bangladesh Standard Time)"
    final jsDateMatch = RegExp(r'^[A-Za-z]{3}\s+([A-Za-z]{3})\s+(\d{1,2})\s+(\d{4})\s+(\d{2}):(\d{2}):(\d{2})').firstMatch(raw);
    if (jsDateMatch != null) {
      final month = _monthMap[jsDateMatch.group(1)!.toLowerCase()] ?? 1;
      final day = int.parse(jsDateMatch.group(2)!);
      final year = int.parse(jsDateMatch.group(3)!);
      final hour = int.parse(jsDateMatch.group(4)!);
      final minute = int.parse(jsDateMatch.group(5)!);
      final second = int.parse(jsDateMatch.group(6)!);
      return DateTime(year, month, day, hour, minute, second);
    }

    // 3. Slash formats: "20/07/2025 13:14:25" or "20/07/2025"
    if (raw.contains('/')) {
      final slashParts = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})(?:\s+(\d{2}):(\d{2}):(\d{2}))?').firstMatch(raw);
      if (slashParts != null) {
        final day = int.parse(slashParts.group(1)!);
        final month = int.parse(slashParts.group(2)!);
        final year = int.parse(slashParts.group(3)!);
        final hour = slashParts.group(4) != null ? int.parse(slashParts.group(4)!) : 0;
        final minute = slashParts.group(5) != null ? int.parse(slashParts.group(5)!) : 0;
        final second = slashParts.group(6) != null ? int.parse(slashParts.group(6)!) : 0;
        return DateTime(year, month, day, hour, minute, second);
      }
    }

    // 4. Compact ISO: "2025-07-10T133307Z" -> "2025-07-10T13:33:07Z"
    String normalized = raw.replaceFirstMapped(RegExp(r'T(\d{2})(\d{2})(\d{2})'), (m) => 'T${m[1]}:${m[2]}:${m[3]}');

    // 5. Clean non-standard GMT & colon-milliseconds: "2025-09-30T12:05:20:954 GMT+0600"
    normalized = normalized.replaceAll(RegExp(r'\s*GMT\s*'), '');
    normalized = normalized.replaceAll(RegExp(r'\s+([+-])'), r'$1');
    normalized = normalized.replaceFirst(RegExp(r'(:\d{2}):(\d{3,})'), r'$1.$2');

    final parsedClean = DateTime.tryParse(normalized);
    if (parsedClean != null) return parsedClean.toLocal();

    // 6. Fallback: extract first 19 chars (YYYY-MM-DDTHH:mm:ss)
    if (raw.length >= 19) {
      final sub = DateTime.tryParse(raw.substring(0, 19));
      if (sub != null) return sub.toLocal();
    }

    return null;
  }

  static String formatDate(dynamic paymentTime, {String format = 'MMM dd, yyyy, hh:mm a'}) {
    if (paymentTime == null) return '';
    final parsed = parseDateTime(paymentTime);
    if (parsed != null) {
      return DateFormat(format).format(parsed);
    }
    final s = paymentTime.toString().trim();
    return (s == 'null' || s.isEmpty) ? '' : s;
  }

  @override
  Widget build(BuildContext context) {
    final text = formatDate(paymentTime, format: format);
    if (text.isEmpty) return const SizedBox.shrink();
    return Text(text, style: style);
  }
}
