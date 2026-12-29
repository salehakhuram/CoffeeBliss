import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../managers/cart_manager.dart';
import '../models/cart_item.dart';
import '../models/combo_deal.dart';
import '../models/coupon.dart';
import '../repositories/coupon_repository.dart';
import '../services/default_menu.dart';
import '../widgets/cart_button.dart';
import '../widgets/common_widgets.dart';

class TopDealsScreen extends StatefulWidget {
  const TopDealsScreen({super.key});

  @override
  State<TopDealsScreen> createState() => _TopDealsScreenState();
}

class _TopDealsScreenState extends State<TopDealsScreen> {
  final couponStream = CouponRepository().watchCoupons();

  void addToCart(ComboDeal combo) {
    CartManager.instance.add(
      CartItem(name: combo.name, price: combo.price, image: combo.image1),
    );
    showToast('${combo.name} added to cart');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                BackRow(onTap: () => Navigator.pop(context)),
                const CartButton(),
              ],
            ),
            LiveData(
              stream: couponStream,
              builder: (coupons) => Column(
                children: [for (final coupon in coupons) buildCoupon(coupon)],
              ),
            ),
            for (ComboDeal combo in topDeals) buildDeal(combo),
          ],
        ),
      ),
    );
  }

  // Tells the customer about a coupon, which is used at checkout
  Widget buildCoupon(Coupon coupon) {
    return InfoCard(
      child: Row(
        children: [
          const Icon(Icons.local_offer, color: brown, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${coupon.percent}% off with ${coupon.code}',
                  style: const TextStyle(
                    fontSize: 18,
                    color: brown,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'For one order of ${money(coupon.minimum)} or more. '
                  'Write the code at checkout.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildDeal(ComboDeal combo) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(combo.image1, width: 75, height: 75),
              const SizedBox(width: 6),
              Image.asset(combo.image2, width: 75, height: 75),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      combo.name,
                      style: const TextStyle(fontSize: 18, color: brown),
                    ),
                    Text(
                      combo.description,
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      money(combo.price),
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          AppButton(text: 'Add to Cart', onPressed: () => addToCart(combo)),
        ],
      ),
    );
  }
}
