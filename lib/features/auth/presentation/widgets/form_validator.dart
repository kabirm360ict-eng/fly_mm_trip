class FormValidators {
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  static final RegExp _uppercaseRegex = RegExp(r'[A-Z]');
  static final RegExp _lowercaseRegex = RegExp(r'[a-z]');
  static final RegExp _numberRegex = RegExp(r'[0-9]');
  static final RegExp _specialCharRegex = RegExp(r'[!@#\$%\^&\*\(\)_\+\-=\[\]\{\};:"\\|,.<>\/\?~`]');

  static bool hasMinLength(String value) => value.length >= 8;
  static bool hasUppercase(String value) => _uppercaseRegex.hasMatch(value);
  static bool hasLowercase(String value) => _lowercaseRegex.hasMatch(value);
  static bool hasNumber(String value) => _numberRegex.hasMatch(value);
  static bool hasSpecialChar(String value) => _specialCharRegex.hasMatch(value);

  /// Light validator for Log In so existing users with older passwords are not locked out.
  static String? validateLoginPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    return null;
  }

  /// Strict validator for Sign Up, Change Password, and Reset Password.
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (!hasMinLength(value)) {
      return 'Password must be at least 8 characters';
    }
    if (!hasUppercase(value)) {
      return 'Include at least 1 uppercase letter (A–Z)';
    }
    if (!hasLowercase(value)) {
      return 'Include at least 1 lowercase letter (a–z)';
    }
    if (!hasNumber(value)) {
      return 'Include at least 1 number (0–9)';
    }
    if (!hasSpecialChar(value)) {
      return 'Include at least 1 special character (!@#\$...)';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != password) {
      return 'Passwords do not match';
    }
    return null;
  }

  static String? validateFullName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Full name is required';
    }
    if (value.length < 3) {
      return 'Name must be at least 3 characters';
    }
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) {
      return 'Name can only contain letters and spaces';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    if (!RegExp(r'^[0-9+\-\s()]+$').hasMatch(value)) {
      return 'Please enter a valid phone number';
    }
    if (value.replaceAll(RegExp(r'[^\d]'), '').length < 11) {
      return 'Must contain 11 digits';
    }
    if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
      return 'Must contain only digits';
    }
    return null;
  }
}
