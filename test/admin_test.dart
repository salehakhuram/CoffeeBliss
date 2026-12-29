import 'dart:convert';

import 'package:coffeeshopp_/widgets/shop_map.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

void main() {
  setUp(useFakeFirebase);

  Future<void> addOrder() {
    return db.collection('orders').doc('ORD1').set({
      'userId': 'u2',
      'customerName': 'Sara',
      'phone': '03001234567',
      'email': 'sara@example.com',
      'address': 'Lahore',
      'paymentMethod': 'Bank Transfer',
      'paymentStatus': 'Waiting for check',
      'paymentReference': 'TX1',
      'subtotal': 10,
      'tax': 0.5,
      'discount': 0,
      'total': 10.5,
      'status': 'Pending',
      'createdAt': DateTime.now(),
      'items': [
        {
          'name': 'Latte',
          'price': 5,
          'quantity': 2,
          'image': 'assets/images/latte.jpeg',
          'extras': '',
        },
      ],
    });
  }

  testWidgets('customer account cannot open the admin side', (tester) async {
    await logInAs('customer');
    await openApp(tester);
    await tap(tester, find.byType(DrawerButton));
    await tapText(tester, 'Logout');
    await tapText(tester, 'Log out');
    await tapText(tester, 'Open');
    await tapText(tester, 'Admin');
    await write(tester, 'Enter Email', 'test@example.com');
    await write(tester, 'Enter Password', 'Coffee123');
    await tapText(tester, 'Login');
    expect(find.textContaining('This is a customer account'), findsOneWidget);
    expect(find.text('Item Management'), findsNothing);
    await finishToasts(tester);
  });

  testWidgets('admin logs in, even if some details are missing', (
    tester,
  ) async {
    await db.collection('users').doc('u1').set({'role': 'admin'});
    await openApp(tester);
    await tapText(tester, 'Open');
    await tapText(tester, 'Admin');
    await write(tester, 'Enter Email', 'test@example.com');
    await write(tester, 'Enter Password', 'Coffee123');
    await tapText(tester, 'Login');
    expect(find.text('Item Management'), findsOneWidget);
    await finishToasts(tester);
  });

  testWidgets('admin can also use the Customer button', (tester) async {
    await db.collection('users').doc('u1').set({'role': 'admin'});
    await openApp(tester);
    await tapText(tester, 'Open');
    await tapText(tester, 'Customer');
    await write(tester, 'Enter Email', 'test@example.com');
    await write(tester, 'Enter Password', 'Coffee123');
    await tapText(tester, 'Login');
    expect(find.text('Item Management'), findsOneWidget);
    await finishToasts(tester);
  });

  testWidgets('admin edits and deletes menu items', (tester) async {
    await logInAs('admin');
    expect((await db.collection('menu').get()).docs.length, 20);
    await openApp(tester);
    await tapText(tester, 'Item Management');
    await tap(tester, find.byTooltip('Edit Latte'));
    await write(tester, 'Price (Rs)', '625');
    await tapText(tester, 'Save Item');
    expect(find.text('Rs 625'), findsOneWidget);
    Future<Map> prices() async =>
        (await db.doc('settings/prices').get())['items'];
    expect((await prices())['Latte'], 625);
    await tap(tester, find.byTooltip('Delete Latte'));
    await tapText(tester, 'Delete');
    expect((await db.collection('menu').get()).docs.length, 19);
    expect((await prices()).containsKey('Latte'), false);
    expect((await prices())['Mocha'], 500);
    await finishToasts(tester);
  });

  testWidgets('admin renames an item, but not to a used name', (tester) async {
    await logInAs('admin');
    await openApp(tester);
    await tapText(tester, 'Item Management');
    await tap(tester, find.byTooltip('Edit Latte'));
    await write(tester, 'Item Name', 'Mocha');
    await tapText(tester, 'Save Item');
    expect(find.text('Edit Item'), findsOneWidget); // not saved
    await finishToasts(tester); // the message covers the button
    await write(tester, 'Item Name', 'Big Latte');
    await tapText(tester, 'Save Item');
    final prices = (await db.doc('settings/prices').get())['items'] as Map;
    expect(prices['Big Latte'], 450);
    expect(prices['Mocha'], 500);
    expect(prices.containsKey('Latte'), false);
    await finishToasts(tester);
  });

  test('an old menu in dollars becomes rupees only once', () async {
    await db.collection('menu').doc('a').set({'name': 'Latte', 'price': 4.5});
    await logInAs('admin');
    await logInAs('admin');
    expect((await db.doc('menu/a').get())['price'], 450);
    final prices = (await db.doc('settings/prices').get())['items'];
    expect(prices['Latte'], 450);
    expect(prices['Latte Combo'], 600);
  });

  test('saved prices outside 300 to 1000 are corrected', () async {
    await db.collection('menu').doc('a').set({'name': 'Donut', 'price': 250});
    await db.collection('menu').doc('b').set({'name': 'Cake', 'price': 1500});
    await db.collection('menu').doc('c').set({'name': 'Latte', 'price': 450});
    await db.doc('settings/prices').set({
      'extras': 100,
      'items': {'Donut': 250, 'Cake': 1500, 'Latte': 450, 'Latte Combo': 600},
    });
    await logInAs('admin');
    expect((await db.doc('menu/a').get())['price'], 300);
    expect((await db.doc('menu/b').get())['price'], 1000);
    final prices = (await db.doc('settings/prices').get())['items'];
    expect(prices, {
      'Donut': 300,
      'Cake': 1000,
      'Latte': 450,
      'Latte Combo': 600,
    });
  });

  testWidgets('all items are shown after a category is gone', (tester) async {
    await logInAs('admin');
    await db.collection('menu').add({
      'name': 'Green Tea',
      'price': 400,
      'category': 'Tea',
      'description': '',
      'image': 'assets/images/latte.jpeg',
    });
    await openApp(tester);
    await tapText(tester, 'Item Management');
    await tapText(tester, 'Tea');
    expect(find.text('Latte'), findsNothing);
    await tap(tester, find.byTooltip('Delete Green Tea'));
    await tapText(tester, 'Delete');
    expect(find.text('Tea'), findsNothing);
    expect(find.text('Latte'), findsOneWidget);
    await finishToasts(tester);
  });

  testWidgets('admin adds and deletes a coupon', (tester) async {
    await logInAs('admin');
    await openApp(tester);
    await tapText(tester, 'Coupons');
    expect(find.text('No coupons yet'), findsOneWidget);
    await write(tester, 'Code', 'eid25');
    await write(tester, 'Discount (%)', '95');
    await write(tester, 'Smallest Order (Rs)', '1500');
    await tapText(tester, 'Add Coupon');
    expect((await db.collection('coupons').get()).docs, isEmpty);
    await finishToasts(tester);
    await write(tester, 'Discount (%)', '25');
    await tapText(tester, 'Add Coupon');
    final coupon = await db.doc('coupons/EID25').get();
    expect(coupon['percent'], 25);
    expect(coupon['minimum'], 1500);
    expect(coupon['id'], startsWith('EID25-'));
    expect(find.text('25% off orders of Rs 1,500 or more'), findsOneWidget);
    await finishToasts(tester);
    await tap(tester, find.byTooltip('Delete EID25'));
    await tapText(tester, 'Delete');
    expect(find.text('No coupons yet'), findsOneWidget);
    await finishToasts(tester);
  });

  testWidgets('admin adds an item in a new category', (tester) async {
    await logInAs('admin');
    await openApp(tester);
    await tapText(tester, 'Item Management');
    expect(find.text('☕ Coffee (10)'), findsOneWidget);
    await tapText(tester, 'Add Item');
    await write(tester, 'Or a New Category', 'Tea');
    await write(tester, 'Item Name', 'Green Tea');
    await write(tester, 'Price (Rs)', '300');
    await tapText(tester, 'Save Item');
    await tapText(tester, 'Tea');
    expect(find.text('Green Tea'), findsOneWidget);
    expect(find.text('Latte'), findsNothing);
    await finishToasts(tester);
  });

  testWidgets('admin edits the contact details', (tester) async {
    await logInAs('admin');
    await openApp(tester);
    await tapText(tester, 'Contact Us');
    expect(find.byType(ShopMap), findsOneWidget);
    await tapText(tester, 'Edit Details');
    await write(tester, 'Phone', '03009998887');
    await write(tester, 'Account Number / IBAN', 'PK00TEST');
    await tapText(tester, 'Save');
    expect(find.text('Edit Details'), findsOneWidget); // no bank name yet
    await finishToasts(tester);
    await write(tester, 'Bank Name', 'Test Bank');
    await write(tester, 'Account Title', 'Coffee Bliss');
    await tapText(tester, 'Save');
    expect(find.text('03009998887'), findsOneWidget);
    final saved = await db.collection('settings').doc('shop').get();
    expect(saved['bankNumber'], 'PK00TEST');
    await finishToasts(tester);
  });

  testWidgets('customer sees the map but cannot edit', (tester) async {
    await logInAs('customer');
    await openApp(tester);
    await tap(tester, find.byType(DrawerButton));
    await tapText(tester, 'Contact Us');
    expect(find.byType(ShopMap), findsOneWidget);
    expect(find.text('Edit Details'), findsNothing);
  });

  testWidgets('admin checks a payment screenshot', (tester) async {
    await logInAs('admin');
    await addOrder();
    final logo = await rootBundle.load('assets/images/logo.png');
    await db.doc('orders/ORD1').update({
      'paymentScreenshot': base64Encode(logo.buffer.asUint8List()),
    });
    await db.collection('orders').doc('ORD2').set({
      ...(await db.doc('orders/ORD1').get()).data()!,
      'paymentMethod': 'Card (demo)', // an old order
      'paymentStatus': 'Demo, not charged',
    });
    await openApp(tester);
    await tapText(tester, 'Order Management');
    expect(find.text('2 of 2 orders'), findsOneWidget);
    expect(find.text('Not charged'), findsOneWidget);
    expect(find.textContaining('Demo'), findsNothing);
    await tapText(tester, 'All');
    await tapText(tester, 'Payment to check');
    expect(find.text('ORD2'), findsNothing);
    await tapText(tester, 'ORD1');
    await tap(tester, find.byType(Image));
    expect(find.text('Payment Screenshot'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapText(tester, 'Approve Payment');
    expect((await db.doc('orders/ORD1').get())['paymentStatus'], 'Paid');
    expect(find.text('Approve Payment'), findsNothing);
    expect(find.text('Reject Payment'), findsNothing);
    await finishToasts(tester);
  });

  testWidgets('admin handles an order and sees the sales', (tester) async {
    await logInAs('admin');
    await openApp(tester);
    await tapText(tester, 'Order Management');
    expect(find.text('No orders here'), findsOneWidget);
    await addOrder(); // a new order appears without opening the page again
    await tester.pumpAndSettle();
    await tapText(tester, 'ORD1');
    await tapText(tester, 'Reject Payment');
    await tapText(tester, 'Yes, reject');
    expect(
      (await db.doc('orders/ORD1').get())['paymentStatus'],
      'Payment rejected',
    );
    await finishToasts(tester);
    await tapText(tester, 'Mark as Paid'); // the money came later
    await finishToasts(tester);
    await tester.tap(find.text('Pending').last);
    await tester.pumpAndSettle();
    await tapText(tester, 'Preparing');
    final order = await db.collection('orders').doc('ORD1').get();
    expect(order['paymentStatus'], 'Paid');
    expect(order['status'], 'Preparing');

    await tapText(tester, 'Back');
    await tapText(tester, 'Back');
    await tapText(tester, 'Sales Analytics');
    expect(find.text('2 sold'), findsOneWidget);
    expect(find.text('Rs 1,050'), findsWidgets);
    await finishToasts(tester);
  });
}
