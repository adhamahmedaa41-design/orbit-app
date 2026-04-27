class Validators {
  Validators._();

  static String? email(String? value) {
    if (value == null || value.isEmpty) return 'Email is required';
    // Broadened regex: allows +, longer TLDs, and most valid email formats
    final regex = RegExp(r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$');
    if (!regex.hasMatch(value.trim())) return 'Invalid email format';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Min. 6 characters';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Please confirm password';
    if (value != password) return 'Passwords do not match';
    return null;
  }

  static String? name(String? value) {
    if (value == null || value.isEmpty) return 'Name is required';
    if (value.trim().length < 3) return 'Min. 3 characters';
    if (value.trim().length > 30) return 'Max. 30 characters';
    return null;
  }

  static String? braceletCode(String? value) {
    if (value == null || value.isEmpty) return 'Bracelet code is required';
    final trimmed = value.trim();
    if (trimmed.length < 6) return 'Min. 6 characters';
    if (trimmed.length > 20) return 'Max. 20 characters';
    final regex = RegExp(r'^[a-zA-Z0-9]+$');
    if (!regex.hasMatch(trimmed)) return 'Only alphanumeric characters';
    return null;
  }

  static String? required(String? value, [String field = 'This field']) {
    if (value == null || value.isEmpty) return '$field is required';
    return null;
  }

  static String? otp(String? value) {
    if (value == null || value.isEmpty) return 'OTP is required';
    if (value.length != 6) return 'OTP must be 6 digits';
    if (!RegExp(r'^\d{6}$').hasMatch(value)) return 'OTP must be 6 digits';
    return null;
  }
}
