class Validators {
  const Validators._();

  static final _emailRegex = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,}$');
  static final _phoneRegex = RegExp(r'^[6-9]\d{9}$');

  static String? required(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    if (!_emailRegex.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  static String? optionalEmail(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!_emailRegex.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone number is required';
    if (!_phoneRegex.hasMatch(value.trim())) return 'Enter a valid 10-digit phone number';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  /// Accepts either a phone number or an email — used on the login screen
  /// which supports both as an identifier.
  static String? phoneOrEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone or email is required';
    final trimmed = value.trim();
    if (_phoneRegex.hasMatch(trimmed) || _emailRegex.hasMatch(trimmed)) return null;
    return 'Enter a valid phone number or email';
  }
}
