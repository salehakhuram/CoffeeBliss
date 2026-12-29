import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../models/menu_item.dart';
import '../repositories/menu_repository.dart';
import '../services/error_messages.dart';
import '../widgets/category_chips.dart';
import '../widgets/common_widgets.dart';
import 'item_form_screen.dart';

class AdminItemManagementScreen extends StatefulWidget {
  const AdminItemManagementScreen({super.key});

  @override
  State<AdminItemManagementScreen> createState() =>
      _AdminItemManagementScreenState();
}

class _AdminItemManagementScreenState extends State<AdminItemManagementScreen> {
  final itemStream = MenuRepository().watchItems();
  String category = 'All';

  void deleteItem(MenuItem item) async {
    if (!await confirm(context, 'Delete ${item.name}?', 'Delete')) return;
    if (await tryOnline(() => MenuRepository().delete(item))) {
      showToast('${item.name} deleted');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Menu Management',
      children: [
        LiveData(
          stream: itemStream,
          builder: (items) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppButton(
                text: 'Add Item',
                onPressed: () => openScreen(
                  context,
                  ItemFormScreen(categories: getCategories(items)),
                ),
              ),
              const SizedBox(height: 12),
              CategoryChips(
                items: items,
                selected: getShownCategory(category, items),
                onSelected: (name) => setState(() => category = name),
              ),
              for (final name in getCategories(items))
                if (['All', name].contains(getShownCategory(category, items)))
                  ...buildCategory(name, items),
            ],
          ),
        ),
      ],
    );
  }

  // The name of the category with the number of items, and its items
  List<Widget> buildCategory(String name, List<MenuItem> allItems) {
    final items = allItems.where((item) => item.category == name).toList();
    return [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text(
          '$name (${items.length})',
          style: slantedFont.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: brown,
          ),
        ),
      ),
      for (final item in items) buildItem(item, getCategories(allItems)),
    ];
  }

  Widget buildItem(MenuItem item, List<String> categories) {
    return InfoCard(
      child: Row(
        children: [
          ItemImage(item.image, width: 60, height: 60),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(money(item.price)),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Edit ${item.name}',
            icon: const Icon(Icons.edit, color: brown),
            onPressed: () => openScreen(
              context,
              ItemFormScreen(item: item, categories: categories),
            ),
          ),
          IconButton(
            tooltip: 'Delete ${item.name}',
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => deleteItem(item),
          ),
        ],
      ),
    );
  }
}
