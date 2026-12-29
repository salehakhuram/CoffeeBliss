import '../models/combo_deal.dart';
import '../models/menu_item.dart';

const List<String> menuCategories = [
  '☕ Coffee',
  '🍫 Hot Chocolate',
  '🍰 Sweets',
];

// Used when an item has no picture
const String defaultImage = 'assets/images/coffee_cup.png';

// The menu that is saved in the database the first time the app opens.
const List<MenuItem> defaultMenu = [
  MenuItem(
    category: '☕ Coffee',
    name: 'Espresso',
    price: 350,
    description: 'Strong and bold shot of coffee made by forcing hot water through finely-ground coffee beans.',
    image: 'assets/images/espresso.jpeg',
  ),
  MenuItem(
    category: '☕ Coffee',
    name: 'Americano',
    price: 400,
    description: 'Espresso diluted with hot water, giving it a similar strength to drip coffee but with a different flavor.',
    image: 'assets/images/americano.jpeg',
  ),
  MenuItem(
    category: '☕ Coffee',
    name: 'Latte',
    price: 450,
    description:
        'Creamy espresso with steamed milk and foam. Smooth and mellow.',
    image: 'assets/images/latte.jpeg',
  ),
  MenuItem(
    category: '☕ Coffee',
    name: 'Cappuccino',
    price: 475,
    description: 'Espresso topped with equal parts of steamed milk and frothy foam. Rich and balanced.',
    image: 'assets/images/cappuccino.jpeg',
  ),
  MenuItem(
    category: '☕ Coffee',
    name: 'Mocha',
    price: 500,
    description: 'Espresso with steamed milk and chocolate syrup. Topped with whipped cream.',
    image: 'assets/images/mocha.jpeg',
  ),
  MenuItem(
    category: '☕ Coffee',
    name: 'Macchiato',
    price: 480,
    description:
        'Espresso stained with a dollop of foamed milk. Intense yet smooth.',
    image: 'assets/images/macchiato.jpeg',
  ),
  MenuItem(
    category: '☕ Coffee',
    name: 'Flat White',
    price: 460,
    description: 'Espresso with microfoam milk. Velvety texture and strong coffee flavor.',
    image: 'assets/images/flat_white.jpeg',
  ),
  MenuItem(
    category: '☕ Coffee',
    name: 'Irish Coffee',
    price: 600,
    description:
        'Coffee with Irish whiskey, sugar, and cream. Warm and spirited.',
    image: 'assets/images/irish_coffee.jpeg',
  ),
  MenuItem(
    category: '☕ Coffee',
    name: 'Iced Coffee',
    price: 420,
    description:
        'Chilled brewed coffee served over ice. Refreshing and energizing.',
    image: 'assets/images/iced_coffee.jpeg',
  ),
  MenuItem(
    category: '☕ Coffee',
    name: 'Affogato',
    price: 550,
    description:
        'A scoop of vanilla ice cream drowned in a shot of hot espresso.',
    image: 'assets/images/affogato.jpeg',
  ),
  MenuItem(
    category: '🍫 Hot Chocolate',
    name: 'Classic Hot Chocolate',
    price: 400,
    description: 'Smooth and rich cocoa blended with warm milk and topped with whipped cream.',
    image: 'assets/images/hot_chocolate_classic.jpeg',
  ),
  MenuItem(
    category: '🍫 Hot Chocolate',
    name: 'Dark Hot Chocolate',
    price: 450,
    description:
        'Intense and slightly bitter chocolate made with premium dark cocoa.',
    image: 'assets/images/hot_chocolate_dark.jpeg',
  ),
  MenuItem(
    category: '🍫 Hot Chocolate',
    name: 'Hazelnut Hot Chocolate',
    price: 500,
    description: 'Creamy hot chocolate infused with nutty hazelnut syrup.',
    image: 'assets/images/hot_chocolate_hazelnut.jpeg',
  ),
  MenuItem(
    category: '🍫 Hot Chocolate',
    name: 'Mint Hot Chocolate',
    price: 485,
    description:
        'Silky chocolate blended with cool mint for a refreshing twist.',
    image: 'assets/images/hot_chocolate_mint.jpeg',
  ),
  MenuItem(
    category: '🍰 Sweets',
    name: 'Chocolate Donut',
    price: 300,
    description: 'Soft donut topped with rich chocolate glaze and sprinkles.',
    image: 'assets/images/donut_chocolate.jpeg',
  ),
  MenuItem(
    category: '🍰 Sweets',
    name: 'Strawberry Donut',
    price: 325,
    description: 'Fluffy donut with a strawberry glaze and fruity aroma.',
    image: 'assets/images/donut_strawberry.jpeg',
  ),
  MenuItem(
    category: '🍰 Sweets',
    name: 'Vanilla Cupcake',
    price: 300,
    description: 'Moist vanilla cupcake topped with creamy vanilla frosting.',
    image: 'assets/images/cupcake_vanilla.jpeg',
  ),
  MenuItem(
    category: '🍰 Sweets',
    name: 'Chocolate Muffin',
    price: 325,
    description: 'Soft chocolate muffin with chunks of melted dark chocolate.',
    image: 'assets/images/muffin_chocolate.jpeg',
  ),
  MenuItem(
    category: '🍰 Sweets',
    name: 'Cheesecake Slice',
    price: 400,
    description: 'Rich and smooth cheesecake on a graham cracker crust.',
    image: 'assets/images/cheesecake.jpeg',
  ),
  MenuItem(
    category: '🍰 Sweets',
    name: 'Red Velvet Slice',
    price: 400,
    description: 'Velvety red cake layered with creamy cheese frosting.',
    image: 'assets/images/red_velvet.jpeg',
  ),
];

// The combos on the Top Deals screen
const List<ComboDeal> topDeals = [
  ComboDeal(
    'Espresso Combo',
    550,
    'assets/images/espresso.jpeg',
    'assets/images/donut_chocolate.jpeg',
    'Espresso + Chocolate Donut',
  ),
  ComboDeal(
    'Latte Combo',
    600,
    'assets/images/latte.jpeg',
    'assets/images/cupcake_vanilla.jpeg',
    'Latte + Vanilla Cupcake',
  ),
  ComboDeal(
    'Cappuccino Combo',
    650,
    'assets/images/cappuccino.jpeg',
    'assets/images/cheesecake.jpeg',
    'Cappuccino + Cheesecake Slice',
  ),
  ComboDeal(
    'Mocha Combo',
    700,
    'assets/images/mocha.jpeg',
    'assets/images/red_velvet.jpeg',
    'Mocha + Red Velvet Slice',
  ),
  ComboDeal(
    'Iced Coffee Combo',
    580,
    'assets/images/iced_coffee.jpeg',
    'assets/images/donut_strawberry.jpeg',
    'Iced Coffee + Strawberry Donut',
  ),
];
