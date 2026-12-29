import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../models/item_rating.dart';
import '../models/menu_item.dart';
import '../repositories/menu_repository.dart';
import '../repositories/rating_repository.dart';
import '../screens/item_detail_screen.dart';
import 'category_chips.dart';
import 'common_widgets.dart';
import 'rating_text.dart';

// The full menu, with a search box and buttons for the categories
class MenuList extends StatefulWidget {
  const MenuList({super.key});

  @override
  State<MenuList> createState() => _MenuListState();
}

class _MenuListState extends State<MenuList> {
  final itemStream = MenuRepository().watchCustomerMenu();
  final ratingStream = RatingRepository().watchRatings();
  String searchText = '';
  String category = 'All';

  List<MenuItem> getShownItems(List<MenuItem> items) {
    final shown = getShownCategory(category, items);
    return [
      for (final item in items)
        if ((shown == 'All' || item.category == shown) &&
            item.name.toLowerCase().contains(searchText))
          item,
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          decoration: InputDecoration(
            hintText: 'Search the menu',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: (text) {
            setState(() => searchText = text.trim().toLowerCase());
          },
        ),
        const SizedBox(height: 10),
        LiveData(
          stream: itemStream,
          builder: (allItems) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CategoryChips(
                items: allItems,
                selected: getShownCategory(category, allItems),
                onSelected: (name) => setState(() => category = name),
              ),
              const SizedBox(height: 10),
              buildGrid(getShownItems(allItems)),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildGrid(List<MenuItem> items) {
    if (items.isEmpty) {
      return const Text('Nothing found', textAlign: TextAlign.center);
    }
    // The menu is shown even if the ratings do not load
    return StreamBuilder(
      stream: ratingStream,
      builder: (context, snapshot) => GridView.count(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.85,
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (final item in items) buildItem(item, snapshot.data ?? []),
        ],
      ),
    );
  }

  Widget buildItem(MenuItem item, List<ItemRating> ratings) {
    return Card(
      color: Colors.white,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: () => openScreen(context, ItemDetailScreen(item: item)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: ItemImage(item.image, height: 140)),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: brown,
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          money(item.price),
                          style: const TextStyle(
                            fontSize: 15,
                            color: hintBrown,
                          ),
                        ),
                      ),
                      RatingText(itemName: item.name, ratings: ratings),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
