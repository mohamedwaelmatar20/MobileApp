import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'helpers.dart';
import 'store.dart';

// Align shows exactly one cell of the 3 × 3 product sheet.
class GearImage extends StatelessWidget {
  final Product product;
  const GearImage(this.product, {super.key});
  @override
  Widget build(BuildContext context) => Semantics(
    label: product.name,
    child: Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: FittedBox(
            fit: BoxFit.contain,
            child: ClipRect(
              child: Align(
                widthFactor: 1 / 3,
                heightFactor: 1 / 3,
                alignment: Alignment(
                  (product.image % 3) - 1.0,
                  (product.image ~/ 3) - 1.0,
                ),
                child: Image.asset(
                  'assets/gear.png',
                  width: 1254,
                  height: 1254,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class Heart extends StatelessWidget {
  final Product product;
  final Basket basket;
  const Heart(this.product, this.basket, {super.key});
  @override
  Widget build(BuildContext context) {
    final saved = basket.saved.contains(product.id);
    return IconButton(
      tooltip: saved ? 'Remove from wishlist' : 'Save to wishlist',
      onPressed: () =>
          attempt(context, () => basket.shop.favorite(product.id, saved)),
      icon: Icon(
        saved ? Icons.favorite : Icons.favorite_outline,
        color: saved ? mint : Colors.white,
      ),
    );
  }
}
