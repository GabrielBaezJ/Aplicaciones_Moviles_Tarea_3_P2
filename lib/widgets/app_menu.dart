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
      } else {
        try {
          await context.read<AuthViewModel>().signOut();
        } catch (_) {
          if (context.mounted)
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No se pudo cerrar la sesión.')),
            );
        }
      }
    },
    itemBuilder: (_) => const [
      PopupMenuItem(value: AppRoutes.profile, child: Text('Mi perfil')),
      PopupMenuItem(value: 'salir', child: Text('Cerrar sesión')),
    ],
  );
}
