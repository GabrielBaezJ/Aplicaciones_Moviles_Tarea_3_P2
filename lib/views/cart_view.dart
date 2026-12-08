import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/cart_item_model.dart';
import '../viewmodels/cart_viewmodel.dart';
import '../viewmodels/order_viewmodel.dart';
import '../widgets/empty_state.dart';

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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Carrito')),
      body: Consumer<CartViewModel>(
        builder: (context, cart, _) {
          if (cart.items.isEmpty) {
            return const EmptyState(
              icon: Icons.shopping_cart_outlined,
              title: 'Tu carrito está vacío.',
              subtitle: 'Agrega productos desde el catálogo.',
            );
          }
          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  itemCount: cart.items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) =>
                      _CartItemCard(item: cart.items[index], cart: cart),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  border: Border(top: BorderSide(color: colors.outlineVariant)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${cart.itemCount} '
                              '${cart.itemCount == 1 ? 'artículo' : 'artículos'}',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              'Total: \$${cart.total.toStringAsFixed(2)}',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          onPressed: _submitting ? null : _confirmOrder,
                          icon: _submitting
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Icon(Icons.check_circle_outline),
                          label: Text(
                            _submitting ? 'Registrando...' : 'Confirmar compra',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItemModel item;
  final CartViewModel cart;

  const _CartItemCard({required this.item, required this.cart});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.nombre,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Quitar producto',
                  onPressed: () => cart.remove(item.productId),
                  icon: Icon(Icons.delete_outline, color: colors.error),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '\$${item.precio.toStringAsFixed(2)} c/u · '
                    'Subtotal: \$${item.subtotal.toStringAsFixed(2)}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Quitar una unidad',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => cart.decrement(item.productId),
                  icon: const Icon(Icons.remove_rounded),
                ),
                SizedBox(
                  width: 34,
                  child: Text(
                    '${item.cantidad}',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Agregar una unidad',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => cart.increment(item.productId),
                  icon: const Icon(Icons.add_rounded),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
