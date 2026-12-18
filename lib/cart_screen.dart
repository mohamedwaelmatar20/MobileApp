import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'helpers.dart';
import 'store.dart';
import 'product_widgets.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  final Basket basket;
  final VoidCallback browse;
  const CartScreen(this.basket, this.browse, {super.key});
  @override
  Widget build(BuildContext context) {
    if (basket.cart.isEmpty)
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.shopping_bag_outlined, color: purple, size: 60),
            gap,
            const Text('Your cart is empty', style: heading),
            gap,
            FilledButton(onPressed: browse, child: const Text('Explore gear')),
          ],
        ),
      );
    // A deleted product must be removed from the cart before checkout.
    final valid = basket.cart.keys.every(basket.items.containsKey);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Shopping cart', style: heading),
        gap,
        for (final entry in basket.cart.entries)
          line(context, entry.key, entry.value),
        const Divider(),
        gap,
        if (valid) ...[
          Text(
            'Total   ${money(total(basket.cart, basket.items))}',
            style: heading,
          ),
          gap,
          FilledButton(
            onPressed: () => openPage(context, CheckoutScreen(basket)),
            child: const Text('Checkout'),
          ),
        ] else
          const Text('Remove unavailable products to check out.'),
      ],
    );
  }

  Widget line(BuildContext context, String id, int qty) {
    final product = basket.items[id];
    void change(int step, {bool remove = false}) {
      attempt(context, () => basket.shop.change(id, step, remove: remove));
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: panel,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                if (product != null)
                  SizedBox.square(dimension: 68, child: GearImage(product)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product?.name ?? 'Unavailable item',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      if (product != null) Text('${money(product.price)} each'),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remove',
                  onPressed: () => change(0, remove: true),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            if (product != null)
              Row(
                children: [
                  IconButton(
                    tooltip: 'Decrease',
                    onPressed: qty == 1 ? null : () => change(-1),
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('$qty'),
                  IconButton(
                    tooltip: 'Increase',
                    onPressed: qty >= 99 ? null : () => change(1),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                  Expanded(
                    child: Text(
                      money(qty * product.price),
                      textAlign: TextAlign.end,
                      style: amountStyle,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
