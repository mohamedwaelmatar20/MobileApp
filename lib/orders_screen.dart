import 'helpers.dart';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'app_theme.dart';
import 'store.dart';

// Show the prices saved at purchase time, even if the catalog changes.
class OrdersScreen extends StatelessWidget {
  final Shop shop;
  final String? placed;
  const OrdersScreen(this.shop, {super.key, this.placed});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Order history')),
    body: StreamBuilder<QuerySnapshot<Data>>(
      stream: shop.history,
      builder: (context, s) {
        if (s.hasError)
          return const Center(child: Text('Could not read your orders.'));
        if (!s.hasData) return const Loading();
        final docs = s.data!.docs;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (placed != null) ...[
              Text(
                'Order #${placed!.substring(0, 7)} placed',
                style: amountStyle,
              ),
              gap,
            ],
            if (docs.isEmpty) const Text('Your orders will appear here.'),
            for (final doc in docs) orderCard(context, doc),
          ],
        );
      },
    ),
  );
  Widget orderCard(BuildContext context, QueryDocumentSnapshot<Data> doc) {
    final order = doc.data();
    final time = (order['createdAt'] as Timestamp?)?.toDate();
    final date = time == null
        ? 'Pending'
        : MaterialLocalizations.of(context).formatMediumDate(time);
    return Card(
      color: panel,
      child: ExpansionTile(
        initiallyExpanded: doc.id == placed,
        title: Text('#${doc.id.substring(0, 7)} • ${order['status']}'),
        subtitle: Text('$date   /   ${money(order['total'])}'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final item in order['items'])
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text("${item['qty']} × ${item['name']}"),
              trailing: Text(money(item['price'] * item['qty'])),
            ),
          Text(
            "${order['payment']}\n${order['name']} • ${order['phone']}\n${order['address']}",
          ),
        ],
      ),
    );
  }
}
