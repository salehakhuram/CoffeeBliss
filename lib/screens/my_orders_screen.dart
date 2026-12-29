import 'package:material_ui/material_ui.dart';

import '../managers/session_manager.dart';
import '../repositories/order_repository.dart';
import '../widgets/common_widgets.dart';
import '../widgets/order_card.dart';

// The customer sees all their orders here. The status updates live.
class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  final orderStream = OrderRepository().watchOrders(
    userId: SessionManager.instance.user!.id,
  );

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'My Orders',
      children: [
        LiveData(
          stream: orderStream,
          builder: (orders) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (orders.isEmpty)
                const Text('No orders yet', textAlign: TextAlign.center),
              for (final order in orders)
                OrderCard(
                  key: ValueKey(order.code),
                  order: order,
                  showFeedback: true,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
