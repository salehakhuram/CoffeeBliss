import '../input_checks.dart';
import 'order_data.dart';

// Old menus have prices in dollars (like 4.5). This makes them rupees, and
// keeps every price between minPrice and maxPrice.
double fixPrice(num price) {
  if (price < 50) price *= dollarRate;
  return price.round().clamp(minPrice, maxPrice).toDouble();
}

class MenuItem {
  static const double extrasPrice = 100; // added if the customer wants extras

  final String? id; // null until the item is saved
  final String category;
  final String name;
  final double price;
  final String description;
  final String image;

  const MenuItem({
    this.id,
    required this.category,
    required this.name,
    required this.price,
    required this.description,
    required this.image,
  });

  factory MenuItem.fromMap(String id, Map<String, dynamic> map) {
    return MenuItem(
      id: id,
      category: map['category'],
      name: map['name'],
      price: fixPrice(map['price']),
      description: map['description'],
      image: map['image'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'category': category,
      'name': name,
      'price': price,
      'description': description,
      'image': image,
    };
  }
}
