import 'package:coffeeshopp_/managers/cart_manager.dart';
import 'package:coffeeshopp_/models/shop_details.dart';
import 'package:coffeeshopp_/repositories/menu_repository.dart';
import 'package:coffeeshopp_/repositories/shop_repository.dart';
import 'package:coffeeshopp_/screens/bank_transfer_screen.dart';
import 'package:coffeeshopp_/screens/profile_screen.dart';
import 'package:coffeeshopp_/services/firebase_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

void main() {
  setUp(useFakeFirebase);

  testWidgets('customer signs up', (tester) async {
    await openApp(tester);
    await tapText(tester, 'Open');
    await tapText(tester, 'Customer');
    await tapText(tester, "Don't have an account? Sign Up");
    await write(tester, 'Full Name', 'Sara');
    await write(tester, 'Enter Email', 'sara@example.com');
    await write(tester, 'Enter Password', 'Coffee123');
    await write(tester, 'Confirm Password', 'Coffee123');
    expect(find.textContaining('1 special character'), findsOneWidget);
    await tapText(tester, 'Sign Up');
    expect((await db.collection('users').get()).docs, isEmpty);
    await write(tester, 'Enter Password', 'Coffee@123');
    await write(tester, 'Confirm Password', 'Coffee@123');

    // The eye shows only its own password
    List<bool> hidden() => tester
        .widgetList<TextField>(find.byType(TextField))
        .map((box) => box.obscureText)
        .toList();
    expect(hidden(), [false, false, true, true]);
    await tester.tap(find.byTooltip('Show password').first);
    await tester.pumpAndSettle();
    expect(hidden(), [false, false, false, true]);
    await tester.tap(find.byTooltip('Hide password'));
    await tester.pumpAndSettle();
    expect(hidden(), [false, false, true, true]);

    await tapText(tester, 'Sign Up');
    // The app opens only after a login
    expect(find.text('Hello, Sara'), findsNothing);
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(FirebaseService.instance.auth.currentUser, null);
    await write(tester, 'Enter Email', 'sara@example.com');
    await write(tester, 'Enter Password', 'Coffee@123');
    await tapText(tester, 'Login');
    expect(find.text('Hello, Sara'), findsOneWidget);
    final users = await db.collection('users').get();
    expect(users.docs.single['role'], 'customer');
    expect(users.docs.single.data().toString().contains('Coffee@123'), false);
    await finishToasts(tester);
  });

  testWidgets('login checks the email', (tester) async {
    await openApp(tester);
    await tapText(tester, 'Open');
    await tapText(tester, 'Customer');
    await write(tester, 'Enter Email', 'sara@gmail');
    expect(find.textContaining('Enter a valid email'), findsOneWidget);
    await write(tester, 'Enter Email', 'sara@gmail.com');
    expect(find.textContaining('Enter a valid email'), findsNothing);
    await tapText(tester, 'Login');
    expect(find.text('Please enter the password'), findsOneWidget);
  });

  testWidgets('profile refuses a wrong phone and a weak password', (
    tester,
  ) async {
    await logInAs('customer');
    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
    await write(tester, 'Phone', '123');
    expect(find.textContaining('Enter a valid phone'), findsOneWidget);
    await tapText(tester, 'Save Profile');
    expect((await db.doc('users/u1').get())['phone'], '03001234567');
    await write(tester, 'New Password', 'coffee');
    expect(find.textContaining('Password needs'), findsOneWidget);
    await write(tester, 'New Password', 'Coffee@123');
    expect(find.textContaining('Password needs'), findsNothing);
    await write(tester, 'Confirm New Password', 'Coffee@12');
    expect(find.text('Passwords do not match'), findsOneWidget);
  });

  testWidgets('customer sees a menu before the admin adds one', (tester) async {
    await logInAs('customer');
    await openApp(tester);
    expect(find.text('Espresso'), findsOneWidget);
    await tapText(tester, '🍰 Sweets');
    expect(find.text('Espresso'), findsNothing);
    expect(find.text('Cheesecake Slice'), findsOneWidget);
  });

  testWidgets('customer sees rupees before the admin logs in', (tester) async {
    for (final item in {'Latte': 4.5, 'Donut': 2.5, 'Cake': 1500}.entries) {
      await db.collection('menu').add({
        'name': item.key,
        'price': item.value,
        'category': '☕ Coffee',
        'description': '',
        'image': 'assets/images/latte.jpeg',
      });
    }
    await logInAs('customer');
    await openApp(tester);
    expect(find.text('Rs 450'), findsOneWidget);
    expect(find.text('Rs 300'), findsOneWidget);
    expect(find.text('Rs 1,000'), findsOneWidget);
  });

  testWidgets('no bank transfer before the admin adds the account', (
    tester,
  ) async {
    await logInAs('customer');
    await tester.pumpWidget(
      const MaterialApp(home: BankTransferScreen(amount: 5)),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('not ready yet'), findsOneWidget);
    expect(find.text('I Have Paid'), findsNothing);
  });

  testWidgets('customer rates an item', (tester) async {
    await db.collection('ratings').doc('u2').set({'Latte': 5});
    await logInAs('customer');
    await openApp(tester);
    expect(find.text('5.0 (1)'), findsOneWidget);
    await tapText(tester, 'Latte');
    await tester.tap(find.byIcon(Icons.star_border).at(1)); // 2 stars
    await tester.pumpAndSettle();
    expect(find.text('3.5 (2)'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.star_border).last); // now 5 stars
    await tester.pumpAndSettle();
    expect(find.text('5.0 (2)'), findsOneWidget);
    expect((await db.collection('ratings').doc('u1').get()).data(), {
      'Latte': 5,
    });
    await finishToasts(tester);
  });

  testWidgets('customer orders and cancels', (tester) async {
    await MenuRepository().prepareMenu();
    await logInAs('customer');
    await openApp(tester);
    await tapText(tester, 'Espresso');
    await tester.enterText(find.byType(TextField), 'extra shot');
    await tester.pumpAndSettle();
    await tapText(tester, 'Add to Cart');
    await tap(tester, find.byTooltip('More Espresso'));
    expect(find.text('Rs 900'), findsWidgets);
    await tapText(tester, 'Checkout');
    await tapText(tester, 'Confirm Order');
    expect(find.text('Order Placed!'), findsOneWidget);
    expect(CartManager.instance.items, isEmpty);

    final order = (await db.collection('orders').get()).docs.single;
    expect(order['delivery'], 150);
    expect(order['total'], 1095); // 900, 45 tax and 150 delivery
    expect(order['items'].single['quantity'], 2);

    await tapText(tester, 'Track Order');
    await tapText(tester, 'Cancel Order');
    await tapText(tester, 'Yes, cancel');
    expect(find.text('This order was cancelled'), findsOneWidget);

    // The admin changes the price, and the customer orders again
    final menu = await db.collection('menu').get();
    final espresso = menu.docs.firstWhere((doc) => doc['name'] == 'Espresso');
    await espresso.reference.update({'price': 500});
    await tapText(tester, 'Order Again');
    final item = CartManager.instance.items.single;
    expect(item.quantity, 2);
    expect(item.price, 600); // 500 and 100 for the extras
    expect(item.extras, 'extra shot');
    await finishToasts(tester);
  });

  testWidgets('customer uses the coupon from Top Deals once', (tester) async {
    await MenuRepository().prepareMenu();
    await db.doc('coupons/DISCOUNT20').set({
      'id': 'DISCOUNT20-1',
      'percent': 20,
      'minimum': 2000,
    });
    await logInAs('customer');
    await db.collection('users/u1/cart').add({
      'name': 'Latte',
      'price': 450,
      'quantity': 5,
      'image': 'assets/images/latte.jpeg',
      'extras': '',
    });
    await openApp(tester);
    await tap(tester, find.byType(DrawerButton));
    await tapText(tester, 'Top Deals');
    expect(find.text('20% off with DISCOUNT20'), findsOneWidget);
    await tap(tester, find.byTooltip('Open cart'));
    await tapText(tester, 'Checkout');
    await write(tester, 'Coupon Code', 'discount20');
    await tapText(tester, 'Apply Coupon');
    expect(find.text('-Rs 473'), findsOneWidget);
    expect(find.text('Rs 150'), findsOneWidget);
    await finishToasts(tester);
    await tapText(tester, 'Confirm Order');
    final order = (await db.collection('orders').get()).docs.single;
    expect(order['discount'], 473);
    expect(order['total'], 2040); // 2250 + 113 - 473 + 150
    await tapText(tester, 'Track Order');
    expect(find.textContaining('Delivery charges'), findsOneWidget);
    expect(find.text('DISCOUNT20'), findsOneWidget);
    expect(order['coupon'], 'DISCOUNT20');
    final used = await db.doc('users/u1/usedCoupons/DISCOUNT20-1').get();
    expect(used['order'], order.id);

    // The second time it does not work
    await tapText(tester, 'Order Again');
    await tapText(tester, 'Checkout');
    await write(tester, 'Coupon Code', 'DISCOUNT20');
    await tapText(tester, 'Apply Coupon');
    expect(find.text('You have already used this coupon'), findsOneWidget);
    expect(find.text('-Rs 473'), findsNothing);
    await finishToasts(tester);

    // The admin deletes it and adds the same code again
    await db.doc('coupons/DISCOUNT20').delete();
    await db.doc('coupons/DISCOUNT20').set({
      'id': 'DISCOUNT20-2',
      'percent': 20,
      'minimum': 2000,
    });
    await tapText(tester, 'Apply Coupon');
    expect(find.text('-Rs 473'), findsOneWidget);
    await finishToasts(tester);
    await tapText(tester, 'Confirm Order');
    expect(find.text('Order Placed!'), findsOneWidget);
    expect((await db.collection('orders').get()).docs.length, 2);
    await finishToasts(tester);
  });

  testWidgets('a deleted coupon or a small order gives no discount', (
    tester,
  ) async {
    await MenuRepository().prepareMenu();
    await db.doc('coupons/BIG').set({
      'id': 'BIG-1',
      'percent': 20,
      'minimum': 2000,
    });
    await db.doc('coupons/SMALL').set({
      'id': 'SMALL-1',
      'percent': 10,
      'minimum': 0,
    });
    await logInAs('customer');
    await db.collection('users/u1/cart').add({
      'name': 'Latte',
      'price': 450,
      'quantity': 1,
      'image': 'assets/images/latte.jpeg',
      'extras': '',
    });
    await openApp(tester);
    await tap(tester, find.byTooltip('Open cart'));
    await tapText(tester, 'Checkout');
    await write(tester, 'Coupon Code', 'BIG');
    await tapText(tester, 'Apply Coupon');
    expect(find.textContaining('for orders of Rs 2,000'), findsOneWidget);
    await finishToasts(tester);
    await write(tester, 'Coupon Code', 'SMALL');
    await tapText(tester, 'Apply Coupon');
    expect(find.text('-Rs 47'), findsOneWidget);
    await finishToasts(tester);

    await db.doc('coupons/SMALL').delete();
    await tapText(tester, 'Confirm Order');
    expect(find.text('This coupon is not valid'), findsOneWidget);
    expect(find.text('-Rs 47'), findsNothing);
    expect((await db.collection('orders').get()).docs, isEmpty);
    await finishToasts(tester);
  });

  testWidgets('a wrong price in the cart is corrected', (tester) async {
    await MenuRepository().prepareMenu();
    await logInAs('customer');
    await db.collection('users/u1/cart').add({
      'name': 'Latte',
      'price': 4.5,
      'quantity': 2,
      'image': 'assets/images/latte.jpeg',
      'extras': '',
    });
    await openApp(tester);
    await tap(tester, find.byTooltip('Open cart'));
    await tapText(tester, 'Checkout');
    await tapText(tester, 'Confirm Order');
    expect(find.text('Your Cart'), findsOneWidget);
    expect((await db.collection('orders').get()).docs, isEmpty);
    expect(find.text('Rs 900'), findsWidgets);
    await finishToasts(tester);
    await tapText(tester, 'Checkout');
    await tapText(tester, 'Confirm Order');
    expect(find.text('Order Placed!'), findsOneWidget);
    await finishToasts(tester);
  });

  testWidgets('customer pays by card and rates the order', (tester) async {
    await MenuRepository().prepareMenu();
    await logInAs('customer');
    await openApp(tester);
    await tapText(tester, 'Espresso');
    await tapText(tester, 'Add to Cart');
    await tapText(tester, 'Checkout');
    await tapText(tester, 'Cash on Delivery');
    await tapText(tester, 'Card');
    await tapText(tester, 'Confirm Order');
    expect(find.textContaining('demo'), findsNothing);
    await write(tester, 'Card Number', '1234567812345678');
    await write(tester, 'Expiry Date', '12/99');
    await write(tester, 'CVV', '123');
    await tapText(tester, 'Pay Now');
    expect(find.text('Order Placed!'), findsNothing); // no bank name
    await finishToasts(tester);
    await write(tester, 'Bank Name', 'HBL');
    await tapText(tester, 'Pay Now');
    expect(find.text('This card number is not valid'), findsWidgets);
    expect(find.text('Order Placed!'), findsNothing);
    await finishToasts(tester);
    await write(tester, 'Card Number', '4242424242424242');
    await tapText(tester, 'Pay Now');
    expect(find.text('Order Placed!'), findsOneWidget);
    final order = (await db.collection('orders').get()).docs.single;
    expect(order['paymentMethod'], 'Card');
    expect(order['paymentStatus'], 'Not charged');
    expect(order['paymentReference'], 'HBL card 4242');
    expect(order.data().toString().contains('4242424242424242'), false);

    await tapText(tester, 'Back to Menu');
    await tap(tester, find.byType(DrawerButton));
    await tapText(tester, 'My Orders');
    await tapText(tester, 'Give Feedback');
    expect(find.text('Order ${order.id}'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.star_border).at(3));
    await tester.pumpAndSettle();
    await write(tester, 'How was your coffee?', 'Hot and fresh');
    await tapText(tester, 'Send Feedback');
    expect(find.text('Give Feedback'), findsNothing);
    expect(find.text('Hot and fresh'), findsOneWidget);
    final review = await db.doc('reviews/${order.id}').get();
    expect(review['rating'], 4);
    expect(review['order'], order.id);
    await finishToasts(tester);
  });

  testWidgets('customer pays by bank and sends feedback', (tester) async {
    await MenuRepository().prepareMenu();
    await ShopRepository().save(
      const ShopDetails(
        bankName: 'Test Bank',
        bankTitle: 'Coffee Bliss',
        bankNumber: '1234567',
      ),
    );
    await logInAs('customer');
    await openApp(tester);
    await tap(tester, find.byType(DrawerButton));
    await tapText(tester, 'Top Deals');
    await tester.tap(find.text('Add to Cart').first);
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Open cart'));
    await tapText(tester, 'Checkout');
    await tapText(tester, 'Cash on Delivery');
    await tapText(tester, 'Bank Transfer');
    await tapText(tester, 'Confirm Order');

    expect(find.text('1234567'), findsOneWidget);
    // It is not possible to continue without a screenshot
    await tapText(tester, 'I Have Paid');
    expect(find.text('Order Placed!'), findsNothing);
    await finishToasts(tester);
    await tester.pumpAndSettle();

    // The fake gallery gives this picture
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/image_picker'),
          (call) async => 'assets/images/logo.png',
        );
    await tester.runAsync(() async {
      await tester.tap(find.text('Add Screenshot'));
      await Future.delayed(const Duration(milliseconds: 500));
    });
    await tester.pumpAndSettle();
    expect(find.text('Change Screenshot'), findsOneWidget);
    await tapText(tester, 'I Have Paid');
    expect(find.text('Order Placed!'), findsOneWidget);
    final order = (await db.collection('orders').get()).docs.single;
    expect(order['paymentStatus'], 'Waiting for check');
    expect(order['paymentScreenshot'], isNotEmpty);

    await tapText(tester, 'Back to Menu');
    await tap(tester, find.byType(DrawerButton));
    await tapText(tester, 'Feedback');
    await tap(tester, find.byIcon(Icons.star_border));
    await write(tester, 'How was your coffee?', 'Very good');
    await tapText(tester, 'Send Feedback');
    final review = (await db.collection('reviews').get()).docs.single;
    expect(review['rating'], 5);
    await finishToasts(tester);
  });
}
