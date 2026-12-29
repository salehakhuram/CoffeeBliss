import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../managers/cart_manager.dart';
import '../screens/view_cart_screen.dart';
import 'common_widgets.dart';

// Cart icon with the number of items. The number updates by itself.
class CartButton extends StatelessWidget {
  final Color color;

  const CartButton({super.key, this.color = brown});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CartManager.instance,
      builder: (context, child) {
        int count = CartManager.instance.count;
        return IconButton(
          tooltip: 'Open cart',
          icon: Badge(
            isLabelVisible: count > 0,
            label: Text('$count'),
            child: Icon(Icons.shopping_cart, color: color, size: 32),
          ),
          onPressed: () => openScreen(context, const ViewCartScreen()),
        );
      },
    );
  }
}
