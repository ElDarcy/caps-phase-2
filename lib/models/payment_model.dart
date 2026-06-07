import 'package:cloud_firestore/cloud_firestore.dart';

enum PaymentMethod { cash, gcash }
enum PaymentStatus { pending, verified, rejected, refunded }

class PaymentModel {
  final String paymentId;
  final String orderId;
  final String customerId;
  final double amount;
  final PaymentMethod method;
  final PaymentStatus status;
  final String? gcashQrUrl;
  final String? verifiedBy;
  final DateTime? verifiedAt;
  final DateTime createdAt;
  final String? notes;

  PaymentModel({
    required this.paymentId,
    required this.orderId,
    required this.customerId,
    required this.amount,
    required this.method,
    this.status = PaymentStatus.pending,
    this.gcashQrUrl,
    this.verifiedBy,
    this.verifiedAt,
    required this.createdAt,
    this.notes,
  });

  factory PaymentModel.fromMap(Map<String, dynamic> map) {
    return PaymentModel(
      paymentId: map['paymentId'] ?? '',
      orderId: map['orderId'] ?? '',
      customerId: map['customerId'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      method: _parseMethod(map['method']),
      status: _parseStatus(map['status']),
      gcashQrUrl: map['gcashQrUrl'],
      verifiedBy: map['verifiedBy'],
      verifiedAt: (map['verifiedAt'] as Timestamp?)?.toDate(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      notes: map['notes'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'paymentId': paymentId,
      'orderId': orderId,
      'customerId': customerId,
      'amount': amount,
      'method': method.name,
      'status': status.name,
      'gcashQrUrl': gcashQrUrl,
      'verifiedBy': verifiedBy,
      'verifiedAt': verifiedAt != null ? Timestamp.fromDate(verifiedAt!) : null,
      'createdAt': Timestamp.fromDate(createdAt),
      'notes': notes,
    };
  }

  bool get isPending => status == PaymentStatus.pending;
  bool get isVerified => status == PaymentStatus.verified;

  PaymentModel copyWith({
    String? paymentId,
    String? orderId,
    String? customerId,
    double? amount,
    PaymentMethod? method,
    PaymentStatus? status,
    String? gcashQrUrl,
    String? verifiedBy,
    DateTime? verifiedAt,
    DateTime? createdAt,
    String? notes,
  }) {
    return PaymentModel(
      paymentId: paymentId ?? this.paymentId,
      orderId: orderId ?? this.orderId,
      customerId: customerId ?? this.customerId,
      amount: amount ?? this.amount,
      method: method ?? this.method,
      status: status ?? this.status,
      gcashQrUrl: gcashQrUrl ?? this.gcashQrUrl,
      verifiedBy: verifiedBy ?? this.verifiedBy,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      createdAt: createdAt ?? this.createdAt,
      notes: notes ?? this.notes,
    );
  }

  static PaymentMethod _parseMethod(String? value) {
    switch (value) {
      case 'gcash':
        return PaymentMethod.gcash;
      default:
        return PaymentMethod.cash;
    }
  }

  static PaymentStatus _parseStatus(String? value) {
    switch (value) {
      case 'verified':
        return PaymentStatus.verified;
      case 'rejected':
        return PaymentStatus.rejected;
      case 'refunded':
        return PaymentStatus.refunded;
      default:
        return PaymentStatus.pending;
    }
  }
}
