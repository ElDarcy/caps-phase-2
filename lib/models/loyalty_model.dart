import 'package:cloud_firestore/cloud_firestore.dart';

enum SubscriptionTier { none, basic, premium }

class PointTransaction {
  final String transactionId;
  final int points;
  final String type; // 'earned', 'redeemed', 'bonus'
  final String? orderId;
  final String description;
  final DateTime createdAt;

  PointTransaction({
    required this.transactionId,
    required this.points,
    required this.type,
    this.orderId,
    required this.description,
    required this.createdAt,
  });

  factory PointTransaction.fromMap(Map<String, dynamic> map) {
    return PointTransaction(
      transactionId: map['transactionId'] ?? '',
      points: map['points'] ?? 0,
      type: map['type'] ?? 'earned',
      orderId: map['orderId'],
      description: map['description'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'transactionId': transactionId,
      'points': points,
      'type': type,
      'orderId': orderId,
      'description': description,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

class LoyaltyModel {
  final String userId;
  final int pointsBalance;
  final int totalPointsEarned;
  final int totalPointsRedeemed;
  final SubscriptionTier subscriptionTier;
  final DateTime? subscriptionExpiresAt;
  final List<PointTransaction> transactions;
  final DateTime createdAt;
  final DateTime updatedAt;

  LoyaltyModel({
    required this.userId,
    this.pointsBalance = 0,
    this.totalPointsEarned = 0,
    this.totalPointsRedeemed = 0,
    this.subscriptionTier = SubscriptionTier.none,
    this.subscriptionExpiresAt,
    this.transactions = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory LoyaltyModel.fromMap(Map<String, dynamic> map) {
    return LoyaltyModel(
      userId: map['userId'] ?? '',
      pointsBalance: map['pointsBalance'] ?? 0,
      totalPointsEarned: map['totalPointsEarned'] ?? 0,
      totalPointsRedeemed: map['totalPointsRedeemed'] ?? 0,
      subscriptionTier: _parseTier(map['subscriptionTier']),
      subscriptionExpiresAt: (map['subscriptionExpiresAt'] as Timestamp?)?.toDate(),
      transactions: (map['transactions'] as List<dynamic>?)
              ?.map((e) => PointTransaction.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'pointsBalance': pointsBalance,
      'totalPointsEarned': totalPointsEarned,
      'totalPointsRedeemed': totalPointsRedeemed,
      'subscriptionTier': subscriptionTier.name,
      'subscriptionExpiresAt': subscriptionExpiresAt != null ? Timestamp.fromDate(subscriptionExpiresAt!) : null,
      'transactions': transactions.map((t) => t.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  bool get hasActiveSubscription {
    if (subscriptionTier == SubscriptionTier.none) return false;
    if (subscriptionExpiresAt == null) return false;
    return DateTime.now().isBefore(subscriptionExpiresAt!);
  }

  bool get canRedeem => pointsBalance >= 100;

  LoyaltyModel copyWith({
    String? userId,
    int? pointsBalance,
    int? totalPointsEarned,
    int? totalPointsRedeemed,
    SubscriptionTier? subscriptionTier,
    DateTime? subscriptionExpiresAt,
    List<PointTransaction>? transactions,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return LoyaltyModel(
      userId: userId ?? this.userId,
      pointsBalance: pointsBalance ?? this.pointsBalance,
      totalPointsEarned: totalPointsEarned ?? this.totalPointsEarned,
      totalPointsRedeemed: totalPointsRedeemed ?? this.totalPointsRedeemed,
      subscriptionTier: subscriptionTier ?? this.subscriptionTier,
      subscriptionExpiresAt: subscriptionExpiresAt ?? this.subscriptionExpiresAt,
      transactions: transactions ?? this.transactions,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static SubscriptionTier _parseTier(String? value) {
    switch (value) {
      case 'basic':
        return SubscriptionTier.basic;
      case 'premium':
        return SubscriptionTier.premium;
      default:
        return SubscriptionTier.none;
    }
  }
}
