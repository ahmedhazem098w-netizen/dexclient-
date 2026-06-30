/// Number and currency formatting utilities
class NumberUtils {
  NumberUtils._();

  /// Format amount as Egyptian Pounds (ج.م)
  /// [showSign] adds +/- prefix
  static String formatCurrency(double amount, {bool showSign = false}) {
    final formatted = amount.abs().toStringAsFixed(2);

    // Add thousands separators
    final parts = formatted.split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (m) => '${m[1]},',
    );
    final withSep = parts.length > 1 ? '$intPart.${parts[1]}' : intPart;

    final sign = showSign ? (amount >= 0 ? '+' : '-') : (amount < 0 ? '-' : '');
    return '$sign$withSep ج.م';
  }

  /// Format large numbers with thousands separator (no currency symbol)
  static String formatNumber(double value) {
    final str = value == value.truncateToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(2);
    final parts = str.split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (m) => '${m[1]},',
    );
    return parts.length > 1 ? '$intPart.${parts[1]}' : intPart;
  }

  /// Percentage string: "75%"
  static String formatPercentage(double value) =>
      '${value.clamp(0, 100).toStringAsFixed(0)}%';
}
