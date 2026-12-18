import 'package:flutter/material.dart';

import 'helpers.dart';
import 'store.dart';
import 'delivery_fields.dart';
import 'app_theme.dart';
import 'orders_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final Basket basket;
  const CheckoutScreen(this.basket, {super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final form = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.basket.account['name']);
  late final phone = TextEditingController(
    text: widget.basket.account['phone'],
  );
  late final address = TextEditingController(
    text: widget.basket.account['address'],
  );
  bool busy = false;
  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    address.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() => busy = true);
    final basket = widget.basket;
    // Keep the button disabled until Firebase replies.
    String? orderId;
    final ok = await attempt(context, () async {
      orderId = await basket.shop.checkout(
        basket,
        name.text.trim(),
        phone.text.trim(),
        address.text.trim(),
      );
    });
    if (!mounted) return;
    setState(() => busy = false);
    if (!ok) return;
    // Replace checkout so Back cannot submit the same review again.
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (_) => OrdersScreen(basket.shop, placed: orderId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final basket = widget.basket;
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: SafeArea(
          child: Form(
            key: form,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                DeliveryFields(name, phone, address),
                const Text('Review order', style: heading),
                gap,
                for (final e in basket.cart.entries)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('${e.value} × ${basket.items[e.key]!.name}'),
                    trailing: Text(money(e.value * basket.items[e.key]!.price)),
                  ),
                const Divider(),
                Text(
                  'Total   ${money(total(basket.cart, basket.items))}',
                  style: amountStyle,
                ),
                gap,
                const Text('Cash on delivery • Free shipping'),
                gap,
                FilledButton(
                  onPressed: busy ? null : submit,
                  child: Text(busy ? 'Saving…' : 'Place order'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
