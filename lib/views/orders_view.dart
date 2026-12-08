import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/order_model.dart';
import '../viewmodels/order_viewmodel.dart';
import '../widgets/order_status_chip.dart';

class OrdersView extends StatelessWidget {
  final String userId;

  const OrdersView({required this.userId, super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Mis pedidos')),
    body: StreamBuilder<List<OrderModel>>(
      stream: context.read<OrderViewModel>().watchOrders(userId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('No se pudieron cargar los pedidos.'),
          );
        }
        final orders = snapshot.data;
        if (orders == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (orders.isEmpty) {
          return const Center(child: Text('Aún no tienes pedidos.'));
        }
        return ListView.builder(
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final order = orders[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Pedido ${order.id.substring(0, 6)}'),
                        OrderStatusChip(status: order.status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...order.items.map(
                      (item) => Text('${item.cantidad} × ${item.nombre}'),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Total: \$${order.total.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      'Registrado: ${MaterialLocalizations.of(context).formatShortDate(order.createdAt)}',
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ),
  );
}
