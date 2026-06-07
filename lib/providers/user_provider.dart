import 'package:flutter/material.dart';
import 'package:laundry_app/models/user_model.dart';
import 'package:laundry_app/services/auth_service.dart';
import 'package:laundry_app/services/database_service.dart';

class UserProvider extends ChangeNotifier {
  final AuthService _authService;
  final DatabaseService _dbService;

  UserProvider({required AuthService authService, required DatabaseService dbService})
      : _authService = authService,
        _dbService = dbService;

  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  bool get isCustomer => _user?.role == UserRole.customer;
  bool get isStaff => _user?.role == UserRole.staff;
  bool get isAdmin => _user?.role == UserRole.admin;

  Future<void> loadUser() async {
    final uid = _authService.currentUserId;
    if (uid == null) {
      _user = null;
      notifyListeners();
      return;
    }

    _setLoading(true);
    try {
      _user = await _dbService.getUser(uid);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> register({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    String? address,
  }) async {
    _setLoading(true);
    try {
      final cred = await _authService.registerWithEmail(
        email: email,
        password: password,
      );

      final newUser = UserModel(
        uid: cred.user!.uid,
        email: email,
        fullName: fullName,
        phoneNumber: phoneNumber,
        role: UserRole.customer,
        address: address,
        createdAt: DateTime.now(),
      );

      await _dbService.createUser(newUser);
      _user = newUser;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      await _authService.loginWithEmail(email: email, password: password);
      await loadUser();
      _error = null;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    await _authService.signOut();
    _user = null;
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
