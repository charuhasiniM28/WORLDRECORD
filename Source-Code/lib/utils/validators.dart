/// Reusable input validation helpers for Translia forms.
abstract final class Validators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  /// Validates that a user's full name is non-empty and at least 2 characters.
  static String? name(String? value, {int minLength = 2}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your name.';
    }
    if (trimmed.length < minLength) {
      return 'Name must be at least $minLength characters.';
    }
    return null;
  }

  /// Validates that an email address is non-empty and properly formatted.
  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your email address.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  /// Validates that a password is non-empty and meets the minimum length.
  static String? password(String? value, {int minLength = 6}) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Please enter your password.';
    }
    if (raw.length < minLength) {
      return 'Password must be at least $minLength characters.';
    }
    return null;
  }

  /// Validates that confirm password is non-empty and matches [password].
  static String? confirmPassword(String? value, String password) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Please confirm your password.';
    }
    if (raw != password) {
      return 'Passwords do not match.';
    }
    return null;
  }
}
