import 'package:flutter/material.dart';

import '../models/order_model.dart';

class OrderStatusChip extends StatelessWidget {
  final OrderStatus status;

  const OrderStatusChip({required this.status, super.key});

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      OrderStatus.registrado => Colors.blue,
      OrderStatus.enPreparacion => Colors.orange,
      OrderStatus.listo => Colors.green,
      OrderStatus.entregado => Colors.grey,
    };
    return Chip(
      label: Text(status.label),
      backgroundColor: color.withValues(alpha: 0.15),
      side: BorderSide(color: color),
    );
  }
}
