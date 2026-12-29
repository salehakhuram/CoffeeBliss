import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import '../services/firebase_service.dart';

// Repository pattern: all the Firebase code for accounts is in this class.
class UserRepository {
  final auth = FirebaseService.instance.auth;
  final users = FirebaseService.instance.db.collection('users');

  // Firebase Authentication keeps the password. We never save it.
  Future<AppUser> signUp(String name, String email, String password) async {
    final result = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = AppUser(id: result.user!.uid, name: name, email: email);
    await users.doc(user.id).set(user.toMap());
    return user;
  }

  Future<AppUser> login(String email, String password) async {
    await auth.signInWithEmailAndPassword(email: email, password: password);
    return (await getCurrentUser())!;
  }

  Future<void> logout() => auth.signOut();

  // The user who is logged in on this phone, or null
  Future<AppUser?> getCurrentUser() async {
    final account = auth.currentUser;
    if (account == null) return null;

    final doc = await users.doc(account.uid).get();
    if (doc.exists) return AppUser.fromMap(doc.id, doc.data()!);

    // The internet stopped during sign up, so the details are missing
    String email = account.email ?? '';
    final user = AppUser(
      id: account.uid,
      name: email.split('@').first,
      email: email,
    );
    await users.doc(user.id).set(user.toMap());
    return user;
  }

  Future<void> updateDetails(
    String id, {
    required String name,
    required String phone,
    required String address,
  }) {
    return users.doc(id).update({
      'name': name,
      'phone': phone,
      'address': address,
    });
  }

  // Firebase asks for the old password again before it is changed
  Future<void> changePassword(String oldPassword, String newPassword) async {
    final account = auth.currentUser!;
    await account.reauthenticateWithCredential(
      EmailAuthProvider.credential(
        email: account.email!,
        password: oldPassword,
      ),
    );
    await account.updatePassword(newPassword);
  }

  Future<void> sendPasswordReset(String email) {
    return auth.sendPasswordResetEmail(email: email);
  }

  // Only an admin can do this. Returns false if there is no such account.
  Future<bool> makeAdmin(String email) async {
    final result = await users.where('email', isEqualTo: email).get();
    if (result.docs.isEmpty) return false;
    await result.docs.first.reference.update({'role': 'admin'});
    return true;
  }
}
