import 'package:cloud_firestore/cloud_firestore.dart';

enum DeliveryType { pickup, dropoff }
enum DeliveryPriority { high, normal }
enum DeliveryStatus { scheduled, inProgress, completed, cancelled }

class DeliveryModel {
  final String deliveryId;
  final String orderId;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String address;
  final DeliveryType type;
  final DeliveryPriority priority;
  final DeliveryStatus status;
  final DateTime scheduledAt;
  final DateTime? completedAt;
  final String? assignedStaffId;
  final String? assignedStaffName;
  final int queuePosition;
  final DateTime createdAt;
  final String? notes;

  DeliveryModel({
    required this.deliveryId,
    required this.orderId,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.address,
    required this.type,
    this.priority = DeliveryPriority.normal,
    this.status = DeliveryStatus.scheduled,
    required this.scheduledAt,
    this.completedAt,
    this.assignedStaffId,
    this.assignedStaffName,
    required this.queuePosition,
    required this.createdAt,
    this.notes,
  });

  factory DeliveryModel.fromMap(Map<String, dynamic> map) {
    return DeliveryModel(
      deliveryId: map['deliveryId'] ?? '',
      orderId: map['orderId'] ?? '',
      customerId: map['customerId'] ?? '',
      customerName: map['customerName'] ?? '',
      customerPhone: map['customerPhone'] ?? '',
      address: map['address'] ?? '',
      type: _parseType(map['type']),
      priority: _parsePriority(map['priority']),
      status: _parseStatus(map['status']),
      scheduledAt: (map['scheduledAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      completedAt: (map['completedAt'] as Timestamp?)?.toDate(),
      assignedStaffId: map['assignedStaffId'],
      assignedStaffName: map['assignedStaffName'],
      queuePosition: map['queuePosition'] ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      notes: map['notes'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'deliveryId': deliveryId,
      'orderId': orderId,
      'customerId': customerId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'address': address,
      'type': type.name,
      'priority': priority.name,
      'status': status.name,
      'scheduledAt': Timestamp.fromDate(scheduledAt),
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'assignedStaffId': assignedStaffId,
      'assignedStaffName': assignedStaffName,
      'queuePosition': queuePosition,
      'createdAt': Timestamp.fromDate(createdAt),
      'notes': notes,
    };
  }

  bool get isHighPriority => priority == DeliveryPriority.high;
  bool get isScheduled => status == DeliveryStatus.scheduled;

  DeliveryModel copyWith({
    String? deliveryId,
    String? orderId,
    String? customerId,
    String? customerName,
    String? customerPhone,
    String? address,
    DeliveryType? type,
    DeliveryPriority? priority,
    DeliveryStatus? status,
    DateTime? scheduledAt,
    DateTime? completedAt,
    String? assignedStaffId,
    String? assignedStaffName,
    int? queuePosition,
    DateTime? createdAt,
    String? notes,
  }) {
    return DeliveryModel(
      deliveryId: deliveryId ?? this.deliveryId,
      orderId: orderId ?? this.orderId,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      address: address ?? this.address,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      completedAt: completedAt ?? this.completedAt,
      assignedStaffId: assignedStaffId ?? this.assignedStaffId,
      assignedStaffName: assignedStaffName ?? this.assignedStaffName,
      queuePosition: queuePosition ?? this.queuePosition,
      createdAt: createdAt ?? this.createdAt,
      notes: notes ?? this.notes,
    );
  }

  static DeliveryType _parseType(String? value) {
    switch (value) {
      case 'dropoff':
        return DeliveryType.dropoff;
      default:
        return DeliveryType.pickup;
    }
  }

  static DeliveryPriority _parsePriority(String? value) {
    switch (value) {
      case 'high':
        return DeliveryPriority.high;
      default:
        return DeliveryPriority.normal;
    }
  }

  static DeliveryStatus _parseStatus(String? value) {
    switch (value) {
      case 'inProgress':
        return DeliveryStatus.inProgress;
      case 'completed':
        return DeliveryStatus.completed;
      case 'cancelled':
        return DeliveryStatus.cancelled;
      default:
        return DeliveryStatus.scheduled;
    }
  }
}
