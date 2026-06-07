import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:laundry_app/config/environment.dart';
import 'package:laundry_app/models/order_model.dart';

/// Service Time Estimation and Operational Analytics
/// Analyzes historical transaction data to predict service duration
class ServiceTimeEstimator {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Estimate completion time for a new order based on historical averages
  Future<int> estimateCompletionMinutes({
    required ServiceType serviceType,
    required double weightKg,
    required int availableMachines,
  }) async {
    final historicalAvg = await _getHistoricalAverage(serviceType);

    // Base time per kg
    final baseTimePerKg = historicalAvg > 0 ? historicalAvg : _defaultTimePerKg(serviceType);

    // Calculate loads
    final loads = (weightKg / Environment.maxMachineCapacityKg).ceil();

    // Parallel processing factor: more machines = faster
    final parallelFactor = availableMachines > 0
        ? (loads / availableMachines).clamp(1.0, loads.toDouble())
        : loads.toDouble();

    return (baseTimePerKg * weightKg * parallelFactor).round();
  }

  /// Get historical average completion time for a service type
  Future<double> _getHistoricalAverage(ServiceType serviceType) async {
    final snapshot = await _firestore
        .collection(Environment.ordersCollection)
        .where('serviceType', isEqualTo: serviceType.name)
        .where('status', isEqualTo: 'completed')
        .where('completedAt', isNotEqualTo: null)
        .limit(100)
        .get();

    if (snapshot.docs.isEmpty) return 0;

    double totalMinutes = 0;
    int count = 0;
    for (final doc in snapshot.docs) {
      final data = doc.data();
      final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
      final completedAt = (data['completedAt'] as Timestamp?)?.toDate();
      if (createdAt != null && completedAt != null) {
        totalMinutes += completedAt.difference(createdAt).inMinutes.toDouble();
        count++;
      }
    }
    return count > 0 ? totalMinutes / count : 0;
  }

  /// Default time estimates when no historical data exists
  static double _defaultTimePerKg(ServiceType type) {
    switch (type) {
      case ServiceType.washOnly:
        return 8.0; // ~8 min per kg
      case ServiceType.dryOnly:
        return 6.0;
      case ServiceType.washAndDry:
        return 14.0;
    }
  }

  /// Get peak hour analysis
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

  /// Get machine utilization rate
  Future<double> getMachineUtilizationRate() async {
    final machinesSnap = await _firestore.collection(Environment.machinesCollection).get();
    final totalMachines = machinesSnap.docs.length;
    if (totalMachines == 0) return 0;

    final inUseCount = machinesSnap.docs.where((d) => d.data()['status'] == 'inUse').length;
    return inUseCount / totalMachines;
  }
}

