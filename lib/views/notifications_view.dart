import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/notification_model.dart';
import '../viewmodels/notification_viewmodel.dart';
import '../widgets/empty_state.dart';

class NotificationsView extends StatefulWidget {
  const NotificationsView({super.key});

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {
  @override
  void initState() {
    super.initState();
    final viewModel = context.read<NotificationViewModel>();
    Future.microtask(viewModel.load);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Notificaciones')),
    body: Consumer<NotificationViewModel>(
      builder: (context, viewModel, _) {
        final notifications = viewModel.notifications;
        if (notifications.isEmpty && viewModel.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (notifications.isEmpty && viewModel.error != null) {
          return EmptyState(
            icon: Icons.cloud_off_outlined,
            title: viewModel.error!,
            action: FilledButton.tonalIcon(
              onPressed: viewModel.load,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: viewModel.load,
          child: notifications.isEmpty
              ? const EmptyState(
                  icon: Icons.notifications_none,
                  title: 'Aún no tienes notificaciones.',
                  subtitle:
                      'Aquí verás tus compras y el avance de tus pedidos.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: notifications.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) =>
                      _NotificationTile(notifications[index]),
                ),
        );
      },
    ),
  );
}

class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;

  const _NotificationTile(this.notification);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final pedidoId = notification.pedidoId;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: notification.esCompra
                  ? colors.primaryContainer
                  : colors.tertiaryContainer,
              foregroundColor: notification.esCompra
                  ? colors.onPrimaryContainer
                  : colors.onTertiaryContainer,
              child: Icon(
                notification.esCompra
                    ? Icons.shopping_bag_outlined
                    : Icons.local_cafe_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          notification.titulo,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formatDate(notification.fecha),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.cuerpo,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  if (pedidoId != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Pedido ${pedidoId.length > 6 ? pedidoId.substring(0, 6) : pedidoId}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final elapsed = DateTime.now().difference(date);
    if (elapsed.inMinutes < 1) return 'Ahora';
    if (elapsed.inHours < 1) return 'Hace ${elapsed.inMinutes} min';
    if (elapsed.inDays < 1) return 'Hace ${elapsed.inHours} h';

    String pad(int value) => value.toString().padLeft(2, '0');
    return '${pad(date.day)}/${pad(date.month)}/${date.year} '
        '${pad(date.hour)}:${pad(date.minute)}';
  }
}
