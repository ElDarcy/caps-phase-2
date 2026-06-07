import 'dart:math';

class Helpers {
  Helpers._();

  /// Generate a random alphanumeric order ID
  static String generateOrderId() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rand = Random();
    final timestamp = DateTime.now().millisecondsSinceEpoch % 10000;
    final randomPart = List.generate(4, (_) => chars[rand.nextInt(chars.length)]).join();
    return 'ORD-$timestamp$randomPart';
  }

  /// Generate a random transaction reference
  static String generateTransactionRef() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = Random();
    final part = List.generate(8, (_) => chars[rand.nextInt(chars.length)]).join();
    return 'TXN-$part';
  }

  /// Calculate number of loads based on 8kg max capacity using ceiling
  static int calculateLoads(double totalWeightKg, {double maxCapacity = 8.0}) {
    if (totalWeightKg <= 0) return 0;
    return (totalWeightKg / maxCapacity).ceil();
  }

  /// Calculate load distribution weights
  static List<double> distributeLoads(double totalWeightKg, {double maxCapacity = 8.0}) {
    final loads = calculateLoads(totalWeightKg, maxCapacity: maxCapacity);
    if (loads == 0) return [];

    final baseWeight = totalWeightKg / loads;
    final result = <double>[];
    for (int i = 0; i < loads; i++) {
      result.add(baseWeight);
    }
    return result;
  }

  /// Truncate string with ellipsis
  static String truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  /// Get greeting based on time of day
  static String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  /// Check if date is today
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  /// Safe division returning 0 if denominator is 0
  static double safeDivide(double numerator, double denominator) {
    if (denominator == 0) return 0;
    return numerator / denominator;
  }
}

