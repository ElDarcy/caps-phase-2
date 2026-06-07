import 'package:flutter/material.dart';
import 'package:laundry_app/models/order_model.dart';
import 'package:laundry_app/models/promo_model.dart';
import 'package:laundry_app/services/database_service.dart';

class OrderProvider extends ChangeNotifier {
  final DatabaseService _dbService;

  OrderProvider({required DatabaseService dbService}) : _dbService = dbService;

  List<OrderModel> _orders = [];
  OrderModel? _currentOrder;
  bool _isLoading = false;
  String? _error;

  List<OrderModel> get orders => _orders;
  OrderModel? get currentOrder => _currentOrder;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> createOrder({
    required String customerId,
    required String customerName,
    String? customerPhone,
    required ServiceType serviceType,
    required double totalWeightKg,
    required SoapPreference soapPreference,
    String? promoCode,
    bool pickupRequested = false,
    DateTime? pickupScheduledAt,
    bool deliveryRequested = false,
    DateTime? deliveryScheduledAt,
    String? deliveryAddress,
    String? notes,
  }) async {
    _setLoading(true);
    try {
      double discountAmount = 0;

      // Apply promo if provided
      if (promoCode != null && promoCode.isNotEmpty) {
        final promo = await _dbService.getPromoByCode(promoCode);
        if (promo != null && promo.isValid) {
          final subtotal = totalWeightKg * serviceType.basePricePerKg;
          discountAmount = promo.calculateDiscount(subtotal);
        }
      }

      final order = OrderModel.create(
        customerId: customerId,
        customerName: customerName,
        customerPhone: customerPhone,
        serviceType: serviceType,
        totalWeightKg: totalWeightKg,
        soapPreference: soapPreference,
        promoCode: promoCode,
        discountAmount: discountAmount,
        pickupRequested: pickupRequested,
        pickupScheduledAt: pickupScheduledAt,
        deliveryRequested: deliveryRequested,
        deliveryScheduledAt: deliveryScheduledAt,
        deliveryAddress: deliveryAddress,
        notes: notes,
      );

      await _dbService.createOrder(order);
      _currentOrder = order;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadCustomerOrders(String customerId) async {
    _setLoading(true);
    try {
      // Use a one-time fetch or stream - here we set up a stream listener
      _dbService.streamOrdersByCustomer(customerId).listen((orders) {
        _orders = orders;
        notifyListeners();
      });
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    try {
      await _dbService.updateOrder(orderId, {
        'status': newStatus.name,
        if (newStatus == OrderStatus.completed) 'completedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void setCurrentOrder(OrderModel? order) {
    _currentOrder = order;
    notifyListeners();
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
