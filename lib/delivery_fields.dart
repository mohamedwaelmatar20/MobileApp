import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'helpers.dart';

// Both forms use the same validation for delivery information.
class DeliveryFields extends StatelessWidget {
  final TextEditingController name, phone, address;
  const DeliveryFields(this.name, this.phone, this.address, {super.key});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text('Delivery details', style: heading),
      gap,
      TextFormField(
        controller: name,
        maxLength: 60,
        validator: nameError,
        decoration: const InputDecoration(labelText: 'Full name'),
      ),
      gap,
      TextFormField(
        controller: phone,
        keyboardType: TextInputType.phone,
        validator: (v) => RegExp(r'^[+]?[0-9]{8,15}$').hasMatch(v!.trim())
            ? null
            : 'Enter 8–15 digits without spaces',
        decoration: const InputDecoration(labelText: 'Phone'),
      ),
      gap,
      TextFormField(
        controller: address,
        minLines: 2,
        maxLines: 4,
        maxLength: 240,
        validator: (v) =>
            v!.trim().length < 8 ? 'Include street, building and city' : null,
        decoration: const InputDecoration(labelText: 'Shipping address'),
      ),
      gap,
    ],
  );
}
