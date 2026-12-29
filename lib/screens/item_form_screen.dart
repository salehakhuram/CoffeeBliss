import 'package:material_ui/material_ui.dart';

import '../input_checks.dart';
import '../models/menu_item.dart';
import '../repositories/menu_repository.dart';
import '../services/default_menu.dart';
import '../services/error_messages.dart';
import '../services/photo_picker.dart';
import '../widgets/common_widgets.dart';

// Adds a new item, or edits an old one if an item is given
class ItemFormScreen extends StatefulWidget {
  final MenuItem? item;
  final List<String> categories;

  const ItemFormScreen({super.key, this.item, required this.categories});

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final descriptionController = TextEditingController();
  final newCategoryController = TextEditingController();
  late String category = widget.categories.first;
  String image = defaultImage;
  bool isBusy = false;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    if (item != null) {
      nameController.text = item.name;
      priceController.text = item.price.toStringAsFixed(0);
      descriptionController.text = item.description;
      category = item.category;
      image = item.image;
    }
  }

  void pickImage() async {
    String? photo = await pickPhoto(maxSize: 400);
    if (photo != null && mounted) setState(() => image = photo);
  }

  void save() async {
    String name = nameController.text.trim();
    String newCategory = newCategoryController.text.trim();

    if (name.isEmpty) {
      showToast('Please enter the name');
      return;
    }
    String? problem = checkPrice(priceController.text);
    if (problem != null) {
      showToast(problem);
      return;
    }
    double price = readPrice(priceController.text)!.toDouble();

    setState(() => isBusy = true);
    bool done = await tryOnline(
      () => MenuRepository().save(
        MenuItem(
          id: widget.item?.id,
          category: newCategory.isEmpty ? category : newCategory,
          name: name,
          price: price,
          description: descriptionController.text.trim(),
          image: image,
        ),
        oldName: widget.item?.name,
      ),
    );
    if (!mounted) return;
    setState(() => isBusy = false);
    if (done) {
      showToast('$name saved');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: widget.item == null ? 'Add New Item' : 'Edit Item',
      children: [
        ItemImage(image, height: 160),
        const SizedBox(height: 8),
        AppButton(text: 'Pick Image', onPressed: pickImage),
        const SizedBox(height: 16),
        const Text('Category'),
        DropdownButton<String>(
          value: category,
          isExpanded: true,
          items: [
            for (final name in widget.categories)
              DropdownMenuItem(value: name, child: Text(name)),
          ],
          onChanged: (value) => setState(() => category = value!),
        ),
        const SizedBox(height: 16),
        LabeledField(
          label: 'Or a New Category',
          hint: 'Leave empty to use the one above',
          controller: newCategoryController,
          maxLength: 25,
        ),
        LabeledField(
          label: 'Item Name',
          hint: 'Enter item name',
          controller: nameController,
          maxLength: 40,
        ),
        LabeledField(
          label: 'Price (Rs)',
          hint: 'e.g. 450',
          controller: priceController,
          check: checkPrice,
          keyboardType: TextInputType.number,
        ),
        LabeledField(
          label: 'Description',
          hint: 'Enter description',
          controller: descriptionController,
          maxLength: 300,
        ),
        AppButton(
          text: isBusy ? 'Please wait...' : 'Save Item',
          onPressed: isBusy ? null : save,
        ),
      ],
    );
  }
}
