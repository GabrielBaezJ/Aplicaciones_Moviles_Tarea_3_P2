import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/cart_item_model.dart';
import '../models/order_model.dart';

class OrderService {
  final FirebaseFirestore firestore;

  OrderService({FirebaseFirestore? firestore})
    : firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _orders =>
      firestore.collection('pedidos');

  Future<OrderModel> createOrder({
    required String userId,
    required List<CartItemModel> items,
  }) async {
    if (userId.isEmpty) {
      throw ArgumentError.value(userId, 'userId', 'No puede estar vacío');
    }
    if (items.isEmpty) {
      throw ArgumentError.value(
        items,
        'items',
        'El pedido debe tener artículos',
      );
    }

    final createdAt = DateTime.now();
    final total = items.fold<double>(
      0,
      (runningTotal, item) => runningTotal + item.subtotal,
    );
    final reference = await _orders.add({
      'userId': userId,
      'items': items.map((item) => item.toMap()).toList(),
      'total': total,
      'status': OrderStatus.registrado.value,
      'createdAt': Timestamp.fromDate(createdAt),
    });

    return OrderModel(
      id: reference.id,
      userId: userId,
      items: List.unmodifiable(items),
      total: total,
      status: OrderStatus.registrado,
      createdAt: createdAt,
    );
  }

  Stream<List<OrderModel>> watchOrders(String userId) =>
      _orders.where('userId', isEqualTo: userId).snapshots().map((snapshot) {
        final orders = snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.id, doc.data()))
            .toList();
        orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return orders;
      });
}
