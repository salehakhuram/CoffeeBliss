import 'package:material_ui/material_ui.dart';

import '../models/order_data.dart';
import '../screens/order_detail_screen.dart';
import 'common_widgets.dart';
import 'order_feedback.dart';

// Short information about an order. A tap opens the full order.
class OrderCard extends StatelessWidget {
  final OrderData order;
  final bool showFeedback; // for the customer

  const OrderCard({super.key, required this.order, this.showFeedback = false});

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      onTap: () => openScreen(context, OrderDetailScreen(code: order.code)),
      child: Column(
        children: [
          InfoRow('Order', order.code, bold: true),
          InfoRow('Customer', order.customerName),
          InfoRow('Time', order.dateText),
          InfoRow('Total', money(order.total)),
          InfoRow('Payment', order.paymentStatus),
          InfoRow('Status', order.status, bold: true),
          if (order.needsPaymentCheck && !showFeedback)
            const Text(
              'Check the payment',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          if (showFeedback) OrderFeedback(code: order.code),
        ],
      ),
    );
  }
}
