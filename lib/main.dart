import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'firebase_options.dart';
import 'managers/session_manager.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/main_screen.dart';
import 'widgets/common_widgets.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseOptions);

  try {
    await SessionManager.instance.restore().timeout(
      const Duration(seconds: 10),
    );
  } catch (e) {
    // No internet: the user can log in again later
    SessionManager.instance.user = null;
  }

  runApp(const CoffeeShopApp());
}

class CoffeeShopApp extends StatelessWidget {
  const CoffeeShopApp({super.key});

  // A user who is still logged in goes straight to the dashboard
  Widget getFirstScreen() {
    final user = SessionManager.instance.user;
    if (user == null) return const MainScreen();
    if (user.isAdmin) return const AdminDashboardScreen();
    return const DashboardScreen();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Coffee Bliss',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: messengerKey,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: brown),
        scaffoldBackgroundColor: coffeeBg,
        // labelLarge is the text on the buttons
        textTheme: const TextTheme(labelLarge: slantedFont),
      ),
      home: getFirstScreen(),
    );
  }
}
