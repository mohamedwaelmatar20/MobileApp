import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'helpers.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController(),
      password = TextEditingController(),
      confirm = TextEditingController();
  bool busy = false, hidden = true;
  String? error;
  @override
  // Release the controllers when the screen closes.
  void dispose() {
    email.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final auth = FirebaseAuth.instance;
      await auth.createUserWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text,
      );
      // Return to the root screen. The auth listener will display the shop.
      if (mounted) Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      String message = 'Could not continue (${e.code}). Please try again.';
      if (e.code == 'email-already-in-use') {
        message = 'This email is already registered.';
      } else if (e.code == 'weak-password') {
        message = 'Choose a stronger password.';
      } else if (e.code == 'invalid-credential' ||
          e.code == 'wrong-password' ||
          e.code == 'user-not-found') {
        message = 'Check your email and password.';
      }
      setState(() {
        error = message;
      });
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(26),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.sports_esports_rounded,
                    size: 76,
                    color: mint,
                  ),
                  const Text(
                    'GameZone',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.5,
                    ),
                  ),
                  const SizedBox(height: 36),
                  Text('Create your account', style: heading),
                  gap,
                  TextFormField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    validator: emailError,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                  ),
                  gap,
                  TextFormField(
                    controller: password,
                    obscureText: hidden,
                    validator: (v) => (v ?? '').length < 6
                        ? 'Use at least 6 characters'
                        : null,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        tooltip: 'Show or hide password',
                        onPressed: () => setState(() => hidden = !hidden),
                        icon: Icon(
                          hidden
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),
                  gap,
                  TextFormField(
                    controller: confirm,
                    obscureText: hidden,
                    validator: (v) =>
                        v != password.text ? 'Passwords do not match' : null,
                    decoration: const InputDecoration(
                      labelText: 'Confirm password',
                    ),
                  ),
                  gap,
                  if (error != null) ...[
                    Text(
                      error!,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                    gap,
                  ],
                  FilledButton(
                    onPressed: busy ? null : submit,
                    child: Text(busy ? 'Please wait…' : 'Sign up'),
                  ),
                  TextButton(
                    onPressed: busy ? null : () => Navigator.pop(context),
                    child: const Text('Already registered? Sign in'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
