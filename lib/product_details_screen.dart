import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'app_theme.dart';
import 'helpers.dart';
import 'store.dart';
import 'product_widgets.dart';

class ProductDetailsScreen extends StatelessWidget {
  final Shop shop;
  final Product product;

  const ProductDetailsScreen(this.shop, this.product, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(product.category)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            SizedBox(height: 300, child: GearImage(product)),
            gap,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    product.name,
                    style: heading.copyWith(fontSize: 30),
                  ),
                ),
                StreamBuilder<DocumentSnapshot<Data>>(
                  stream: shop.profile.snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Icon(
                        Icons.error_outline,
                        color: Colors.redAccent,
                      );
                    }

                    if (!snapshot.hasData) {
                      return const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(),
                      );
                    }

                    final account = snapshot.data!.data();

                    if (account == null) {
                      return const SizedBox();
                    }

                    bool saved = account['favorites'].contains(product.id);

                    return IconButton(
                      tooltip: saved
                          ? 'Remove from wishlist'
                          : 'Add to wishlist',
                      icon: Icon(
                        saved ? Icons.favorite : Icons.favorite_border,
                        color: saved ? mint : Colors.white,
                        size: 32,
                      ),
                      onPressed: () {
                        attempt(
                          context,
                          () => shop.favorite(product.id, saved),
                          saved ? 'Removed from wishlist' : 'Added to wishlist',
                        );
                      },
                    );
                  },
                ),
              ],
            ),
            Text(
              money(product.price),
              style: amountStyle.copyWith(fontSize: 22),
            ),
            gap,
            Text(
              product.platform,
              style: const TextStyle(
                color: purple,
                fontWeight: FontWeight.bold,
              ),
            ),
            gap,
            Text(
              product.description,
              style: const TextStyle(height: 1.6, fontSize: 16),
            ),
            gap,
            FilledButton.icon(
              onPressed: () async {
                bool success = await attempt(
                  context,
                  () => shop.change(product.id, 1),
                  'Added ${product.name} to cart',
                );

                if (success && context.mounted) {
                  Navigator.pop(context);
                }
              },
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Add to cart'),
            ),
          ],
        ),
      ),
    );
  }
}
