import 'package:material_ui/material_ui.dart';

import '../widgets/dashboard_page.dart';
import 'admin_item_management_screen.dart';
import 'contact_screen.dart';
import 'coupon_management_screen.dart';
import 'order_management_screen.dart';
import 'profile_screen.dart';
import 'reviews_screen.dart';
import 'sales_analytics_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DashboardPage(
      subtitle: 'Manage your coffee shop',
      items: [
        DashboardItem(
          'Item Management',
          Icons.local_cafe,
          AdminItemManagementScreen(),
        ),
        DashboardItem(
          'Order Management',
          Icons.receipt_long,
          OrderManagementScreen(),
        ),
        DashboardItem('Coupons', Icons.local_offer, CouponManagementScreen()),
        DashboardItem('Feedback / Review', Icons.star, ReviewsScreen()),
        DashboardItem(
          'Sales Analytics',
          Icons.bar_chart,
          SalesAnalyticsScreen(),
        ),
        DashboardItem('Admin Profile', Icons.person, ProfileScreen()),
        DashboardItem('Contact Us', Icons.phone, ContactScreen()),
      ],
    );
  }
}
