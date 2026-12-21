import 'package:flutter_test/flutter_test.dart';
import 'package:fly_mm_trip/core/utilities/name_sanitizer.dart';

void main() {
  group('NameSanitizer Tests', () {
    test('normalizes smart single quotes and apostrophes', () {
      expect(NameSanitizer.sanitize("O’Hara"), equals("O'Hara"));
      expect(NameSanitizer.sanitize("O‘Hara"), equals("O'Hara"));
      expect(NameSanitizer.sanitize("O`Hara"), equals("O'Hara"));
      expect(NameSanitizer.sanitize("O´Hara"), equals("O'Hara"));
      expect(NameSanitizer.isValid(NameSanitizer.sanitize("O’Hara")), isTrue);
    });

    test('normalizes smart dashes and hyphens', () {
      expect(NameSanitizer.sanitize("Jean–Paul"), equals("Jean-Paul"));
      expect(NameSanitizer.sanitize("Mary—Jane"), equals("Mary-Jane"));
      expect(NameSanitizer.isValid(NameSanitizer.sanitize("Jean–Paul")), isTrue);
    });

    test('normalizes accented characters to ASCII equivalents', () {
      expect(NameSanitizer.sanitize("René"), equals("Rene"));
      expect(NameSanitizer.sanitize("Müller"), equals("Muller"));
      expect(NameSanitizer.isValid(NameSanitizer.sanitize("René")), isTrue);
    });

    test('handles standard names and trims spaces properly', () {
      expect(NameSanitizer.sanitize("  Miguel  "), equals("Miguel"));
      expect(NameSanitizer.sanitize("Dr. Miguel"), equals("Dr Miguel"));
      expect(NameSanitizer.isValid(NameSanitizer.sanitize("Miguel")), isTrue);
    });

    test(r"validNameRegex matches the backend required pattern /^[a-zA-Z\s\-']+$/", () {
      expect(NameSanitizer.validNameRegex.hasMatch("O'Hara"), isTrue);
      expect(NameSanitizer.validNameRegex.hasMatch("O’Hara"), isFalse); // Unicode quote fails
      expect(NameSanitizer.validNameRegex.hasMatch("Miguel"), isTrue);
      expect(NameSanitizer.validNameRegex.hasMatch("Jean-Paul"), isTrue);
    });
  });
}
