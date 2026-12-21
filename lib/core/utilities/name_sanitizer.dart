import 'package:flutter/services.dart';

class NameSanitizer {
  /// Regular expression matching the airline/backend required name pattern:
  /// /^[a-zA-Z\s\-']+$/
  static final RegExp validNameRegex = RegExp(r"^[a-zA-Z\s\-']+$");

  /// Transliterates/normalizes accented characters and diacritics to basic Latin ASCII
  static String removeDiacritics(String str) {
    // Common Latin ligatures
    String result = str
        .replaceAll('Æ', 'AE')
        .replaceAll('æ', 'ae')
        .replaceAll('Œ', 'OE')
        .replaceAll('œ', 'oe')
        .replaceAll('ß', 'ss');

    const withDia =
        'ÀÁÂÃÄÅàáâãäåĀāĂăĄąÇçĆćĈĉĊċČčÐđĎďÈÉÊËèéêëĒēĔĕĖėĘęĚěĜĝĞğĠġĢģĤĥĦħÌÍÎÏìíîïĨĩĪīĬĭĮįİıĴĵĶķĸĹĺĻļĽľĿŀŁłÑñŃńŅņŇňŉŊŋÒÓÔÕÖØòóôõöøŌōŎŏŐőŔŕŖŗŘřŚśŜŝŞşŠšſŢţŤťŦŧÙÚÛÜùúûüŨũŪūŬŭŮůŰűŲųŴŵÝýÿŶŷŸŹźŻżŽž';
    const withoutDia =
        'AAAAAAaaaaaaAaAaAaCcCcCcCcCcDdDdEEEEeeeeEeEeEeEeEeGgGgGgGgHhHhIIIIiiiiIiIiIiIiIiJjKkkLlLlLlLlLlNnNnNnNnnNnOOOOOOooooooOoOoOoRrRrRrSsSsSsSssTtTtTtUUUUuuuuUuUuUuUuUuUuWwYyyYyYZzZzZz';

    final buffer = StringBuffer();
    for (int i = 0; i < result.length; i++) {
      final char = result[i];
      final index = withDia.indexOf(char);
      if (index != -1) {
        buffer.write(withoutDia[index]);
      } else {
        buffer.write(char);
      }
    }
    return buffer.toString();
  }

  /// Sanitizes passenger name so it strictly conforms to `/^[a-zA-Z\s\-']+$/`
  static String sanitize(String? name) {
    if (name == null || name.trim().isEmpty) return '';

    String cleaned = name;

    // 1. Replace smart/curly quotes, modifier apostrophes, and accents with standard ASCII ' (\u0027)
    cleaned = cleaned.replaceAll(
      RegExp(r"[\u2018\u2019\u201A\u201B\u2032\u0060\u00B4\u02BB\u02BC\u201C\u201D\u201E\u201F\u0022]"),
      "'",
    );

    // 2. Replace smart dashes/hyphens with standard ASCII - (\u002D)
    cleaned = cleaned.replaceAll(
      RegExp(r"[\u2010\u2011\u2012\u2013\u2014\u2015\u2212]"),
      "-",
    );

    // 3. Transliterate diacritics to basic Latin letters
    cleaned = removeDiacritics(cleaned);

    // 4. Strip any character not allowed by the backend pattern
    cleaned = cleaned.replaceAll(RegExp(r"[^a-zA-Z\s\-']"), '');

    // 5. Replace multiple consecutive whitespace characters with a single space and trim
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ').trim();

    return cleaned;
  }

  /// Checks if name matches the required backend pattern
  static bool isValid(String? name) {
    if (name == null || name.trim().isEmpty) return false;
    return validNameRegex.hasMatch(name.trim());
  }
}

/// A [TextInputFormatter] that automatically converts smart apostrophes and smart dashes
/// to standard ASCII characters and disallows illegal name characters in real time.
class PassengerNameInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    // Convert smart quotes/dashes immediately
    String formatted = newValue.text
        .replaceAll(
          RegExp(r"[\u2018\u2019\u201A\u201B\u2032\u0060\u00B4\u02BB\u02BC\u201C\u201D\u201E\u201F\u0022]"),
          "'",
        )
        .replaceAll(
          RegExp(r"[\u2010\u2011\u2012\u2013\u2014\u2015\u2212]"),
          "-",
        );

    // Keep only allowed characters
    formatted = formatted.replaceAll(RegExp(r"[^a-zA-Z\s\-']"), '');

    if (formatted == newValue.text) {
      return newValue;
    }

    final selectionIndex = newValue.selection.end;
    final newOffset = formatted.length < selectionIndex ? formatted.length : selectionIndex;

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: newOffset),
    );
  }
}
