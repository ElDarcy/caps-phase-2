import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:laundry_app/config/environment.dart';
import 'package:laundry_app/models/order_model.dart';

class AnalyticsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get daily order counts for the past N days
  Future<Map<DateTime, int>> getDailyOrderCounts({int days = 7}) async {
    final startDate = DateTime.now().subtract(Duration(days: days));
    final snapshot = await _firestore
        .collection(Environment.ordersCollection)
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .get();

    final Map<DateTime, int> counts = {};
    for (final doc in snapshot.docs) {
      final createdAt = (doc.data()['createdAt'] as Timestamp).toDate();
      final day = DateTime(createdAt.year, createdAt.month, createdAt.day);
      counts[day] = (counts[day] ?? 0) + 1;
    }
    return counts;
  }

  /// Get daily revenue for the past N days
  Future<Map<DateTime, double>> getDailyRevenue({int days = 7}) async {
    final startDate = DateTime.now().subtract(Duration(days: days));
    final snapshot = await _firestore
        .collection(Environment.paymentsCollection)
        .where('status', isEqualTo: 'verified')
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .get();

    final Map<DateTime, double> revenue = {};
    for (final doc in snapshot.docs) {
      final createdAt = (doc.data()['createdAt'] as Timestamp).toDate();
      final day = DateTime(createdAt.year, createdAt.month, createdAt.day);
      final amount = (doc.data()['amount'] ?? 0).toDouble();
      revenue[day] = (revenue[day] ?? 0) + amount;
    }
    return revenue;
  }

  /// Get machine utilization percentage for today
  Future<Map<String, double>> getMachineUtilization() async {
    final machinesSnapshot = await _firestore.collection(Environment.machinesCollection).get();
    final ordersSnapshot = await _firestore
        .collection(Environment.ordersCollection)
        .where('status', whereIn: ['received', 'washing', 'drying'])
        .get();

    final Map<String, int> machineUsage = {};
    for (final doc in ordersSnapshot.docs) {
      final order = OrderModel.fromMap(doc.data());
      for (final load in order.loads) {
        if (load.machineId != null) {
          machineUsage[load.machineId!] = (machineUsage[load.machineId!] ?? 0) + 1;
        }
      }
    }

    final Map<String, double> utilization = {};
    for (final doc in machinesSnapshot.docs) {
      final machineId = doc.id;
      final totalCycles = (doc.data()['totalCyclesCompleted'] ?? 0) as int;
      // Calculate a simple utilization rate based on recent usage
      utilization[machineId] = totalCycles > 0 ? (machineUsage[machineId] ?? 0) / totalCycles * 100 : 0;
    }
    return utilization;
  }

  /// Get average service completion time in hours
  Future<double?> getAverageCompletionTime() async {
    final snapshot = await _firestore
        .collection(Environment.ordersCollection)
        .where('status', isEqualTo: 'completed')
        .where('completedAt', isNotEqualTo: null)
        .limit(100)
        .get();

    if (snapshot.docs.isEmpty) return null;

    double totalHours = 0;
    int count = 0;
    for (final doc in snapshot.docs) {
      final data = doc.data();
      final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
      final completedAt = (data['completedAt'] as Timestamp?)?.toDate();
      if (createdAt != null && completedAt != null) {
        totalHours += completedAt.difference(createdAt).inMinutes / 60;
        count++;
      }
    }
    return count > 0 ? totalHours / count : null;
  }

  /// Get peak hours based on order creation times
  Future<Map<int, int>> getPeakHours() async {
    final snapshot = await _firestore
        .collection(Environment.ordersCollection)
        .orderBy('createdAt', descending: true)
        .limit(500)
        .get();

    final Map<int, int> hours = {};
    for (final doc in snapshot.docs) {
      final createdAt = (doc.data()['createdAt'] as Timestamp?)?.toDate();
      if (createdAt != null) {
        hours[createdAt.hour] = (hours[createdAt.hour] ?? 0) + 1;
      }
    }
    return hours;
  }

  /// Save analytics snapshot
  Future<void> saveAnalyticsSnapshot({
    required String metricName,
    required double value,
    Map<String, dynamic>? metadata,
  }) async {
    await _firestore.collection(Environment.analyticsCollection).add({
      'metricName': metricName,
      'value': value,
      'metadata': metadata,
      'timestamp': Timestamp.now(),
    });
  }
}
