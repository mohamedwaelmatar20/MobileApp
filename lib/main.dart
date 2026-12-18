import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'helpers.dart';
import 'firebase_options.dart';
import 'login_screen.dart';
import 'market.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    runApp(const GameZone());
  } catch (e) {
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Firebase setup required. See README.md.\n$e'),
            ),
          ),
        ),
      ),
    );
  }
}

class GameZone extends StatelessWidget {
  const GameZone({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'GameZone',
    debugShowCheckedModeBanner: false,
    theme: gameTheme(),
    // Firebase sends a new user value after login, registration or logout.
    home: StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, s) {
        if (s.hasError)
          return const Scaffold(
            body: Center(child: Text('Authentication unavailable')),
          );
        if (s.connectionState == ConnectionState.waiting)
          return const Scaffold(body: Loading());
        final user = s.data;
        return user == null
            ? const LoginScreen()
            : Market(key: ValueKey(user.uid), user: user);
      },
    ),
  );
}
