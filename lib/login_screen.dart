import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'helpers.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController(), password = TextEditingController();
  bool busy = false, hidden = true;
  String? error;
  @override
  // Release the controllers when the screen closes.
  void dispose() {
    email.dispose();
    password.dispose();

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
      await auth.signInWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text,
      );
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
                  Text('Welcome back', style: heading),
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
                  if (error != null) ...[
                    Text(
                      error!,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                    gap,
                  ],
                  FilledButton(
                    onPressed: busy ? null : submit,
                    child: Text(busy ? 'Please wait…' : 'Sign in'),
                  ),
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => openPage(context, const SignupScreen()),
                    child: const Text('New here? Create an account'),
                  ),
                  TextButton(
                    onPressed: busy
                        ? null
                        : () {
                            if (emailError(email.text) != null) {
                              notify(context, 'Type your email first.');
                              return;
                            }
                            attempt(
                              context,
                              () =>
                                  FirebaseAuth.instance.sendPasswordResetEmail(
                                    email: email.text.trim(),
                                  ),
                              'Check your inbox for reset instructions.',
                            );
                          },
                    child: const Text('Forgot password?'),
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
