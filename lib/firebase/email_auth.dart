import 'package:firebase_auth/firebase_auth.dart';

class EmailAuth {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  Future<bool> createUser(String email, String password) async {
    try {
      final credentials = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password
      );
      credentials.user?.sendEmailVerification();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      final credentials = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password
      );
      if (credentials.user?.emailVerified ?? false) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }
}