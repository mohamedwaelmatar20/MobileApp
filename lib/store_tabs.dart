import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'helpers.dart';
import 'store.dart';
import 'home_screen.dart';
import 'favorites_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import 'orders_screen.dart';

class StoreTabs extends StatefulWidget {
  final Basket basket;
  const StoreTabs(this.basket, {super.key});
  @override
  State<StoreTabs> createState() => _StoreTabsState();
}

class _StoreTabsState extends State<StoreTabs> {
  // 0 = Shop, 1 = Wishlist, 2 = Cart, 3 = Profile.
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final basket = widget.basket;
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.sports_esports_rounded, color: mint, size: 32),
            SizedBox(width: 8),
            Text('Game', style: heading),
            Text(
              'Zone',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: mint,
                fontSize: 22,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Order history',
            onPressed: () => openPage(context, OrdersScreen(basket.shop)),
            icon: const Icon(Icons.receipt_long_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: tab,
          children: [
            HomeScreen(basket),
            FavoritesScreen(basket),
            CartScreen(basket, () => setState(() => tab = 0)),
            ProfileScreen(basket),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            label: 'Shop',
          ),
          const NavigationDestination(
            icon: Icon(Icons.favorite_border),
            label: 'Wishlist',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: basket.count > 0,
              label: Text('${basket.count}'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            label: 'Cart',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
