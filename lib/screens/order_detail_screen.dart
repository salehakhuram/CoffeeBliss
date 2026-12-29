import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../managers/cart_manager.dart';
import '../managers/session_manager.dart';
import '../models/cart_item.dart';
import '../models/menu_item.dart';
import '../models/order_data.dart';
import '../repositories/menu_repository.dart';
import '../repositories/order_repository.dart';
import '../services/email_service.dart';
import '../services/error_messages.dart';
import '../widgets/common_widgets.dart';
import '../widgets/order_feedback.dart';
import 'photo_screen.dart';
import 'view_cart_screen.dart';

// The customer tracks the order here. The admin changes the status here.
class OrderDetailScreen extends StatefulWidget {
  final String code;

  const OrderDetailScreen({super.key, required this.code});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final repository = OrderRepository();
  late final orderStream = repository.watchOrder(widget.code);

  void setStatus(OrderData order, String status) async {
    if (await tryOnline(() => repository.setStatus(order.code, status))) {
      sendOrderEmail(order, 'Your order is now: $status');
    }
  }

  void markAsPaid(OrderData order) async {
    bool done = await tryOnline(
      () => repository.setPaymentStatus(order.code, PaymentStatus.paid),
    );
    if (done) {
      showToast('Payment approved');
      sendOrderEmail(order, 'We got your payment. Thank you!');
    }
  }

  void rejectPayment(OrderData order) async {
    if (!await confirm(context, 'Reject this payment?', 'Yes, reject')) return;
    bool done = await tryOnline(
      () => repository.setPaymentStatus(order.code, PaymentStatus.rejected),
    );
    if (done) {
      showToast('Payment rejected');
      sendOrderEmail(order, 'We did not find your payment. Please contact us.');
    }
  }

  void cancelOrder(OrderData order) async {
    if (await confirm(context, 'Cancel this order?', 'Yes, cancel')) {
      setStatus(order, OrderStatus.cancelled);
    }
  }

  // Puts the same items in the cart again, with the prices of today
  void orderAgain(OrderData order) async {
    bool done = await tryOnline(() async {
      final menu = await MenuRepository().watchCustomerMenu().first;
      for (final item in order.items) {
        double price = item.price; // a deal is not in the menu
        for (final menuItem in menu) {
          if (menuItem.name == item.name) {
            price = menuItem.price;
            if (item.extras.isNotEmpty) price += MenuItem.extrasPrice;
          }
        }
        CartManager.instance.add(
          CartItem(
            name: item.name,
            price: price,
            quantity: item.quantity,
            image: item.image,
            extras: item.extras,
          ),
        );
      }
    });
    if (done && mounted) openScreen(context, const ViewCartScreen());
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Order Details',
      children: [LiveData(stream: orderStream, builder: buildOrder)],
    );
  }

  Widget buildOrder(OrderData order) {
    bool isAdmin = SessionManager.instance.user?.isAdmin ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        buildProgress(order.status),
        if (isAdmin) ...[
          const Text('Change the status:'),
          DropdownButton<String>(
            value: order.status,
            isExpanded: true,
            items: [
              for (final status in OrderStatus.all)
                DropdownMenuItem(value: status, child: Text(status)),
            ],
            onChanged: (value) => setStatus(order, value!),
          ),
          const SizedBox(height: 12),
        ],
        InfoCard(
          child: Column(
            children: [
              InfoRow('Order', order.code, bold: true),
              InfoRow('Time', order.dateText),
              InfoRow('Name', order.customerName),
              InfoRow('Phone', order.phone),
              InfoRow('Address', order.address),
            ],
          ),
        ),
        InfoCard(
          child: Column(
            children: [
              for (final item in order.items) ...[
                InfoRow(
                  '${item.quantity} x ${item.name}',
                  money(item.subtotal),
                ),
                if (item.extras.isNotEmpty) InfoRow('   Extras', item.extras),
              ],
              const Divider(),
              InfoRow('Subtotal', money(order.subtotal)),
              InfoRow('Tax', money(order.tax)),
              if (order.coupon.isNotEmpty) InfoRow('Coupon', order.coupon),
              if (order.discount > 0)
                InfoRow('Discount', '-${money(order.discount)}'),
              if (order.delivery > 0)
                InfoRow('Delivery charges', money(order.delivery)),
              InfoRow('Total', money(order.total), bold: true),
            ],
          ),
        ),
        InfoCard(
          child: Column(
            children: [
              InfoRow('Payment', order.paymentMethod),
              InfoRow('Payment status', order.paymentStatus, bold: true),
              if (order.paymentReference.isNotEmpty)
                InfoRow('Reference', order.paymentReference),
              if (!isAdmin && order.paymentStatus == PaymentStatus.rejected)
                const Text(
                  'We did not find your payment. Please contact us.',
                  style: TextStyle(color: Colors.red),
                ),
              if (order.paymentScreenshot.isNotEmpty) ...[
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => openScreen(
                    context,
                    PhotoScreen(photo: order.paymentScreenshot),
                  ),
                  child: Image.memory(
                    base64Decode(order.paymentScreenshot),
                    height: 300,
                    gaplessPlayback: true,
                  ),
                ),
                const Text('Tap the picture to make it bigger'),
              ],
              if (isAdmin && order.needsPaymentCheck) ...[
                const SizedBox(height: 8),
                Text(
                  'Check that ${money(order.total)} is in the bank account '
                  'before you approve.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ],
            ],
          ),
        ),
        if (isAdmin && order.paymentStatus != PaymentStatus.paid)
          AppButton(
            text: order.needsPaymentCheck ? 'Approve Payment' : 'Mark as Paid',
            color: Colors.green.shade700,
            onPressed: () => markAsPaid(order),
          ),
        if (isAdmin && order.needsPaymentCheck) ...[
          const SizedBox(height: 12),
          AppButton(
            text: 'Reject Payment',
            color: Colors.red.shade700,
            onPressed: () => rejectPayment(order),
          ),
        ],
        if (!isAdmin) ...[
          InfoCard(child: OrderFeedback(code: order.code)),
          AppButton(text: 'Order Again', onPressed: () => orderAgain(order)),
          const SizedBox(height: 12),
        ],
        if (!isAdmin && order.canCancel)
          AppButton(
            text: 'Cancel Order',
            color: brownn,
            onPressed: () => cancelOrder(order),
          ),
      ],
    );
  }

  // Pending > Preparing > On the way > Delivered
  Widget buildProgress(String status) {
    if (status == OrderStatus.cancelled) {
      return const InfoCard(
        child: Text(
          'This order was cancelled',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
        ),
      );
    }
    int current = OrderStatus.all.indexOf(status);
    return InfoCard(
      child: Column(
        children: [
          for (int i = 0; i < 4; i++)
            Row(
              children: [
                Icon(
                  i <= current ? Icons.check_circle : Icons.circle_outlined,
                  color: i <= current ? Colors.green : Colors.grey,
                ),
                const SizedBox(width: 10),
                Text(
                  OrderStatus.all[i],
                  style: TextStyle(
                    fontWeight: i == current
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
