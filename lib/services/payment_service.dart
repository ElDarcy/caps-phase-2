import 'dart:io';
import 'package:laundry_app/core/utils/helpers.dart';
import 'package:laundry_app/models/payment_model.dart';
import 'package:laundry_app/services/database_service.dart';
import 'package:laundry_app/services/storage_service.dart';

class PaymentService {
  final DatabaseService _db;
  final StorageService _storage;

  PaymentService({required DatabaseService databaseService, required StorageService storageService})
      : _db = databaseService,
        _storage = storageService;

  /// Create a cash payment record
  Future<PaymentModel> createCashPayment({
    required String orderId,
    required String customerId,
    required double amount,
  }) async {
    final payment = PaymentModel(
      paymentId: Helpers.generateTransactionRef(),
      orderId: orderId,
      customerId: customerId,
      amount: amount,
      method: PaymentMethod.cash,
      status: PaymentStatus.pending,
      createdAt: DateTime.now(),
    );
    await _db.createPayment(payment);
    return payment;
  }

  /// Create a GCash payment with QR upload
  Future<PaymentModel> createGcashPayment({
    required String orderId,
    required String customerId,
    required double amount,
    required File qrImageFile,
  }) async {
    final paymentId = Helpers.generateTransactionRef();

    // Upload QR image first
    final qrUrl = await _storage.uploadGcashQrProof(
      file: qrImageFile,
      paymentId: paymentId,
    );

    final payment = PaymentModel(
      paymentId: paymentId,
      orderId: orderId,
      customerId: customerId,
      amount: amount,
      method: PaymentMethod.gcash,
      status: PaymentStatus.pending,
      gcashQrUrl: qrUrl,
      createdAt: DateTime.now(),
    );

    await _db.createPayment(payment);
    return payment;
  }

  /// Admin verifies a payment
  Future<void> verifyPayment({
    required String paymentId,
    required String adminId,
  }) async {
    await _db.updatePayment(paymentId, {
      'status': PaymentStatus.verified.name,
      'verifiedBy': adminId,
      'verifiedAt': DateTime.now().toIso8601String(),
    });
  }

  /// Reject a payment
  Future<void> rejectPayment({
    required String paymentId,
    required String adminId,
  }) async {
    await _db.updatePayment(paymentId, {
      'status': PaymentStatus.rejected.name,
      'verifiedBy': adminId,
      'verifiedAt': DateTime.now().toIso8601String(),
    });
  }

  Stream<PaymentModel?> streamPayment(String paymentId) {
    return _db.streamPayment(paymentId);
  }
}
