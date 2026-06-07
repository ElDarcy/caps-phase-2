import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:laundry_app/config/environment.dart';
import 'package:laundry_app/core/utils/helpers.dart';

enum ServiceType { washOnly, dryOnly, washAndDry }

enum OrderStatus {
  received,
  washing,
  drying,
  folding,
  readyForDelivery,
  delivering,
  completed,
  cancelled,
}

enum SoapPreference { shopProvided, customerProvided }

extension ServiceTypeExtension on ServiceType {
  String get label {
    switch (this) {
      case ServiceType.washOnly:
        return 'Wash Only';
      case ServiceType.dryOnly:
        return 'Dry Only';
      case ServiceType.washAndDry:
        return 'Wash & Dry';
    }
  }

  static ServiceType fromString(String? value) {
    switch (value) {
      case 'dryOnly':
        return ServiceType.dryOnly;
      case 'washAndDry':
        return ServiceType.washAndDry;
      default:
        return ServiceType.washOnly;
    }
  }

  double get basePricePerKg {
    switch (this) {
      case ServiceType.washOnly:
        return Environment.basePricePerKg;
      case ServiceType.dryOnly:
        return Environment.dryingPricePerKg;
      case ServiceType.washAndDry:
        return Environment.basePricePerKg + Environment.dryingPricePerKg;
    }
  }
}

extension OrderStatusExtension on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.received:
        return 'Order Received';
      case OrderStatus.washing:
        return 'Washing';
      case OrderStatus.drying:
        return 'Drying';
      case OrderStatus.folding:
        return 'Folding';
      case OrderStatus.readyForDelivery:
        return 'Ready for Delivery';
      case OrderStatus.delivering:
        return 'Out for Delivery';
      case OrderStatus.completed:
        return 'Completed';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  static OrderStatus fromString(String? value) {
    switch (value) {
      case 'washing':
        return OrderStatus.washing;
      case 'drying':
        return OrderStatus.drying;
      case 'folding':
        return OrderStatus.folding;
      case 'readyForDelivery':
        return OrderStatus.readyForDelivery;
      case 'delivering':
        return OrderStatus.delivering;
      case 'completed':
        return OrderStatus.completed;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.received;
    }
  }
}

extension SoapPreferenceExtension on SoapPreference {
  String get label {
    switch (this) {
      case SoapPreference.shopProvided:
        return 'Shop Provided';
      case SoapPreference.customerProvided:
        return 'Customer Provided';
    }
  }

  static SoapPreference fromString(String? value) {
    switch (value) {
      case 'customerProvided':
        return SoapPreference.customerProvided;
      default:
        return SoapPreference.shopProvided;
    }
  }
}

class LaundryLoad {
  final String loadId;
  final double weightKg;
  final String? machineId;
  final DateTime? scheduledAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final OrderStatus status;

  const LaundryLoad({
    required this.loadId,
    required this.weightKg,
    this.machineId,
    this.scheduledAt,
    this.startedAt,
    this.completedAt,
    this.status = OrderStatus.received,
  });

  factory LaundryLoad.fromMap(Map<String, dynamic> map) {
    return LaundryLoad(
      loadId: map['loadId'] ?? '',
      weightKg: (map['weightKg'] ?? 0).toDouble(),
      machineId: map['machineId'],
      scheduledAt: (map['scheduledAt'] as Timestamp?)?.toDate(),
      startedAt: (map['startedAt'] as Timestamp?)?.toDate(),
      completedAt: (map['completedAt'] as Timestamp?)?.toDate(),
      status: OrderStatusExtension.fromString(map['status']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'loadId': loadId,
      'weightKg': weightKg,
      'machineId': machineId,
      'scheduledAt': scheduledAt != null ? Timestamp.fromDate(scheduledAt!) : null,
      'startedAt': startedAt != null ? Timestamp.fromDate(startedAt!) : null,
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'status': status.name,
    };
  }

  LaundryLoad copyWith({
    String? loadId,
    double? weightKg,
    String? machineId,
    DateTime? scheduledAt,
    DateTime? startedAt,
    DateTime? completedAt,
    OrderStatus? status,
  }) {
    return LaundryLoad(
      loadId: loadId ?? this.loadId,
      weightKg: weightKg ?? this.weightKg,
      machineId: machineId ?? this.machineId,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      status: status ?? this.status,
    );
  }
}

class OrderModel {
  final String orderId;
  final String customerId;
  final String customerName;
  final String? customerPhone;
  final ServiceType serviceType;
  final double totalWeightKg;
  final int totalLoads;
  final List<LaundryLoad> loads;
  final SoapPreference soapPreference;
  final OrderStatus status;
  final double subtotal;
  final double discountAmount;
  final double totalAmount;
  final String? promoCode;
  final bool pickupRequested;
  final DateTime? pickupScheduledAt;
  final bool deliveryRequested;
  final DateTime? deliveryScheduledAt;
  final String? deliveryAddress;
  final String? paymentId;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? notes;

  const OrderModel({
    required this.orderId,
    required this.customerId,
    required this.customerName,
    this.customerPhone,
    required this.serviceType,
    required this.totalWeightKg,
    required this.totalLoads,
    required this.loads,
    this.soapPreference = SoapPreference.shopProvided,
    this.status = OrderStatus.received,
    required this.subtotal,
    this.discountAmount = 0,
    required this.totalAmount,
    this.promoCode,
    this.pickupRequested = false,
    this.pickupScheduledAt,
    this.deliveryRequested = false,
    this.deliveryScheduledAt,
    this.deliveryAddress,
    this.paymentId,
    required this.createdAt,
    this.completedAt,
    this.notes,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      orderId: map['orderId'] ?? '',
      customerId: map['customerId'] ?? '',
      customerName: map['customerName'] ?? '',
      customerPhone: map['customerPhone'],
      serviceType: ServiceTypeExtension.fromString(map['serviceType']),
      totalWeightKg: (map['totalWeightKg'] ?? 0).toDouble(),
      totalLoads: map['totalLoads'] ?? 1,
      loads: (map['loads'] as List<dynamic>?)
              ?.map((e) => LaundryLoad.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      soapPreference: SoapPreferenceExtension.fromString(map['soapPreference']),
      status: OrderStatusExtension.fromString(map['status']),
      subtotal: (map['subtotal'] ?? 0).toDouble(),
      discountAmount: (map['discountAmount'] ?? 0).toDouble(),
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      promoCode: map['promoCode'],
      pickupRequested: map['pickupRequested'] ?? false,
      pickupScheduledAt: (map['pickupScheduledAt'] as Timestamp?)?.toDate(),
      deliveryRequested: map['deliveryRequested'] ?? false,
      deliveryScheduledAt: (map['deliveryScheduledAt'] as Timestamp?)?.toDate(),
      deliveryAddress: map['deliveryAddress'],
      paymentId: map['paymentId'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      completedAt: (map['completedAt'] as Timestamp?)?.toDate(),
      notes: map['notes'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'customerId': customerId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'serviceType': serviceType.name,
      'totalWeightKg': totalWeightKg,
      'totalLoads': totalLoads,
      'loads': loads.map((l) => l.toMap()).toList(),
      'soapPreference': soapPreference.name,
      'status': status.name,
      'subtotal': subtotal,
      'discountAmount': discountAmount,
      'totalAmount': totalAmount,
      'promoCode': promoCode,
      'pickupRequested': pickupRequested,
      'pickupScheduledAt': pickupScheduledAt != null ? Timestamp.fromDate(pickupScheduledAt!) : null,
      'deliveryRequested': deliveryRequested,
      'deliveryScheduledAt': deliveryScheduledAt != null ? Timestamp.fromDate(deliveryScheduledAt!) : null,
      'deliveryAddress': deliveryAddress,
      'paymentId': paymentId,
      'createdAt': Timestamp.fromDate(createdAt),
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'notes': notes,
    };
  }

  factory OrderModel.create({
    required String customerId,
    required String customerName,
    String? customerPhone,
    required ServiceType serviceType,
    required double totalWeightKg,
    required SoapPreference soapPreference,
    String? promoCode,
    double discountAmount = 0,
    bool pickupRequested = false,
    DateTime? pickupScheduledAt,
    bool deliveryRequested = false,
    DateTime? deliveryScheduledAt,
    String? deliveryAddress,
    String? notes,
  }) {
    final totalLoads = Helpers.calculateLoads(totalWeightKg);
    final loadWeights = Helpers.distributeLoads(totalWeightKg);
    final loads = List.generate(
      totalLoads,
      (index) => LaundryLoad(
        loadId: '${Helpers.generateOrderId()}-L$index',
        weightKg: loadWeights[index],
      ),
    );

    final subtotal = totalWeightKg * serviceType.basePricePerKg;
    final totalAmount = subtotal - discountAmount;

    return OrderModel(
      orderId: Helpers.generateOrderId(),
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,
      serviceType: serviceType,
      totalWeightKg: totalWeightKg,
      totalLoads: totalLoads,
      loads: loads,
      soapPreference: soapPreference,
      subtotal: subtotal,
      discountAmount: discountAmount,
      totalAmount: totalAmount > 0 ? totalAmount : 0,
      promoCode: promoCode,
      pickupRequested: pickupRequested,
      pickupScheduledAt: pickupScheduledAt,
      deliveryRequested: deliveryRequested,
      deliveryScheduledAt: deliveryScheduledAt,
      deliveryAddress: deliveryAddress,
      createdAt: DateTime.now(),
      notes: notes,
    );
  }

  OrderModel copyWith({
    String? orderId,
    String? customerId,
    String? customerName,
    String? customerPhone,
    ServiceType? serviceType,
    double? totalWeightKg,
    int? totalLoads,
    List<LaundryLoad>? loads,
    SoapPreference? soapPreference,
    OrderStatus? status,
    double? subtotal,
    double? discountAmount,
    double? totalAmount,
    String? promoCode,
    bool? pickupRequested,
    DateTime? pickupScheduledAt,
    bool? deliveryRequested,
    DateTime? deliveryScheduledAt,
    String? deliveryAddress,
    String? paymentId,
    DateTime? createdAt,
    DateTime? completedAt,
    String? notes,
  }) {
    return OrderModel(
      orderId: orderId ?? this.orderId,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      serviceType: serviceType ?? this.serviceType,
      totalWeightKg: totalWeightKg ?? this.totalWeightKg,
      totalLoads: totalLoads ?? this.totalLoads,
      loads: loads ?? this.loads,
      soapPreference: soapPreference ?? this.soapPreference,
      status: status ?? this.status,
      subtotal: subtotal ?? this.subtotal,
      discountAmount: discountAmount ?? this.discountAmount,
      totalAmount: totalAmount ?? this.totalAmount,
      promoCode: promoCode ?? this.promoCode,
      pickupRequested: pickupRequested ?? this.pickupRequested,
      pickupScheduledAt: pickupScheduledAt ?? this.pickupScheduledAt,
      deliveryRequested: deliveryRequested ?? this.deliveryRequested,
      deliveryScheduledAt: deliveryScheduledAt ?? this.deliveryScheduledAt,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      paymentId: paymentId ?? this.paymentId,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      notes: notes ?? this.notes,
    );
  }
}
