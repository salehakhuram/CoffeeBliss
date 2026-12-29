import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import 'common_widgets.dart';
import 'dashboard_page.dart';

// The menu that opens from the side with the three lines button
class SideMenu extends StatelessWidget {
  final List<DashboardItem> items;

  const SideMenu({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: coffeeBg,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          BrownTop(child: Image.asset('assets/images/logo.png', height: 130)),
          const SizedBox(height: 12),
          for (final item in items)
            buildRow(item.icon, item.text, () {
              Navigator.pop(context); // closes the side menu
              openScreen(context, item.screen);
            }),
          const Divider(),
          buildRow(Icons.logout, 'Logout', () => logout(context)),
        ],
      ),
    );
  }

  Widget buildRow(IconData icon, String text, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: brown),
      title: Text(
        text,
        style: slantedFont.copyWith(fontSize: 18, color: brown),
      ),
      onTap: onTap,
    );
  }
}
