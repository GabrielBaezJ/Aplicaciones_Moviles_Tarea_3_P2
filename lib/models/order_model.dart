import 'package:cloud_firestore/cloud_firestore.dart';

import 'cart_item_model.dart';

enum OrderStatus {
  registrado('registrado', 'Registrado'),
  enPreparacion('en_preparacion', 'En preparación'),
  listo('listo', 'Listo'),
  entregado('entregado', 'Entregado');

  const OrderStatus(this.value, this.label);

  final String value;
  final String label;

  static OrderStatus fromValue(Object? value) {
    for (final status in values) {
      if (status.value == value) return status;
    }
    throw FormatException('Estado de pedido inválido: $value');
  }
}

class OrderModel {
  final String id;
  final String userId;
  final List<CartItemModel> items;
  final double total;
  final OrderStatus status;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.total,
    required this.status,
    required this.createdAt,
  });

  factory OrderModel.fromMap(String id, Map<String, dynamic> data) {
    final userId = data['userId'];
    final rawItems = data['items'];
    final total = data['total'];
    final rawCreatedAt = data['createdAt'];
    final DateTime? createdAt;
    if (rawCreatedAt is Timestamp) {
      createdAt = rawCreatedAt.toDate();
    } else if (rawCreatedAt is DateTime) {
      createdAt = rawCreatedAt;
    } else {
      createdAt = null;
    }

    if (userId is! String ||
        userId.isEmpty ||
        rawItems is! List ||
        rawItems.isEmpty ||
        total is! num ||
        !total.isFinite ||
        total < 0 ||
        createdAt == null) {
      throw const FormatException('Pedido con datos inválidos');
    }

    return OrderModel(
      id: id,
      userId: userId,
      items: rawItems
          .map(
            (item) => item is Map<String, dynamic>
                ? CartItemModel.fromMap(item)
                : throw const FormatException('Artículo de pedido inválido'),
          )
          .toList(),
      total: total.toDouble(),
      status: OrderStatus.fromValue(data['status']),
      createdAt: createdAt,
    );
  }
}
