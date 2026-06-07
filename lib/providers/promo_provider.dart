import 'package:flutter/material.dart';
import 'package:laundry_app/models/promo_model.dart';
import 'package:laundry_app/services/database_service.dart';

class PromoProvider extends ChangeNotifier {
  final DatabaseService _dbService;

  PromoProvider({required DatabaseService dbService}) : _dbService = dbService;

  List<PromoModel> _promos = [];
  PromoModel? _appliedPromo;
  bool _isLoading = false;
  String? _error;

  List<PromoModel> get promos => _promos;
  PromoModel? get appliedPromo => _appliedPromo;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void listenToActivePromos() {
    _dbService.streamActivePromos().listen((promos) {
      _promos = promos;
      notifyListeners();
    });
  }

  Future<void> loadPromos() async {
    _setLoading(true);
    try {
      listenToActivePromos();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> applyPromoCode(String code, double orderAmount) async {
    _setLoading(true);
    try {
      final promo = await _dbService.getPromoByCode(code);
      if (promo != null && promo.isValid) {
        final discount = promo.calculateDiscount(orderAmount);
        if (discount > 0) {
          _appliedPromo = promo;
          _error = null;
          _setLoading(false);
          return true;
        }
      }
      _error = 'Invalid or expired promo code';
      _appliedPromo = null;
      return false;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void clearAppliedPromo() {
    _appliedPromo = null;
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
