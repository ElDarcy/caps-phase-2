import 'package:laundry_app/models/delivery_model.dart';

/// Heuristic-Based Delivery Queue Prioritization
class HeuristicQueueManager {
  static const double _waitTimeWeight = 0.4;
  static const double _urgencyWeight = 0.35;
  static const double _queuePositionWeight = 0.25;
  static const double _highPriorityThreshold = 0.6;

  static double calculatePriorityScore(DeliveryModel delivery) {
    final hoursWaiting = DateTime.now().difference(delivery.createdAt).inHours;
    final waitTimeScore = _normalize(hoursWaiting.toDouble(), 0, 48);
    double urgencyScore = delivery.isHighPriority ? 1.0 : 0.5;
    final queueScore = 1.0 - _normalize(delivery.queuePosition.toDouble(), 0, 50);
    return (_waitTimeWeight * waitTimeScore) +
        (_urgencyWeight * urgencyScore) +
        (_queuePositionWeight * queueScore);
  }

  static DeliveryPriority classifyPriority(DeliveryModel delivery) {
    return calculatePriorityScore(delivery) >= _highPriorityThreshold
        ? DeliveryPriority.high
        : DeliveryPriority.normal;
  }

  static List<DeliveryModel> prioritizeQueue(List<DeliveryModel> deliveries) {
    final scored = deliveries.map((d) => _ScoredDelivery(d, calculatePriorityScore(d))).toList();
    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.map((s) => s.delivery).toList();
  }

  /// Evaluate classification performance
  static Map<String, double> evaluateClassification({
    required List<bool> actualUrgent,
    required List<bool> predictedUrgent,
  }) {
    int tp = 0, fp = 0, tn = 0, fn = 0;
    for (int i = 0; i < actualUrgent.length; i++) {
      if (actualUrgent[i] && predictedUrgent[i]) tp++;
      if (!actualUrgent[i] && predictedUrgent[i]) fp++;
      if (!actualUrgent[i] && !predictedUrgent[i]) tn++;
      if (actualUrgent[i] && !predictedUrgent[i]) fn++;
    }

    final accuracy = (tp + tn) / actualUrgent.length.toDouble();
    final precision = (tp + fp) > 0 ? tp / (tp + fp).toDouble() : 0.0;
    final recall = (tp + fn) > 0 ? tp / (tp + fn).toDouble() : 0.0;

    return {'accuracy': accuracy, 'precision': precision, 'recall': recall};
  }

  static double _normalize(double value, double min, double max) {
    if (value <= min) return 0;
    if (value >= max) return 1;
    return (value - min) / (max - min);
  }
}

class _ScoredDelivery {
  final DeliveryModel delivery;
  final double score;
  _ScoredDelivery(this.delivery, this.score);
}

