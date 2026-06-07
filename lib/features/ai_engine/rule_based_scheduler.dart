import 'package:laundry_app/config/environment.dart';
import 'package:laundry_app/models/machine_model.dart';
import 'package:laundry_app/models/order_model.dart';

/// Rule-Based Automated Machine Scheduling
/// Assigns laundry loads to available washing machines based on:
/// 1. Machine availability
/// 2. Load capacity constraints (8kg max)
/// 3. Workload distribution balancing
class RuleBasedScheduler {
  /// Schedule a single load to the best available machine
  static MachineModel? assignLoadToMachine({
    required LaundryLoad load,
    required List<MachineModel> availableMachines,
  }) {
    if (availableMachines.isEmpty) return null;

    // Filter machines that can accept this load
    final candidates = availableMachines
        .where((m) => m.isAvailable && m.capacityKg >= load.weightKg)
        .toList();

    if (candidates.isEmpty) return null;

    // Sort by: least total cycles (workload balancing) then by capacity closest to load
    candidates.sort((a, b) {
      final cycleCompare = a.totalCyclesCompleted.compareTo(b.totalCyclesCompleted);
      if (cycleCompare != 0) return cycleCompare;

      // Prefer machine with capacity closest to load weight (less wasted capacity for smaller loads)
      final aDiff = a.capacityKg - load.weightKg;
      final bDiff = b.capacityKg - load.weightKg;
      return aDiff.compareTo(bDiff);
    });

    return candidates.first;
  }

  /// Schedule all loads of an order
  static List<SchedulingAssignment> scheduleOrderLoads({
    required OrderModel order,
    required List<MachineModel> machines,
  }) {
    final assignments = <SchedulingAssignment>[];
    final availableMachines = machines.where((m) => m.isAvailable).toList();

    for (final load in order.loads) {
      final machine = assignLoadToMachine(load: load, availableMachines: availableMachines);

      if (machine != null) {
        assignments.add(SchedulingAssignment(
          loadId: load.loadId,
          machineId: machine.machineId,
          scheduledAt: DateTime.now(),
        ));
        // Mark machine as used in this local pass
        availableMachines.remove(machine);
      }
    }

    return assignments;
  }
}

class SchedulingAssignment {
  final String loadId;
  final String machineId;
  final DateTime scheduledAt;

  SchedulingAssignment({
    required this.loadId,
    required this.machineId,
    required this.scheduledAt,
  });
}
