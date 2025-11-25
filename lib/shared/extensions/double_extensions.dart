/// Extension methods for double values to enhance financial calculations and formatting
extension DoubleExtensions on double {
  /// Format as currency with proper number formatting
  String toCurrency({String currency = 'RWF', bool showSymbol = true}) {
    final formatted = this % 1 == 0 ? toStringAsFixed(0) : toStringAsFixed(2);
    
    // Add thousand separators for better readability
    final parts = formatted.split('.');
    final integerPart = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (Match match) => '${match[1]},',
    );
    
    final formattedNumber = parts.length > 1 ? '$integerPart.${parts[1]}' : integerPart;
    
    return showSymbol ? '$formattedNumber $currency' : formattedNumber;
  }

  /// Format as percentage
  String toPercentage({int decimals = 1}) {
    return '${toStringAsFixed(decimals)}%';
  }

  /// Clamp between min and max
  double clampDouble(double min, double max) {
    return clamp(min, max).toDouble();
  }

  /// Format as compact currency (e.g., 1.2K, 1.5M)
  String toCompactCurrency({String currency = 'RWF'}) {
    if (abs() >= 1000000) {
      final millions = this / 1000000;
      return '${millions.toStringAsFixed(1)}M $currency';
    } else if (abs() >= 1000) {
      final thousands = this / 1000;
      return '${thousands.toStringAsFixed(1)}K $currency';
    }
    return toCurrency(currency: currency);
  }

  /// Check if the number is positive (income)
  bool get isIncome => this > 0;

  /// Check if the number is negative (expense)
  bool get isExpense => this < 0;

  /// Get absolute value as a double
  double get absoluteValue => abs();

  /// Round to nearest currency unit (e.g., nearest 50 for RWF)
  double roundToCurrencyUnit({double unit = 50.0}) {
    return (this / unit).round() * unit;
  }

  /// Convert to signed string with + or - prefix
  String toSignedString({int decimals = 2}) {
    final sign = this >= 0 ? '+' : '';
    return '$sign${toStringAsFixed(decimals)}';
  }

  /// Calculate percentage of a total
  double percentageOf(double total) {
    if (total == 0) return 0.0;
    return (this / total) * 100;
  }

  /// Apply percentage calculation (e.g., 1000.applyPercentage(15) = 150)
  double applyPercentage(double percentage) {
    return this * (percentage / 100);
  }
}
