import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

String? emailError(String? value) =>
    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value?.trim() ?? '')
    ? null
    : 'Enter a valid email';
String? nameError(String? value) =>
    (value ?? '').trim().length < 2 ? 'Enter at least two characters' : null;

class Loading extends StatelessWidget {
  const Loading({super.key});
  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

void notify(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

// Show one message for a failed database action. Return true on success.
Future<bool> attempt(
  BuildContext context,
  Future<void> Function() action, [
  String? success,
]) async {
  try {
    await action();
    if (context.mounted && success != null) notify(context, success);
    return true;
  } catch (e) {
    if (context.mounted)
      notify(
        context,
        e is StateError
            ? e.message
            : e is FirebaseException
            ? 'Firebase (${e.code}). Check your connection or account details.'
            : 'Please try again.',
      );
    return false;
  }
}

void openPage(BuildContext context, Widget page) {
  Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
}
