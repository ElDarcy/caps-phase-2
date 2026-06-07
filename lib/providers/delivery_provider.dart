import 'package:flutter/material.dart';
import 'package:laundry_app/models/delivery_model.dart';
import 'package:laundry_app/services/database_service.dart';

class DeliveryProvider extends ChangeNotifier {
  final DatabaseService _dbService;

  DeliveryProvider({required DatabaseService dbService}) : _dbService = dbService;

  List<DeliveryModel> _deliveries = [];
  bool _isLoading = false;
  String? _error;

  List<DeliveryModel> get deliveries => _deliveries;
  List<DeliveryModel> get pickupQueue => _deliveries.where((d) => d.type == DeliveryType.pickup).toList();
  List<DeliveryModel> get deliveryQueue => _deliveries.where((d) => d.type == DeliveryType.dropoff).toList();
  List<DeliveryModel> get highPriorityDeliveries => _deliveries.where((d) => d.isHighPriority).toList();
  bool get isLoading => _isLoading;
  String? get error => _error;

  void listenToDeliveries() {
    _dbService.streamDeliveries().listen((deliveries) {
      _deliveries = deliveries;
      notifyListeners();
    });
  }

  Future<void> loadDeliveries() async {
    _setLoading(true);
    try {
      listenToDeliveries();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateDeliveryStatus(String deliveryId, DeliveryStatus status) async {
    try {
      await _dbService.updateDelivery(deliveryId, {
        'status': status.name,
        if (status == DeliveryStatus.completed) 'completedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
