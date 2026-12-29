import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../managers/cart_manager.dart';
import '../models/cart_item.dart';
import '../widgets/common_widgets.dart';
import 'checkout_screen.dart';

class ViewCartScreen extends StatelessWidget {
  const ViewCartScreen({super.key});

  void clearCart(BuildContext context) async {
    if (await confirm(context, 'Remove everything from the cart?', 'Clear')) {
      CartManager.instance.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartManager.instance;

    // Draws the screen again every time the cart changes
    return ListenableBuilder(
      listenable: cart,
      builder: (context, child) => AppPage(
        title: 'Your Cart',
        children: [
          if (cart.items.isEmpty)
            const Text('Your cart is empty', textAlign: TextAlign.center),
          for (final item in cart.items) buildItem(item),
          const SizedBox(height: 8),
          InfoRow('Total', money(cart.total), bold: true),
          const SizedBox(height: 16),
          AppButton(
            text: 'Add More Items',
            color: brownn,
            onPressed: () => Navigator.pop(context),
          ),
          if (cart.items.isNotEmpty) ...[
            const SizedBox(height: 8),
            AppButton(
              text: 'Clear All',
              color: brownn,
              onPressed: () => clearCart(context),
            ),
            const SizedBox(height: 8),
            AppButton(
              text: 'Checkout',
              onPressed: () => openScreen(context, const CheckoutScreen()),
            ),
          ],
        ],
      ),
    );
  }

  Widget buildItem(CartItem item) {
    final cart = CartManager.instance;
    return InfoCard(
      child: Row(
        children: [
          ItemImage(item.image, width: 70, height: 70),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (item.extras.isNotEmpty) Text('Extras: ${item.extras}'),
                Text(money(item.subtotal)),
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Less ${item.name}',
                      icon: const Icon(Icons.remove_circle, color: brownn),
                      onPressed: () =>
                          cart.setQuantity(item, item.quantity - 1),
                    ),
                    Text('${item.quantity}'),
                    IconButton(
                      tooltip: 'More ${item.name}',
                      icon: const Icon(Icons.add_circle, color: brownn),
                      onPressed: () =>
                          cart.setQuantity(item, item.quantity + 1),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove ${item.name}',
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => cart.remove(item),
          ),
        ],
      ),
    );
  }
}
