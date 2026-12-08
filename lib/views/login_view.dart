import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../viewmodels/auth_viewmodel.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});
  @override
  State<LoginView> createState() => _LoginState();
}

class _LoginState extends State<LoginView> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool register = false;
  bool busy = false;
  String? error;
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await context.read<AuthViewModel>().submit(
        email.text,
        password.text,
        register,
      );
    } on FirebaseAuthException catch (e) {
      if (mounted)
        setState(
          () => error = 'No se pudo completar la solicitud (${e.code}).',
        );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(register ? 'Registro' : 'Iniciar sesión')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextField(
          controller: email,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Correo electrónico'),
        ),
        TextField(
          controller: password,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Contraseña'),
        ),
        if (error != null) Text(error!),
        FilledButton(
          onPressed: busy ? null : submit,
          child: Text(register ? 'Registrarme' : 'Entrar'),
        ),
        TextButton(
          onPressed: busy
              ? null
              : () => setState(() {
                  register = !register;
                  error = null;
                }),
          child: Text(register ? 'Ya tengo cuenta' : 'Crear cuenta'),
        ),
      ],
    ),
  );
}
