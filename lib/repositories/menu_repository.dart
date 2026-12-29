import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/menu_item.dart';
import '../services/default_menu.dart';
import '../services/firebase_service.dart';

class MenuRepository {
  final db = FirebaseService.instance.db;
  final menu = FirebaseService.instance.db.collection('menu');

  // {'extras': 100, 'items': {'Latte': 450, ...}}
  final prices = FirebaseService.instance.db.doc('settings/prices');

  // Observer pattern: the screen updates by itself when the menu changes.
  Stream<List<MenuItem>> watchItems() {
    return menu.snapshots().map((result) {
      final items = [
        for (final doc in result.docs) MenuItem.fromMap(doc.id, doc.data()),
      ];
      items.sort((a, b) => a.name.compareTo(b.name));
      return items;
    });
  }

  // Customers see the starting menu until an admin has put a menu online.
  Stream<List<MenuItem>> watchCustomerMenu() {
    return watchItems().map((items) => items.isEmpty ? defaultMenu : items);
  }

  // Adds a new item, or updates it if it already has an id.
  // The price is also saved in the price list that orders are checked with.
  Future<void> save(MenuItem item, {String? oldName}) async {
    final sameName = await menu.where('name', isEqualTo: item.name).get();
    if (sameName.docs.any((doc) => doc.id != item.id) ||
        topDeals.any((deal) => deal.name == item.name)) {
      throw 'There is already an item with this name';
    }

    final batch = db.batch();
    batch.set(menu.doc(item.id), item.toMap());
    batch.set(prices, {
      'items': {
        if (oldName != null && oldName != item.name)
          oldName: FieldValue.delete(),
        item.name: item.price,
      },
    }, SetOptions(merge: true));
    await batch.commit();
  }

  Future<void> delete(MenuItem item) {
    final batch = db.batch();
    batch.delete(menu.doc(item.id));
    batch.set(prices, {
      'items': {item.name: FieldValue.delete()},
    }, SetOptions(merge: true));
    return batch.commit();
  }

  // Runs when an admin logs in. Puts the starting menu online if there is no
  // menu, and makes the price list if there is none yet.
  // Old prices that are too low or too high are also corrected.
  Future<void> prepareMenu() async {
    final oldMenu = await menu.get();
    await db.runTransaction((transaction) async {
      final savedPrices = await transaction.get(prices);
      final isNew = !savedPrices.exists || oldMenu.docs.isEmpty;
      bool isChanged = isNew;

      final priceList = <String, dynamic>{
        if (isNew)
          for (final deal in topDeals) deal.name: deal.price
        else
          ...savedPrices['items'],
      };
      if (oldMenu.docs.isEmpty) {
        for (final item in defaultMenu) {
          transaction.set(menu.doc(), item.toMap());
          priceList[item.name] = item.price;
        }
      }
      for (final doc in oldMenu.docs) {
        final oldPrice = (doc['price'] as num).toDouble();
        final price = fixPrice(oldPrice);
        if (price != oldPrice) {
          transaction.update(doc.reference, {'price': price});
          isChanged = true;
        }
        if (isNew || price != oldPrice) priceList[doc['name']] = price;
      }
      if (!isChanged) return;
      transaction.set(prices, {
        'extras': MenuItem.extrasPrice,
        'items': priceList,
      });
    });
  }
}
