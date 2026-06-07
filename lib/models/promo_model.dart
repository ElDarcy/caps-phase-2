import 'package:cloud_firestore/cloud_firestore.dart';

enum PromoType { percentage, fixedAmount }

class PromoModel {
  final String promoId;
  final String code;
  final String description;
  final PromoType type;
  final double discountValue;
  final double? minOrderAmount;
  final double? maxDiscount;
  final DateTime validFrom;
  final DateTime validUntil;
  final int? usageLimit;
  final int usageCount;
  final bool isActive;
  final DateTime createdAt;

  PromoModel({
    required this.promoId,
    required this.code,
    required this.description,
    required this.type,
    required this.discountValue,
    this.minOrderAmount,
    this.maxDiscount,
    required this.validFrom,
    required this.validUntil,
    this.usageLimit,
    this.usageCount = 0,
    this.isActive = true,
    required this.createdAt,
  });

  factory PromoModel.fromMap(Map<String, dynamic> map) {
    return PromoModel(
      promoId: map['promoId'] ?? '',
      code: map['code'] ?? '',
      description: map['description'] ?? '',
      type: _parseType(map['type']),
      discountValue: (map['discountValue'] ?? 0).toDouble(),
      minOrderAmount: map['minOrderAmount'] != null ? (map['minOrderAmount']).toDouble() : null,
      maxDiscount: map['maxDiscount'] != null ? (map['maxDiscount']).toDouble() : null,
      validFrom: (map['validFrom'] as Timestamp?)?.toDate() ?? DateTime.now(),
      validUntil: (map['validUntil'] as Timestamp?)?.toDate() ?? DateTime.now(),
      usageLimit: map['usageLimit'],
      usageCount: map['usageCount'] ?? 0,
      isActive: map['isActive'] ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'promoId': promoId,
      'code': code,
      'description': description,
      'type': type.name,
      'discountValue': discountValue,
      'minOrderAmount': minOrderAmount,
      'maxDiscount': maxDiscount,
      'validFrom': Timestamp.fromDate(validFrom),
      'validUntil': Timestamp.fromDate(validUntil),
      'usageLimit': usageLimit,
      'usageCount': usageCount,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  bool get isExpired => DateTime.now().isAfter(validUntil);
  bool get isValid {
    final now = DateTime.now();
    return isActive && !isExpired && now.isAfter(validFrom) && (usageLimit == null || usageCount < usageLimit!);
  }

  double calculateDiscount(double orderAmount) {
    if (!isValid) return 0;
    if (minOrderAmount != null && orderAmount < minOrderAmount!) return 0;

    double discount = 0;
    if (type == PromoType.percentage) {
      discount = orderAmount * discountValue;
    } else {
      discount = discountValue;
    }

    if (maxDiscount != null && discount > maxDiscount!) {
      discount = maxDiscount!;
    }

    return discount;
  }

  PromoModel copyWith({
    String? promoId,
    String? code,
    String? description,
    PromoType? type,
    double? discountValue,
    double? minOrderAmount,
    double? maxDiscount,
    DateTime? validFrom,
    DateTime? validUntil,
    int? usageLimit,
    int? usageCount,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return PromoModel(
      promoId: promoId ?? this.promoId,
      code: code ?? this.code,
      description: description ?? this.description,
      type: type ?? this.type,
      discountValue: discountValue ?? this.discountValue,
      minOrderAmount: minOrderAmount ?? this.minOrderAmount,
      maxDiscount: maxDiscount ?? this.maxDiscount,
      validFrom: validFrom ?? this.validFrom,
      validUntil: validUntil ?? this.validUntil,
      usageLimit: usageLimit ?? this.usageLimit,
      usageCount: usageCount ?? this.usageCount,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static PromoType _parseType(String? value) {
    switch (value) {
      case 'fixedAmount':
        return PromoType.fixedAmount;
      default:
        return PromoType.percentage;
    }
  }
}
