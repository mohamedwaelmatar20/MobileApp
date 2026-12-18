import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'store.dart';
import 'product_grid.dart';

class FavoritesScreen extends StatelessWidget {
  final Basket basket;
  const FavoritesScreen(this.basket, {super.key});
  @override
  Widget build(BuildContext context) {
    // Favorites store IDs. Look up the current product names and prices.
    final favorites = <Product>[];
    for (final product in basket.items.values) {
      if (basket.saved.contains(product.id)) {
        favorites.add(product);
      }
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Wishlist', style: heading),
        gap,
        if (favorites.isEmpty)
          const Text('Tap a heart in Shop to save gear here.')
        else
          ProductGrid(basket, favorites),
      ],
    );
  }
}
