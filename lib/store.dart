import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

typedef Data = Map<String, dynamic>;

class Product {
  final String id, name, category, platform, description;
  final int price, image;
  Product(this.id, Data d)
    : name = d['name'],
      category = d['category'],
      platform = d['platform'],
      description = d['description'],
      price = d['price'],
      image = d['image'];

  bool matches(String text, String categoryFilter, int? limit) =>
      (categoryFilter == 'All' || category == categoryFilter) &&
      (limit == null || price <= limit) &&
      '$name $category $platform $description'.toLowerCase().contains(
        text.trim().toLowerCase(),
      );
}

String money(int amount) => 'EGP $amount';
// Multiply each price by its quantity, then add the line totals.
int total(Map<String, int> cart, Map<String, Product> products) {
  int sum = 0;
  for (final id in cart.keys) {
    final quantity = cart[id]!;
    final product = products[id]!;
    sum += product.price * quantity;
  }
  return sum;
}

// One Shop object handles the signed-in user's Firestore operations.
class Shop {
  final User user;
  Shop(this.user);
  final db = FirebaseFirestore.instance;
  late final profile = db.collection('users').doc(user.uid);
  late final products = db.collection('products');
  late final orders = profile.collection('orders');
  late final accountStream = profile.snapshots();
  late final catalogStream = products.orderBy('image').snapshots();
  late final history = orders
      .orderBy('createdAt', descending: true)
      .snapshots();

  // Create the profile once. Existing users keep their saved cart.
  Future<void> start() async {
    await db.runTransaction((tx) async {
      if (!(await tx.get(profile)).exists) {
        tx.set(profile, {
          'name': (user.displayName ?? user.email!.split('@').first)
              .split('')
              .take(60)
              .join(),
          'email': user.email,
          'phone': '',
          'address': '',
          'cart': <String, int>{},
          'favorites': <String>[],
        });
      }
    });
  }

  Future<void> save(String name, String phone, String address) =>
      profile.update({'name': name, 'phone': phone, 'address': address});

  Future<void> favorite(String id, bool saved) => profile.update({
    'favorites': saved
        ? FieldValue.arrayRemove([id])
        : FieldValue.arrayUnion([id]),
  });

  // Read the latest quantity before applying the + or − button.
  Future<void> change(String id, int step, {bool remove = false}) async {
    await db.runTransaction((tx) async {
      final cart = Map<String, int>.from((await tx.get(profile)).get('cart'));
      final next = (cart[id] ?? 0) + step;
      if (next > 99) throw StateError('Maximum quantity is 99.');
      if (remove || next <= 0) {
        cart.remove(id);
      } else {
        cart[id] = next;
      }
      tx.update(profile, {'cart': cart});
    });
  }

  // Re-read both the cart and prices on every retry before accepting an order.
  Future<String> checkout(
    Basket basket,
    String name,
    String phone,
    String address,
  ) async {
    final order = orders.doc();
    await db.runTransaction((tx) async {
      final cart = Map<String, int>.from((await tx.get(profile)).get('cart'));
      if (cart.isEmpty || !mapEquals(cart, basket.cart))
        throw StateError('Cart changed. Review it again.');
      final lines = <Data>[];
      for (final item in cart.entries) {
        final snapshot = await tx.get(products.doc(item.key));
        if (!snapshot.exists) throw StateError('An item is unavailable.');
        final product = Product(snapshot.id, snapshot.data()!);
        if (product.price != basket.items[product.id]?.price ||
            product.name != basket.items[product.id]?.name) {
          throw StateError('Product changed. Review your cart again.');
        }
        lines.add({
          'id': product.id,
          'name': product.name,
          'price': product.price,
          'qty': item.value,
        });
      }
      final shipping = {'name': name, 'phone': phone, 'address': address};
      // Both writes succeed together. A failed order leaves the cart intact.
      tx.set(order, {
        ...shipping,
        'items': lines,
        'total': total(cart, basket.items),
        'createdAt': FieldValue.serverTimestamp(),
        'status': 'Placed',
        'payment': 'Cash on delivery',
      });
      tx.update(profile, {...shipping, 'cart': <String, int>{}});
    });
    return order.id;
  }
}

// A snapshot of the profile and catalog shared by the four tabs.
class Basket {
  final Shop shop;
  final Data account;
  final Map<String, Product> items;
  Basket(this.shop, this.account, this.items);
  late final cart = Map<String, int>.from(account['cart']);
  late final saved = List<String>.from(account['favorites']);
  int get count {
    int result = 0;
    for (final quantity in cart.values) {
      result += quantity;
    }
    return result;
  }
}
