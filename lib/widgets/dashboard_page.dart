import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../managers/session_manager.dart';
import '../screens/main_screen.dart';
import 'common_widgets.dart';

// One box on the dashboard
class DashboardItem {
  final String text;
  final IconData icon;
  final Widget screen;

  const DashboardItem(this.text, this.icon, this.screen);
}

void logout(BuildContext context) async {
  if (!await confirm(context, 'Do you want to log out?', 'Log out')) return;
  await SessionManager.instance.logout();
  if (!context.mounted) return;
  openOnlyScreen(context, const MainScreen());
}

// Brown top of both dashboards, with the logo and the name of the user
class DashboardTop extends StatelessWidget {
  final String subtitle;
  final Widget? left; // the three lines button
  final Widget? right; // the cart button

  const DashboardTop({
    super.key,
    required this.subtitle,
    this.left,
    this.right,
  });

  @override
  Widget build(BuildContext context) {
    // Only the first name, so it fits in one line
    String name = SessionManager.instance.user?.name.trim() ?? '';
    name = name.split(' ').first;

    return BrownTop(
      child: Row(
        children: [
          ?left,
          Image.asset('assets/images/logo.png', height: 76),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty ? 'Hello!' : 'Hello, $name',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: slantedFont.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: slantedFont.copyWith(fontSize: 15, color: cartBg),
                ),
              ],
            ),
          ),
          ?right,
        ],
      ),
    );
  }
}

// Dashboard of the admin: boxes that open the other screens
class DashboardPage extends StatelessWidget {
  final String subtitle;
  final List<DashboardItem> items;

  const DashboardPage({super.key, required this.subtitle, required this.items});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DashboardTop(subtitle: subtitle),
            const SizedBox(height: 20),
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.35,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [for (final item in items) buildBox(context, item)],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: OutlinedButton.icon(
                onPressed: () => logout(context),
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: brown,
                  side: const BorderSide(color: brown),
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildBox(BuildContext context, DashboardItem item) {
    return Material(
      color: Colors.white,
      elevation: 3,
      shadowColor: const Color(0x664E342E),
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openScreen(context, item.screen),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: const Color(0xFFF6E3C5),
              child: Icon(item.icon, color: brown, size: 26),
            ),
            const SizedBox(height: 8),
            // FittedBox makes a long text smaller, so it fits in the box
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.text,
                  style: slantedFont.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: brown,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
