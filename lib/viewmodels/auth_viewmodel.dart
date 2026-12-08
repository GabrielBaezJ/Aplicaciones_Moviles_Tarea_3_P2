import '../services/auth_service.dart';

class AuthViewModel {
  final AuthService service;
  AuthViewModel(this.service);
  late final session = service.session;
  Future<void> submit(String email, String password, bool register) =>
      service.authenticate(email.trim(), password, register);
  Future<void> signOut() => service.signOut();
}
