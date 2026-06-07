import 'package:flutter/material.dart';
import 'package:laundry_app/config/app_routes.dart';
import 'package:laundry_app/features/auth/screens/login_screen.dart';
import 'package:laundry_app/features/auth/screens/register_screen.dart';
import 'package:laundry_app/features/customer/screens/home_screen.dart' show CustomerHomeScreen;
import 'package:laundry_app/features/customer/screens/order_screen.dart';
import 'package:laundry_app/features/customer/screens/order_tracking_screen.dart';
import 'package:laundry_app/features/customer/screens/loyalty_screen.dart';
import 'package:laundry_app/features/customer/screens/promo_screen.dart';
import 'package:laundry_app/features/customer/screens/subscription_screen.dart';
import 'package:laundry_app/features/customer/screens/machine_availability_screen.dart';
import 'package:laundry_app/features/staff/screens/task_list_screen.dart';
import 'package:laundry_app/features/staff/screens/machine_monitor_screen.dart';
import 'package:laundry_app/features/staff/screens/delivery_queue_screen.dart';
import 'package:laundry_app/features/admin/screens/dashboard_screen.dart';
import 'package:laundry_app/features/admin/screens/manage_orders_screen.dart';
import 'package:laundry_app/features/admin/screens/reports_screen.dart';
import 'package:laundry_app/features/admin/screens/promo_management_screen.dart';
import 'package:laundry_app/features/admin/screens/user_management_screen.dart';

class AppPages {
  AppPages._();

  static final routes = <String, WidgetBuilder>{
    AppRoutes.login: (context) => const LoginScreen(),
    AppRoutes.register: (context) => const RegisterScreen(),
AppRoutes.customerHome: (context) => const CustomerHomeScreen(),
    AppRoutes.order: (context) => const OrderScreen(),
    AppRoutes.orderTracking: (context) => const OrderTrackingScreen(),
    AppRoutes.loyalty: (context) => const LoyaltyScreen(),
    AppRoutes.promo: (context) => const PromoScreen(),
    AppRoutes.subscription: (context) => const SubscriptionScreen(),
    AppRoutes.machineAvailability: (context) => const MachineAvailabilityScreen(),
    AppRoutes.staffTasks: (context) => const TaskListScreen(),
    AppRoutes.staffMachines: (context) => const MachineMonitorScreen(),
    AppRoutes.staffDelivery: (context) => const DeliveryQueueScreen(),
    AppRoutes.adminDashboard: (context) => const DashboardScreen(),
    AppRoutes.adminOrders: (context) => const ManageOrdersScreen(),
    AppRoutes.adminReports: (context) => const ReportsScreen(),
    AppRoutes.adminPromos: (context) => const PromoManagementScreen(),
    AppRoutes.adminUsers: (context) => const UserManagementScreen(),
  };
}
