class AppRoutes {
  AppRoutes._();

  // Auth
  static const String login = '/login';
  static const String register = '/register';

  // Customer
  static const String customerHome = '/customer/home';
  static const String order = '/customer/order';
  static const String orderTracking = '/customer/tracking';
  static const String loyalty = '/customer/loyalty';
  static const String promo = '/customer/promo';
  static const String subscription = '/customer/subscription';
  static const String machineAvailability = '/customer/machines';

  // Staff
  static const String staffHome = '/staff/home';
  static const String staffTasks = '/staff/tasks';
  static const String staffMachines = '/staff/machines';
  static const String staffDelivery = '/staff/delivery';

  // Admin
  static const String adminDashboard = '/admin/dashboard';
  static const String adminOrders = '/admin/orders';
  static const String adminReports = '/admin/reports';
  static const String adminPromos = '/admin/promos';
  static const String adminUsers = '/admin/users';

  // Root
  static const String splash = '/';
}

