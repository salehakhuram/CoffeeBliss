import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../managers/cart_manager.dart';
import '../managers/session_manager.dart';
import '../models/cart_item.dart';
import '../models/item_rating.dart';
import '../models/menu_item.dart';
import '../repositories/rating_repository.dart';
import '../services/error_messages.dart';
import '../widgets/common_widgets.dart';
import '../widgets/rating_text.dart';
import 'view_cart_screen.dart';

class ItemDetailScreen extends StatefulWidget {
  final MenuItem item;

  const ItemDetailScreen({super.key, required this.item});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  final String userId = SessionManager.instance.user!.id;
  final ratingStream = RatingRepository().watchRatings();
  String extras = '';

  // Extras add Rs 100 to the price
  double get price {
    return extras.isEmpty
        ? widget.item.price
        : widget.item.price + MenuItem.extrasPrice;
  }

  void addToCart() {
    CartManager.instance.add(
      CartItem(
        name: widget.item.name,
        price: price,
        image: widget.item.image,
        extras: extras,
      ),
    );
    showToast('${widget.item.name} added to cart');
    replaceScreen(context, const ViewCartScreen());
  }

  void rate(int stars) async {
    if (await tryOnline(
      () => RatingRepository().rate(userId, widget.item.name, stars),
    )) {
      showToast('Thank you for your rating');
    }
  }

  // The average of all customers, and the stars of this customer
  Widget buildRating(List<ItemRating> ratings) {
    int myStars = 0;
    for (final rating in ratings) {
      if (rating.userId == userId && rating.itemName == widget.item.name) {
        myStars = rating.stars;
      }
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        RatingText(itemName: widget.item.name, ratings: ratings),
        StarRow(rating: myStars, size: 32, onChanged: rate),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: widget.item.name,
      children: [
        ItemImage(widget.item.image, height: 200),
        const SizedBox(height: 12),
        StreamBuilder(
          stream: ratingStream,
          builder: (context, snapshot) => buildRating(snapshot.data ?? []),
        ),
        const SizedBox(height: 12),
        Text(widget.item.description, style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 20),
        Text(
          'Extras (adds ${money(MenuItem.extrasPrice)})',
          style: const TextStyle(color: headingBrown, fontSize: 16),
        ),
        const SizedBox(height: 6),
        TextField(
          maxLines: 3,
          maxLength: 100,
          decoration: const InputDecoration(
            hintText: 'For example: extra shot, caramel',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(),
          ),
          onChanged: (text) => setState(() => extras = text.trim()),
        ),
        const SizedBox(height: 12),
        InfoRow('Price', money(price), bold: true),
        const SizedBox(height: 12),
        AppButton(text: 'Add to Cart', onPressed: addToCart),
      ],
    );
  }
}
