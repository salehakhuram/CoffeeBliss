import 'package:material_ui/material_ui.dart';

import '../models/order_data.dart';
import '../repositories/order_repository.dart';
import '../widgets/common_widgets.dart';
import '../widgets/order_card.dart';

// The admin sees the orders of all customers here. New orders appear live.
class OrderManagementScreen extends StatefulWidget {
  const OrderManagementScreen({super.key});

  @override
  State<OrderManagementScreen> createState() => _OrderManagementScreenState();
}

class _OrderManagementScreenState extends State<OrderManagementScreen> {
  final orderStream = OrderRepository().watchOrders();
  String filter = 'All';

  // Not a status: orders with a payment screenshot that is not checked yet
  static const String toCheck = 'Payment to check';

  bool isShown(OrderData order) {
    if (filter == toCheck) return order.needsPaymentCheck;
    return filter == 'All' || order.status == filter;
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Orders',
      children: [
        DropdownButton<String>(
          value: filter,
          isExpanded: true,
          items: [
            for (final status in ['All', toCheck, ...OrderStatus.all])
              DropdownMenuItem(value: status, child: Text(status)),
          ],
          onChanged: (value) => setState(() => filter = value!),
        ),
        const SizedBox(height: 12),
        LiveData(
          stream: orderStream,
          builder: (allOrders) {
            final orders = [
              for (final order in allOrders)
                if (isShown(order)) order,
            ];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${orders.length} of ${allOrders.length} orders',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                if (orders.isEmpty)
                  const Text('No orders here', textAlign: TextAlign.center),
                for (final order in orders) OrderCard(order: order),
              ],
            );
          },
        ),
      ],
    );
  }
}
