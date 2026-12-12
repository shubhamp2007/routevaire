class AuthValidators {
  AuthValidators._();

  static final RegExp emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
  );
  static final RegExp noWhitespaceRegex = RegExp(r'^\S+$');
  static final RegExp uppercaseRegex = RegExp(r'[A-Z]');
  static final RegExp lowercaseRegex = RegExp(r'[a-z]');
  static final RegExp digitRegex = RegExp(r'[0-9]');
  static final RegExp specialCharRegex = RegExp(r'[^a-zA-Z0-9\s]');
  static final RegExp otpRegex = RegExp(r'^[0-9]{6}$');

  static String? email(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Email is required';
    if (!emailRegex.hasMatch(trimmed)) return 'Invalid email';
    return null;
  }

  static String? strongPassword(String value) {
    if (value.isEmpty) return 'Password is required';
    if (value.length < 8 || value.length > 72) {
      return 'Password must be 8–72 characters';
    }
    if (!noWhitespaceRegex.hasMatch(value)) {
      return 'Password cannot contain spaces';
    }
    if (!uppercaseRegex.hasMatch(value)) {
      return 'Include at least 1 uppercase letter';
    }
    if (!lowercaseRegex.hasMatch(value)) {
      return 'Include at least 1 lowercase letter';
    }
    if (!digitRegex.hasMatch(value)) {
      return 'Include at least 1 digit';
    }
    if (!specialCharRegex.hasMatch(value)) {
      return 'Include at least 1 special character';
    }
    return null;
  }

  static String? confirmPassword(String value, String password) {
    if (value != password) return 'Passwords doesn\'t match';
    return null;
  }

  static String? requiredField(String value, String label) {
    if (value.isEmpty) return '$label is required';
    return null;
  }

  static String? otp(String value) {
    if (!otpRegex.hasMatch(value)) return 'Enter a valid 6-digit code';
    return null;
  }
}
