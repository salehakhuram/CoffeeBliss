import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../widgets/cart_button.dart';
import '../widgets/dashboard_page.dart';
import '../widgets/menu_list.dart';
import '../widgets/side_menu.dart';
import 'contact_screen.dart';
import 'feedback_screen.dart';
import 'my_orders_screen.dart';
import 'profile_screen.dart';
import 'top_deals_screen.dart';

// First screen of the customer: the full menu.
// The other screens are in the side menu (three lines button).
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      drawer: SideMenu(
        items: [
          DashboardItem('Top Deals', Icons.local_offer, TopDealsScreen()),
          DashboardItem(
            'Track My Orders',
            Icons.delivery_dining,
            MyOrdersScreen(),
          ),
          DashboardItem('Feedback', Icons.star, FeedbackScreen()),
          DashboardItem('My Profile', Icons.person, ProfileScreen()),
          DashboardItem('Contact Us', Icons.phone, ContactScreen()),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            DashboardTop(
              subtitle: 'What would you like today?',
              left: DrawerButton(color: cartBg),
              right: CartButton(color: cartBg),
            ),
            Padding(padding: EdgeInsets.all(16), child: MenuList()),
          ],
        ),
      ),
    );
  }
}
