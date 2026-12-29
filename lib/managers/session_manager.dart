import '../models/app_user.dart';
import '../repositories/menu_repository.dart';
import '../repositories/user_repository.dart';
import 'cart_manager.dart';

// Singleton pattern: remembers who is logged in.
class SessionManager {
  SessionManager._();
  static final SessionManager instance = SessionManager._();

  AppUser? user;

  Future<void> start(AppUser newUser) async {
    user = newUser;
    if (newUser.isAdmin) {
      await MenuRepository().prepareMenu();
    } else {
      CartManager.instance.start(newUser.id);
    }
  }

  Future<void> logout() async {
    CartManager.instance.stop();
    user = null;
    await UserRepository().logout();
  }

  // Called when the app starts, so the user stays logged in.
  Future<void> restore() async {
    final savedUser = await UserRepository().getCurrentUser();
    if (savedUser != null) await start(savedUser);
  }

  // Reads the user again after the details were changed.
  Future<void> refresh() async {
    user = await UserRepository().getCurrentUser();
  }
}
