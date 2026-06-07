import 'package:cloud_firestore/cloud_firestore.dart';

enum MachineType { washer, dryer }
enum MachineStatus { available, inUse, maintenance, offline }

extension MachineTypeExtension on MachineType {
  String get value {
    switch (this) {
      case MachineType.washer:
        return 'washer';
      case MachineType.dryer:
        return 'dryer';
    }
  }

  static MachineType fromString(String? value) {
    switch (value) {
      case 'dryer':
        return MachineType.dryer;
      default:
        return MachineType.washer;
    }
  }
}

extension MachineStatusExtension on MachineStatus {
  String get value {
    switch (this) {
      case MachineStatus.available:
        return 'available';
      case MachineStatus.inUse:
        return 'inUse';
      case MachineStatus.maintenance:
        return 'maintenance';
      case MachineStatus.offline:
        return 'offline';
    }
  }

  static MachineStatus fromString(String? value) {
    switch (value) {
      case 'inUse':
        return MachineStatus.inUse;
      case 'maintenance':
        return MachineStatus.maintenance;
      case 'offline':
        return MachineStatus.offline;
      default:
        return MachineStatus.available;
    }
  }
}

class MachineModel {
  final String machineId;
  final String name;
  final MachineType type;
  final MachineStatus status;
  final double capacityKg;
  final double currentLoadKg;
  final String? assignedOrderId;
  final String? assignedLoadId;
  final DateTime? cycleStartTime;
  final int estimatedCycleMinutes;
  final DateTime? nextAvailableAt;
  final int totalCyclesCompleted;
  final DateTime lastMaintenanceAt;
  final DateTime createdAt;

  MachineModel({
    required this.machineId,
    required this.name,
    required this.type,
    this.status = MachineStatus.available,
    required this.capacityKg,
    this.currentLoadKg = 0.0,
    this.assignedOrderId,
    this.assignedLoadId,
    this.cycleStartTime,
    this.estimatedCycleMinutes = 45,
    this.nextAvailableAt,
    this.totalCyclesCompleted = 0,
    required this.lastMaintenanceAt,
    required this.createdAt,
  });

  factory MachineModel.fromMap(Map<String, dynamic> map) {
    return MachineModel(
      machineId: map['machineId'] ?? '',
      name: map['name'] ?? '',
      type: MachineTypeExtension.fromString(map['type']),
      status: MachineStatusExtension.fromString(map['status']),
      capacityKg: (map['capacityKg'] ?? 8.0).toDouble(),
      currentLoadKg: (map['currentLoadKg'] ?? 0.0).toDouble(),
      assignedOrderId: map['assignedOrderId'],
      assignedLoadId: map['assignedLoadId'],
      cycleStartTime: (map['cycleStartTime'] as Timestamp?)?.toDate(),
      estimatedCycleMinutes: map['estimatedCycleMinutes'] ?? 45,
      nextAvailableAt: (map['nextAvailableAt'] as Timestamp?)?.toDate(),
      totalCyclesCompleted: map['totalCyclesCompleted'] ?? 0,
      lastMaintenanceAt: (map['lastMaintenanceAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'machineId': machineId,
      'name': name,
      'type': type.value,
      'status': status.value,
      'capacityKg': capacityKg,
      'currentLoadKg': currentLoadKg,
      'assignedOrderId': assignedOrderId,
      'assignedLoadId': assignedLoadId,
      'cycleStartTime': cycleStartTime != null ? Timestamp.fromDate(cycleStartTime!) : null,
      'estimatedCycleMinutes': estimatedCycleMinutes,
      'nextAvailableAt': nextAvailableAt != null ? Timestamp.fromDate(nextAvailableAt!) : null,
      'totalCyclesCompleted': totalCyclesCompleted,
      'lastMaintenanceAt': Timestamp.fromDate(lastMaintenanceAt),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  bool get isAvailable => status == MachineStatus.available;
  bool get isInUse => status == MachineStatus.inUse;
  bool get isUnderMaintenance => status == MachineStatus.maintenance;

  int? get remainingCycleMinutes {
    if (cycleStartTime == null || status != MachineStatus.inUse) return null;
    final elapsed = DateTime.now().difference(cycleStartTime!).inMinutes;
    final remaining = estimatedCycleMinutes - elapsed;
    return remaining > 0 ? remaining : 0;
  }

  MachineModel copyWith({
    String? machineId,
    String? name,
    MachineType? type,
    MachineStatus? status,
    double? capacityKg,
    double? currentLoadKg,
    String? assignedOrderId,
    String? assignedLoadId,
    DateTime? cycleStartTime,
    int? estimatedCycleMinutes,
    DateTime? nextAvailableAt,
    int? totalCyclesCompleted,
    DateTime? lastMaintenanceAt,
    DateTime? createdAt,
  }) {
    return MachineModel(
      machineId: machineId ?? this.machineId,
      name: name ?? this.name,
      type: type ?? this.type,
      status: status ?? this.status,
      capacityKg: capacityKg ?? this.capacityKg,
      currentLoadKg: currentLoadKg ?? this.currentLoadKg,
      assignedOrderId: assignedOrderId ?? this.assignedOrderId,
      assignedLoadId: assignedLoadId ?? this.assignedLoadId,
      cycleStartTime: cycleStartTime ?? this.cycleStartTime,
      estimatedCycleMinutes: estimatedCycleMinutes ?? this.estimatedCycleMinutes,
      nextAvailableAt: nextAvailableAt ?? this.nextAvailableAt,
      totalCyclesCompleted: totalCyclesCompleted ?? this.totalCyclesCompleted,
      lastMaintenanceAt: lastMaintenanceAt ?? this.lastMaintenanceAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
