import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/cart_viewmodel.dart';
import '../viewmodels/order_viewmodel.dart';

class CartView extends StatefulWidget {
  final String userId;

  const CartView({required this.userId, super.key});

  @override
  State<CartView> createState() => _CartViewState();
}

class _CartViewState extends State<CartView> {
  bool _submitting = false;

  Future<void> _confirmOrder() async {
    if (_submitting) return;
    final cart = context.read<CartViewModel>();
    if (cart.items.isEmpty) return;

    setState(() => _submitting = true);
    try {
      final result = await context.read<OrderViewModel>().submit(
        userId: widget.userId,
        items: cart.items,
      );
      cart.clear();
      if (!mounted) return;
      final message = result.notificationError == null
          ? 'Pedido registrado correctamente.'
          : 'Pedido registrado, pero no se pudo enviar la notificación.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
      if (result.notificationError != null) {
        debugPrint(
          'No se pudo notificar el pedido: ${result.notificationError}',
        );
      }
    } on Exception catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo registrar el pedido: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Carrito')),
    body: Consumer<CartViewModel>(
      builder: (context, cart, _) {
        if (cart.items.isEmpty) {
          return const Center(child: Text('Tu carrito está vacío.'));
        }
        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: cart.items.length,
                itemBuilder: (context, index) {
                  final item = cart.items[index];
                  return ListTile(
                    title: Text(item.nombre),
                    subtitle: Text(
                      '\$${item.precio.toStringAsFixed(2)} c/u · '
                      'Subtotal: \$${item.subtotal.toStringAsFixed(2)}',
                    ),
                    leading: IconButton(
                      tooltip: 'Quitar una unidad',
                      onPressed: () => cart.decrement(item.productId),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${item.cantidad}'),
                        IconButton(
                          tooltip: 'Agregar una unidad',
                          onPressed: () => cart.increment(item.productId),
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                        IconButton(
                          tooltip: 'Quitar producto',
                          onPressed: () => cart.remove(item.productId),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Total: \$${cart.total.toStringAsFixed(2)}',
                    textAlign: TextAlign.end,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _submitting ? null : _confirmOrder,
                    child: Text(
                      _submitting ? 'Registrando...' : 'Confirmar compra',
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}
