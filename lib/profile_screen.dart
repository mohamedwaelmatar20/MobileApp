import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'app_theme.dart';
import 'helpers.dart';
import 'store.dart';
import 'edit_profile_screen.dart';
import 'orders_screen.dart';

class ProfileScreen extends StatelessWidget {
  final Basket basket;
  const ProfileScreen(this.basket, {super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const Text('My profile', style: heading),
      gap,
      const CircleAvatar(
        radius: 42,
        backgroundColor: panel,
        child: Icon(Icons.person, color: mint, size: 44),
      ),
      gap,
      Text(basket.account['name'], textAlign: TextAlign.center, style: heading),
      Text(basket.account['email'], textAlign: TextAlign.center),
      gap,
      ListTile(
        leading: const Icon(Icons.location_on_outlined),
        title: const Text('Delivery details'),
        subtitle: Text(
          basket.account['address'] == ''
              ? 'Add your phone and address'
              : "${basket.account['phone']}\n${basket.account['address']}",
        ),
        trailing: const Icon(Icons.edit_outlined),
        onTap: () => openPage(context, EditProfileScreen(basket)),
      ),
      ListTile(
        leading: const Icon(Icons.receipt_long_outlined),
        title: const Text('Order history'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => openPage(context, OrdersScreen(basket.shop)),
      ),
      gap,
      OutlinedButton.icon(
        onPressed: () => attempt(context, FirebaseAuth.instance.signOut),
        icon: const Icon(Icons.logout),
        label: const Text('Log out'),
      ),
    ],
  );
}
