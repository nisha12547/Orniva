abstract final class AppValidators {
  static String? designName(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Please enter a design name';
    }
    if (trimmed.length < 3) {
      return 'Use at least 3 characters';
    }
    if (trimmed.length > 50) {
      return 'Keep the name under 50 characters';
    }
    return null;
  }

  static String? notes(String? value) {
    if ((value ?? '').length > 300) {
      return 'Keep notes under 300 characters';
    }
    return null;
  }
}
