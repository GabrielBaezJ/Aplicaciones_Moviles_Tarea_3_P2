import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../routes/app_routes.dart';
import '../viewmodels/auth_viewmodel.dart';

class AppMenu extends StatelessWidget {
  const AppMenu({super.key});

  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    onSelected: (value) async {
      if (value == AppRoutes.profile) {
        Navigator.pushNamed(context, value);
      } else if (value == AppRoutes.cart) {
        Navigator.pushNamed(context, value);
      } else if (value == AppRoutes.orders) {
        Navigator.pushNamed(context, value);
      } else if (value == AppRoutes.notifications) {
        Navigator.pushNamed(context, value);
      } else {
        try {
          await context.read<AuthViewModel>().signOut();
        } catch (_) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No se pudo cerrar la sesión.')),
            );
          }
        }
      }
    },
    itemBuilder: (context) => [
      _item(AppRoutes.profile, Icons.person_outline, 'Mi perfil'),
      _item(AppRoutes.cart, Icons.shopping_cart_outlined, 'Carrito'),
      _item(AppRoutes.orders, Icons.receipt_long_outlined, 'Mis pedidos'),
      _item(
        AppRoutes.notifications,
        Icons.notifications_none_rounded,
        'Notificaciones',
      ),
      const PopupMenuDivider(),
      _item(
        'salir',
        Icons.logout_rounded,
        'Cerrar sesión',
        color: Theme.of(context).colorScheme.error,
      ),
    ],
  );

  PopupMenuItem<String> _item(
    String value,
    IconData icon,
    String label, {
    Color? color,
  }) => PopupMenuItem(
    value: value,
    child: Row(
      children: [
        Icon(icon, size: 22, color: color),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(color: color)),
      ],
    ),
  );
}
