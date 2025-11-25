/// Extension methods for String to enhance text manipulation and validation
extension StringExtensions on String {
  /// Capitalize first letter of the string
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }

  /// Capitalize first letter of each word (Title Case)
  String toTitleCase() {
    if (isEmpty) return this;
    return split(' ')
        .map((word) => word.isEmpty ? word : word.capitalize())
        .join(' ');
  }

  /// Check if string is a valid email address
  bool isEmail() {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(this);
  }

  /// Check if string is a valid Rwandan phone number
  bool isPhoneNumber() {
    final cleanNumber = replaceAll(RegExp(r'[\s\-\(\)]'), '');
    return RegExp(r'^(250|0?7[2-9])\d{8}$').hasMatch(cleanNumber);
  }

  /// Check if string is a valid international phone number
  bool isInternationalPhoneNumber() {
    final cleanNumber = replaceAll(RegExp(r'[\s\-\(\)\+]'), '');
    return RegExp(r'^\d{7,15}$').hasMatch(cleanNumber);
  }

  /// Truncate string with ellipsis
  String truncate(int maxLength, {String suffix = '...'}) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}$suffix';
  }

  /// Remove all whitespace characters
  String removeWhitespace() {
    return replaceAll(RegExp(r'\s+'), '');
  }

  /// Check if string contains only numbers
  bool isNumeric() {
    return RegExp(r'^-?\d+\.?\d*$').hasMatch(this);
  }

  /// Parse string to double safely (returns null if invalid)
  double? toDoubleOrNull() {
    try {
      return double.parse(replaceAll(',', ''));
    } catch (e) {
      return null;
    }
  }

  /// Parse string to int safely (returns null if invalid)
  int? toIntOrNull() {
    try {
      return int.parse(replaceAll(',', ''));
    } catch (e) {
      return null;
    }
  }

  /// Check if string is a valid currency amount
  bool isValidCurrency() {
    final cleanString = replaceAll(RegExp(r'[,\s]'), '');
    return RegExp(r'^\d+\.?\d{0,2}$').hasMatch(cleanString);
  }

  /// Extract numbers from string (useful for parsing transaction SMS)
  String extractNumbers() {
    return replaceAll(RegExp(r'[^\d.]'), '');
  }

  /// Mask sensitive information (e.g., card numbers, account numbers)
  String maskSensitive({int visibleStart = 4, int visibleEnd = 4, String maskChar = '*'}) {
    if (length <= visibleStart + visibleEnd) return this;
    
    final start = substring(0, visibleStart);
    final end = substring(length - visibleEnd);
    final middle = maskChar * (length - visibleStart - visibleEnd);
    
    return '$start$middle$end';
  }

  /// Check if string is empty or contains only whitespace
  bool get isBlank => trim().isEmpty;

  /// Check if string is not empty and contains non-whitespace characters
  bool get isNotBlank => !isBlank;

  /// Convert string to snake_case
  String toSnakeCase() {
    return replaceAllMapped(
      RegExp(r'[A-Z]'),
      (match) => '_${match.group(0)!.toLowerCase()}',
    ).replaceFirst('_', '');
  }

  /// Convert string to camelCase
  String toCamelCase() {
    if (isEmpty) return this;
    final words = split(RegExp(r'[\s_-]+'));
    if (words.isEmpty) return this;
    
    return words.first.toLowerCase() + 
           words.skip(1).map((word) => word.capitalize()).join();
  }

  /// Format as currency input (add commas for thousands)
  String formatAsCurrencyInput() {
    if (isEmpty) return this;
    final number = replaceAll(',', '');
    if (!isNumeric()) return this;
    
    final parts = number.split('.');
    final integerPart = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (Match match) => '${match[1]},',
    );
    
    return parts.length > 1 ? '$integerPart.${parts[1]}' : integerPart;
  }

  /// Validate password strength
  bool isStrongPassword() {
    return length >= 8 &&
           RegExp(r'[A-Z]').hasMatch(this) &&
           RegExp(r'[a-z]').hasMatch(this) &&
           RegExp(r'\d').hasMatch(this) &&
           RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(this);
  }

  /// Get initials from name (e.g., "John Doe" -> "JD")
  String getInitials({int maxInitials = 2}) {
    final words = trim().split(RegExp(r'\s+'));
    return words
        .take(maxInitials)
        .map((word) => word.isEmpty ? '' : word[0].toUpperCase())
        .join();
  }

  /// Clean phone number for storage (remove formatting)
  String cleanPhoneNumber() {
    return replaceAll(RegExp(r'[\s\-\(\)\+]'), '');
  }

  /// Format phone number for display
  String formatPhoneNumber() {
    final clean = cleanPhoneNumber();
    if (clean.startsWith('250') && clean.length == 12) {
      return '+${clean.substring(0, 3)} ${clean.substring(3, 6)} ${clean.substring(6, 9)} ${clean.substring(9)}';
    } else if (clean.startsWith('07') && clean.length == 10) {
      return '${clean.substring(0, 3)} ${clean.substring(3, 6)} ${clean.substring(6)}';
    }
    return this;
  }
}
