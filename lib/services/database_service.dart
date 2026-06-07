import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:laundry_app/config/environment.dart';
import 'package:laundry_app/models/delivery_model.dart';
import 'package:laundry_app/models/loyalty_model.dart';
import 'package:laundry_app/models/machine_model.dart';
import 'package:laundry_app/models/order_model.dart';
import 'package:laundry_app/models/payment_model.dart';
import 'package:laundry_app/models/promo_model.dart';
import 'package:laundry_app/models/user_model.dart';

/// Generic Firestore CRUD service for all collections
class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ─── Users ───
  Future<void> createUser(UserModel user) async {
    await _firestore
        .collection(Environment.usersCollection)
        .doc(user.uid)
        .set(user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _firestore.collection(Environment.usersCollection).doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.data()!);
  }

  Stream<UserModel?> streamUser(String uid) {
    return _firestore
        .collection(Environment.usersCollection)
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromMap(doc.data()!) : null);
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _firestore.collection(Environment.usersCollection).doc(uid).update(data);
  }

  Future<List<UserModel>> getUsersByRole(UserRole role) async {
    final snapshot = await _firestore
        .collection(Environment.usersCollection)
        .where('role', isEqualTo: role.value)
        .where('isActive', isEqualTo: true)
        .get();
    return snapshot.docs.map((d) => UserModel.fromMap(d.data())).toList();
  }

  // ─── Orders ───
  Future<void> createOrder(OrderModel order) async {
    await _firestore
        .collection(Environment.ordersCollection)
        .doc(order.orderId)
        .set(order.toMap());
  }

  Future<OrderModel?> getOrder(String orderId) async {
    final doc = await _firestore.collection(Environment.ordersCollection).doc(orderId).get();
    if (!doc.exists) return null;
    return OrderModel.fromMap(doc.data()!);
  }

  Stream<OrderModel?> streamOrder(String orderId) {
    return _firestore
        .collection(Environment.ordersCollection)
        .doc(orderId)
        .snapshots()
        .map((doc) => doc.exists ? OrderModel.fromMap(doc.data()!) : null);
  }

  Stream<List<OrderModel>> streamOrdersByCustomer(String customerId) {
    return _firestore
        .collection(Environment.ordersCollection)
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((d) => OrderModel.fromMap(d.data())).toList());
  }

  Stream<List<OrderModel>> streamAllOrders({OrderStatus? status}) {
    Query<Map<String, dynamic>> query = _firestore
        .collection(Environment.ordersCollection)
        .orderBy('createdAt', descending: true);
    if (status != null) {
      query = query.where('status', isEqualTo: status.name);
    }
    return query
        .snapshots()
        .map((snapshot) => snapshot.docs.map((d) => OrderModel.fromMap(d.data())).toList());
  }

  Future<void> updateOrder(String orderId, Map<String, dynamic> data) async {
    await _firestore.collection(Environment.ordersCollection).doc(orderId).update(data);
  }

  // ─── Machines ───
  Future<void> createMachine(MachineModel machine) async {
    await _firestore
        .collection(Environment.machinesCollection)
        .doc(machine.machineId)
        .set(machine.toMap());
  }

  Stream<List<MachineModel>> streamMachines() {
    return _firestore
        .collection(Environment.machinesCollection)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((d) => MachineModel.fromMap(d.data())).toList());
  }

  Future<void> updateMachine(String machineId, Map<String, dynamic> data) async {
    await _firestore.collection(Environment.machinesCollection).doc(machineId).update(data);
  }

  // ─── Payments ───
  Future<void> createPayment(PaymentModel payment) async {
    await _firestore
        .collection(Environment.paymentsCollection)
        .doc(payment.paymentId)
        .set(payment.toMap());
  }

  Stream<PaymentModel?> streamPayment(String paymentId) {
    return _firestore
        .collection(Environment.paymentsCollection)
        .doc(paymentId)
        .snapshots()
        .map((doc) => doc.exists ? PaymentModel.fromMap(doc.data()!) : null);
  }

  Future<void> updatePayment(String paymentId, Map<String, dynamic> data) async {
    await _firestore.collection(Environment.paymentsCollection).doc(paymentId).update(data);
  }

  // ─── Deliveries ───
  Future<void> createDelivery(DeliveryModel delivery) async {
    await _firestore
        .collection(Environment.deliveriesCollection)
        .doc(delivery.deliveryId)
        .set(delivery.toMap());
  }

  Stream<List<DeliveryModel>> streamDeliveries({DeliveryStatus? status}) {
    Query<Map<String, dynamic>> query = _firestore
        .collection(Environment.deliveriesCollection)
        .orderBy('queuePosition');
    if (status != null) {
      query = query.where('status', isEqualTo: status.name);
    }
    return query
        .snapshots()
        .map((snapshot) => snapshot.docs.map((d) => DeliveryModel.fromMap(d.data())).toList());
  }

  Future<void> updateDelivery(String deliveryId, Map<String, dynamic> data) async {
    await _firestore.collection(Environment.deliveriesCollection).doc(deliveryId).update(data);
  }

  // ─── Promos ───
  Future<void> createPromo(PromoModel promo) async {
    await _firestore
        .collection(Environment.promosCollection)
        .doc(promo.promoId)
        .set(promo.toMap());
  }

  Stream<List<PromoModel>> streamActivePromos() {
    final now = Timestamp.now();
    return _firestore
        .collection(Environment.promosCollection)
        .where('isActive', isEqualTo: true)
        .where('validFrom', isLessThanOrEqualTo: now)
        .where('validUntil', isGreaterThanOrEqualTo: now)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((d) => PromoModel.fromMap(d.data())).toList());
  }

  Future<PromoModel?> getPromoByCode(String code) async {
    final snapshot = await _firestore
        .collection(Environment.promosCollection)
        .where('code', isEqualTo: code.toUpperCase())
        .where('isActive', isEqualTo: true)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return PromoModel.fromMap(snapshot.docs.first.data());
  }

  Future<void> updatePromo(String promoId, Map<String, dynamic> data) async {
    await _firestore.collection(Environment.promosCollection).doc(promoId).update(data);
  }

  // ─── Loyalty ───
  Future<void> createLoyaltyRecord(LoyaltyModel loyalty) async {
    await _firestore
        .collection(Environment.loyaltyCollection)
        .doc(loyalty.userId)
        .set(loyalty.toMap());
  }

  Future<LoyaltyModel?> getLoyaltyRecord(String userId) async {
    final doc = await _firestore.collection(Environment.loyaltyCollection).doc(userId).get();
    if (!doc.exists) return null;
    return LoyaltyModel.fromMap(doc.data()!);
  }

  Stream<LoyaltyModel?> streamLoyaltyRecord(String userId) {
    return _firestore
        .collection(Environment.loyaltyCollection)
        .doc(userId)
        .snapshots()
        .map((doc) => doc.exists ? LoyaltyModel.fromMap(doc.data()!) : null);
  }

  Future<void> updateLoyalty(String userId, Map<String, dynamic> data) async {
    await _firestore.collection(Environment.loyaltyCollection).doc(userId).update(data);
  }

  // ─── Analytics / Aggregations ───
  Future<int> getActiveOrdersCount() async {
    final snapshot = await _firestore
        .collection(Environment.ordersCollection)
        .where('status', whereIn: [
          'received',
          'washing',
          'drying',
          'folding',
          'readyForDelivery',
          'delivering'
        ])
        .count()
        .get();
    return snapshot.count ?? 0;
  }

  Future<double> getTodayRevenue() async {
    final startOfDay = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final snapshot = await _firestore
        .collection(Environment.paymentsCollection)
        .where('status', isEqualTo: 'verified')
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .get();
    double total = 0.0;
    for (final doc in snapshot.docs) {
      total += ((doc.data()['amount'] ?? 0) as num).toDouble();
    }
    return total;
  }
}
