import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'helpers.dart';
import 'store.dart';
import 'product_widgets.dart';
import 'product_details_screen.dart';

// Shop and Wishlist display the same card for each product.
class ProductGrid extends StatelessWidget {
  final Basket basket;
  final List<Product> list;
  const ProductGrid(this.basket, this.list, {super.key});
  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 245 * scale.clamp(1.0, 2.0),
        mainAxisExtent: 150 + 112 * scale,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemCount: list.length,
      itemBuilder: (context, i) {
        final product = list[i];
        return Material(
          color: panel,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () =>
                openPage(context, ProductDetailsScreen(basket.shop, product)),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        GearImage(product),
                        Align(
                          alignment: Alignment.topRight,
                          child: Heart(product, basket),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.category,
                    style: const TextStyle(fontSize: 12, color: purple),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(money(product.price), style: amountStyle),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Add to cart',
                        icon: const Icon(Icons.add_circle, color: mint),
                        onPressed: () => attempt(
                          context,
                          () => basket.shop.change(product.id, 1),
                          'Added ${product.name}',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
