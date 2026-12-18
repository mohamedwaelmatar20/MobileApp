import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'helpers.dart';
import 'store.dart';
import 'store_tabs.dart';

class Market extends StatefulWidget {
  final User user;
  const Market({super.key, required this.user});
  @override
  State<Market> createState() => _MarketState();
}

class _MarketState extends State<Market> {
  late final shop = Shop(widget.user);
  late Future<void> ready = shop.start();

  Widget failure(Object error) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Could not load GameZone. Check Firestore rules and connection.\n$error',
            ),
            FilledButton(
              onPressed: () => setState(() => ready = shop.start()),
              child: const Text('Retry'),
            ),
            TextButton(
              onPressed: () => attempt(context, FirebaseAuth.instance.signOut),
              child: const Text('Log out'),
            ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: ready,
    builder: (context, startResult) {
      if (startResult.hasError) return failure(startResult.error!);
      if (startResult.connectionState != ConnectionState.done)
        return const Scaffold(body: Loading());
      // First listen to this user’s cart, favorites and contact details.
      return StreamBuilder<DocumentSnapshot<Data>>(
        stream: shop.accountStream,
        builder: (context, profileSnapshot) {
          if (profileSnapshot.hasError) return failure(profileSnapshot.error!);
          if (profileSnapshot.data?.data() == null)
            return const Scaffold(body: Loading());
          // Then combine the profile with the products shared by everyone.
          return StreamBuilder<QuerySnapshot<Data>>(
            stream: shop.catalogStream,
            builder: (context, catalogSnapshot) {
              if (catalogSnapshot.hasError)
                return failure(catalogSnapshot.error!);
              if (!catalogSnapshot.hasData)
                return const Scaffold(body: Loading());
              final products = <String, Product>{};
              for (final doc in catalogSnapshot.data!.docs) {
                try {
                  products[doc.id] = Product(doc.id, doc.data());
                } catch (_) {
                  return failure(
                    'Check the fields and types in products/${doc.id}. See README.md.',
                  );
                }
              }
              final basket = Basket(
                shop,
                profileSnapshot.data!.data()!,
                products,
              );
              return StoreTabs(basket);
            },
          );
        },
      );
    },
  );
}
