import 'package:flutter/material.dart';

import '../models/order_model.dart';

class OrderStatusChip extends StatelessWidget {
  final OrderStatus status;

  const OrderStatusChip({required this.status, super.key});

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (status) {
      OrderStatus.registrado => (Colors.blue.shade700, Icons.receipt_long),
      OrderStatus.enPreparacion => (
        Colors.orange.shade800,
        Icons.local_fire_department_outlined,
      ),
      OrderStatus.listo => (Colors.green.shade700, Icons.check_circle_outline),
      OrderStatus.entregado => (Colors.grey.shade700, Icons.done_all),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
