import 'product_widgets.dart';

import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'helpers.dart';
import 'store.dart';
import 'product_grid.dart';
import 'product_details_screen.dart';

class HomeScreen extends StatefulWidget {
  final Basket basket;

  const HomeScreen(this.basket, {super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String query = '', category = 'All';
  int sort = 0;
  int? limit;
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void clear() {
    search.clear();
    setState(() {
      query = '';
      category = 'All';
      limit = null;
      sort = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final basket = widget.basket;
    final categories = <String>['All'];
    final list = <Product>[];
    // Each change to the search box or chips calls setState and repeats this loop.
    for (final product in basket.items.values) {
      if (!categories.contains(product.category)) {
        categories.add(product.category);
      }
      if (product.matches(query, category, limit)) {
        list.add(product);
      }
    }
    if (sort == 1) {
      list.sort((first, second) => first.price.compareTo(second.price));
    }
    if (sort == -1) {
      list.sort((first, second) => second.price.compareTo(first.price));
    }
    final featured =
        basket.items['prism'] ?? (list.isEmpty ? null : list.first);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: search,
          onChanged: (v) => setState(() => query = v),
          decoration: InputDecoration(
            hintText: 'Search gear or platform',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: query.isEmpty
                ? null
                : IconButton(onPressed: clear, icon: const Icon(Icons.close)),
          ),
        ),
        gap,
        if (query.isEmpty &&
            category == 'All' &&
            limit == null &&
            sort == 0 &&
            featured != null) ...[
          InkWell(
            onTap: () =>
                openPage(context, ProductDetailsScreen(basket.shop, featured)),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                  colors: [Color(0xff493394), ink],
                  stops: [0, 0.78],
                ),
              ),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'GEAR SPOTLIGHT',
                          style: TextStyle(
                            fontSize: 11,
                            letterSpacing: 1.6,
                            color: mint,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(featured.name, style: heading),
                        Text(money(featured.price)),
                        const SizedBox(height: 12),
                        const Text(
                          'View details',
                          style: TextStyle(
                            color: mint,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(flex: 5, child: GearImage(featured)),
                ],
              ),
            ),
          ),
          gap,
        ],
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final c in categories)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    showCheckmark: false,
                    label: Text(c),
                    selected: category == c,
                    selectedColor: mint,
                    labelStyle: TextStyle(
                      color: category == c ? ink : Colors.white,
                    ),
                    onSelected: (_) => setState(() => category = c),
                  ),
                ),
            ],
          ),
        ),
        Row(
          children: [
            Expanded(child: Text('Gear (${list.length})', style: heading)),
            PopupMenuButton<int>(
              tooltip: 'Maximum price',
              icon: Icon(Icons.tune, color: limit == null ? null : mint),
              onSelected: (v) => setState(() => limit = v == 0 ? null : v),
              itemBuilder: (_) => [
                for (final value in [0, 1500, 2000, 3000])
                  PopupMenuItem(
                    value: value,
                    child: Text(
                      value == 0 ? 'Any price' : 'Up to ${money(value)}',
                    ),
                  ),
              ],
            ),
            PopupMenuButton<int>(
              tooltip: 'Sort by price',
              icon: Icon(Icons.sort, color: sort == 0 ? null : mint),
              onSelected: (v) => setState(() => sort = v),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 0, child: Text('Featured')),
                PopupMenuItem(value: 1, child: Text('Price • low to high')),
                PopupMenuItem(value: -1, child: Text('Price • high to low')),
              ],
            ),
          ],
        ),
        if (limit != null)
          Align(
            alignment: Alignment.centerLeft,
            child: InputChip(
              label: Text('Up to ${money(limit!)}'),
              onDeleted: () => setState(() => limit = null),
            ),
          ),
        gap,
        if (list.isEmpty) ...[
          Text(
            basket.items.isEmpty
                ? 'No products yet. Add products in Firestore.'
                : 'No gear matches these filters.',
          ),
          if (basket.items.isNotEmpty)
            TextButton(onPressed: clear, child: const Text('Clear filters')),
        ] else
          ProductGrid(basket, list),
      ],
    );
  }
}
