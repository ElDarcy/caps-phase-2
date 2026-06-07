import 'package:flutter/material.dart';
import 'package:laundry_app/models/payment_model.dart';
import 'package:laundry_app/services/payment_service.dart';

class PaymentProvider extends ChangeNotifier {
  final PaymentService _paymentService;

  PaymentProvider({required PaymentService paymentService}) : _paymentService = paymentService;

  PaymentModel? _currentPayment;
  bool _isLoading = false;
  String? _error;

  PaymentModel? get currentPayment => _currentPayment;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> createCashPayment({
    required String orderId,
    required String customerId,
    required double amount,
  }) async {
    _setLoading(true);
    try {
      _currentPayment = await _paymentService.createCashPayment(
        orderId: orderId,
        customerId: customerId,
        amount: amount,
      );
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> verifyPayment(String paymentId, String adminId) async {
    _setLoading(true);
    try {
      await _paymentService.verifyPayment(paymentId: paymentId, adminId: adminId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  void listenToPayment(String paymentId) {
    _paymentService.streamPayment(paymentId).listen((payment) {
      _currentPayment = payment;
      notifyListeners();
    });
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
