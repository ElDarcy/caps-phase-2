/// Environment configuration for the Laundry App.
/// Update these values based on your deployment environment.
class Environment {
  Environment._();

  static const String appName = 'LaundryPro';
  static const String appVersion = '1.0.0';

  // Firebase collection names
  static const String usersCollection = 'users';
  static const String ordersCollection = 'orders';
  static const String machinesCollection = 'machines';
  static const String paymentsCollection = 'payments';
  static const String deliveriesCollection = 'deliveries';
  static const String promosCollection = 'promos';
  static const String loyaltyCollection = 'loyalty';
  static const String analyticsCollection = 'analytics';

  // Operational constants
  static const double maxMachineCapacityKg = 8.0;
  static const double basePricePerKg = 35.0;
  static const double dryingPricePerKg = 25.0;

  // Loyalty constants
  static const int pointsPerPeso = 1; // 1 point per peso spent
  static const int minRedeemPoints = 100;
}

