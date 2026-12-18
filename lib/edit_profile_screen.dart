import 'package:flutter/material.dart';

import 'helpers.dart';
import 'store.dart';
import 'delivery_fields.dart';

class EditProfileScreen extends StatefulWidget {
  final Basket basket;
  const EditProfileScreen(this.basket, {super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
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
    final ok = await attempt(
      context,
      () => basket.shop.save(
        name.text.trim(),
        phone.text.trim(),
        address.text.trim(),
      ),
      'Saved delivery details',
    );
    if (!mounted) return;
    setState(() => busy = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(title: const Text('Edit profile')),
        body: SafeArea(
          child: Form(
            key: form,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                DeliveryFields(name, phone, address),
                FilledButton(
                  onPressed: busy ? null : submit,
                  child: Text(busy ? 'Saving…' : 'Save changes'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
