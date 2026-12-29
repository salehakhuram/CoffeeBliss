import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../models/order_data.dart';
import '../widgets/common_widgets.dart';
import 'order_detail_screen.dart';

// The customer sees this page after a new order
class OrderConfirmationScreen extends StatelessWidget {
  final OrderData order;

  const OrderConfirmationScreen({super.key, required this.order});

  void copyCode() async {
    await Clipboard.setData(ClipboardData(text: order.code));
    showToast('Order ID copied');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            buildTop(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  buildCode(),
                  buildSummary(),
                  buildNextSteps(),
                  const SizedBox(height: 8),
                  AppButton(
                    text: 'Track Order',
                    height: 60,
                    bold: true,
                    onPressed: () => replaceScreen(
                      context,
                      OrderDetailScreen(code: order.code),
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    text: 'Back to Menu',
                    color: brownn,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTop() {
    return BrownTop(
      child: Column(
        children: [
          const SizedBox(height: 16),
          // The green tick grows when the page opens
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (context, size, child) =>
                Transform.scale(scale: size, child: child),
            child: const CircleAvatar(
              radius: 48,
              backgroundColor: Colors.white,
              child: Icon(Icons.check_circle, size: 80, color: Colors.green),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Order Placed!',
            style: slantedFont.copyWith(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Thank you, ${order.customerName}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget buildCode() {
    return InfoCard(
      child: Row(
        children: [
          const Icon(Icons.receipt_long, color: brown, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Your order ID'),
                Text(
                  order.code,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: brown,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Copy order ID',
            icon: const Icon(Icons.copy, color: brownn),
            onPressed: copyCode,
          ),
        ],
      ),
    );
  }

  Widget buildSummary() {
    return InfoCard(
      child: Column(
        children: [
          for (final item in order.items)
            InfoRow('${item.quantity} x ${item.name}', money(item.subtotal)),
          const Divider(),
          InfoRow('Total', money(order.total), bold: true),
          InfoRow('Payment', order.paymentMethod),
          InfoRow('Deliver to', order.address),
        ],
      ),
    );
  }

  Widget buildNextSteps() {
    return InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'What happens next',
            style: TextStyle(fontWeight: FontWeight.bold, color: brown),
          ),
          const SizedBox(height: 8),
          if (order.needsPaymentCheck)
            buildStep(Icons.fact_check, 'We check your payment screenshot'),
          buildStep(Icons.coffee_maker, 'We prepare your order'),
          buildStep(Icons.delivery_dining, 'We bring it to your address'),
        ],
      ),
    );
  }

  Widget buildStep(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: brownn),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
