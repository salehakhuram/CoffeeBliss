// One item in the cart. Orders use it too.
class CartItem {
  final String? id;
  final String name;
  final double price;
  int quantity;
  final String image;
  final String extras;

  CartItem({
    this.id,
    required this.name,
    required this.price,
    this.quantity = 1,
    required this.image,
    this.extras = '',
  });

  double get subtotal => price * quantity;

  factory CartItem.fromMap(Map<String, dynamic> map, {String? id}) {
    return CartItem(
      id: id,
      name: map['name'],
      price: (map['price'] as num).toDouble(),
      quantity: map['quantity'],
      image: map['image'],
      extras: map['extras'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'quantity': quantity,
      'image': image,
      'extras': extras,
    };
  }
}
