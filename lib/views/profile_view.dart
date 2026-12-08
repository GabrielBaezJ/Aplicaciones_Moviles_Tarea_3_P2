import 'package:flutter/material.dart';

import '../models/user_model.dart';

class ProfileView extends StatelessWidget {
  final UserModel user;
  const ProfileView(this.user, {super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final nombre = user.email.split('@').first;

    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 12),
          Center(
            child: CircleAvatar(
              radius: 46,
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              child: Text(
                nombre.isEmpty ? '?' : nombre[0].toUpperCase(),
                style: theme.textTheme.displaySmall?.copyWith(
                  color: colors.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            nombre,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: Icon(Icons.mail_outline_rounded, color: colors.primary),
              title: const Text('Correo electrónico'),
              subtitle: Text(user.email),
            ),
          ),
        ],
      ),
    );
  }
}
