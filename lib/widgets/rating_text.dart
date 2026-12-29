import 'package:material_ui/material_ui.dart';

import '../models/item_rating.dart';

// Shows the average stars of an item, for example ★ 4.5 (12)
class RatingText extends StatelessWidget {
  final String itemName;
  final List<ItemRating> ratings; // of all the items

  const RatingText({super.key, required this.itemName, required this.ratings});

  @override
  Widget build(BuildContext context) {
    int count = 0;
    int sum = 0;
    for (final rating in ratings) {
      if (rating.itemName == itemName) {
        count++;
        sum += rating.stars;
      }
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star, color: Colors.amber, size: 18),
        const SizedBox(width: 2),
        Text(
          count == 0 ? 'New' : '${(sum / count).toStringAsFixed(1)} ($count)',
        ),
      ],
    );
  }
}
