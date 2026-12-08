import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

class AuthService {
  final auth = FirebaseAuth.instance;
  Stream<UserModel?> get session => auth.authStateChanges().map(
    (u) => u == null ? null : UserModel(u.uid, u.email ?? ''),
  );
  Future<void> authenticate(
    String email,
    String password,
    bool register,
  ) async {
    if (register) {
      await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } else {
      await auth.signInWithEmailAndPassword(email: email, password: password);
    }
  }

  Future<void> signOut() => auth.signOut();
}
