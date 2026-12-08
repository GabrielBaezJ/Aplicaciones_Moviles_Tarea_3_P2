import 'package:flutter/material.dart';

import '../models/user_model.dart';

class ProfileView extends StatelessWidget {
  final UserModel user;
  const ProfileView(this.user, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Mi perfil')),
    body: ListTile(
      title: const Text('Correo electrónico'),
      subtitle: Text(user.email),
    ),
  );
}
