import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../services/firebase_service.dart';

// Singleton pattern: there is only one cart.
// Observer pattern: screens listen to it and update when it changes.
class CartManager extends ChangeNotifier {
  CartManager._();
  static final CartManager instance = CartManager._();

  List<CartItem> items = [];
  String userId = '';
  StreamSubscription? subscription;

  // The cart is saved online at users/(user id)/cart
  CollectionReference<Map<String, dynamic>> get cart => FirebaseService
      .instance
      .db
      .collection('users')
      .doc(userId)
      .collection('cart');

  double get total {
    double sum = 0;
    for (final item in items) {
      sum += item.subtotal;
    }
    return sum;
  }

  int get count {
    int sum = 0;
    for (final item in items) {
      sum += item.quantity;
    }
    return sum;
  }

  // Listens to the cart of the user who logged in.
  void start(String newUserId) {
    stop();
    userId = newUserId;
    subscription = cart.snapshots().listen((result) {
      items = [
        for (final doc in result.docs) CartItem.fromMap(doc.data(), id: doc.id),
      ];
      notifyListeners();
    });
  }

  void stop() {
    subscription?.cancel();
    subscription = null;
    items = [];
    notifyListeners();
  }

  void add(CartItem newItem) {
    // If the same item is already in the cart, only add to its quantity
    for (final item in items) {
      if (item.name == newItem.name &&
          item.price == newItem.price &&
          item.extras == newItem.extras) {
        setQuantity(item, item.quantity + newItem.quantity);
        return;
      }
    }
    cart.add(newItem.toMap());
  }

  void setQuantity(CartItem item, int quantity) {
    if (quantity < 1) return;
    cart.doc(item.id).update({'quantity': quantity});
  }

  void remove(CartItem item) {
    cart.doc(item.id).delete();
  }

  void clear() {
    for (final item in items) {
      remove(item);
    }
  }
}
