import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../models/order_data.dart';
import '../models/sales_summary.dart';
import '../repositories/order_repository.dart';
import '../widgets/common_widgets.dart';
import '../widgets/order_card.dart';

class SalesAnalyticsScreen extends StatefulWidget {
  const SalesAnalyticsScreen({super.key});

  @override
  State<SalesAnalyticsScreen> createState() => _SalesAnalyticsScreenState();
}

class _SalesAnalyticsScreenState extends State<SalesAnalyticsScreen> {
  final orderStream = OrderRepository().watchOrders();

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Sales Analytics',
      children: [LiveData(stream: orderStream, builder: buildSales)],
    );
  }

  Widget buildSales(List<OrderData> orders) {
    final summary = SalesSummary(orders);
    const headingStyle = TextStyle(fontSize: 18, color: brown);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InfoCard(
          child: Column(
            children: [
              InfoRow('Orders', '${summary.orderCount}'),
              InfoRow('Sales today', money(summary.todaySales)),
              InfoRow('All sales', money(summary.totalSales), bold: true),
            ],
          ),
        ),
        const Text('Best sellers', style: headingStyle),
        const SizedBox(height: 6),
        InfoCard(
          child: Column(
            children: [
              if (summary.topItems.isEmpty) const Text('Nothing sold yet'),
              for (final item in summary.topItems)
                InfoRow(item.key, '${item.value} sold'),
            ],
          ),
        ),
        const Text('Latest orders', style: headingStyle),
        const SizedBox(height: 6),
        for (final order in orders.take(20)) OrderCard(order: order),
      ],
    );
  }
}
