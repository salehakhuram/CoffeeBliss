import 'package:material_ui/material_ui.dart';

import '../models/menu_item.dart';
import '../services/default_menu.dart';

// The usual categories, and the new ones that the admin added
List<String> getCategories(List<MenuItem> items) {
  return {...menuCategories, for (final item in items) item.category}.toList();
}

// A category is gone when its last item is deleted. Then all items are shown.
String getShownCategory(String category, List<MenuItem> items) {
  return getCategories(items).contains(category) ? category : 'All';
}

// Buttons to choose a category. The menu and the item management use them.
class CategoryChips extends StatelessWidget {
  final List<MenuItem> items;
  final String selected;
  final ValueChanged<String> onSelected;

  const CategoryChips({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        for (final name in ['All', ...getCategories(items)])
          ChoiceChip(
            label: Text(name),
            selected: selected == name,
            showCheckmark: false,
            selectedColor: const Color(0xFFF6E3C5),
            onSelected: (_) => onSelected(name),
          ),
      ],
    );
  }
}
