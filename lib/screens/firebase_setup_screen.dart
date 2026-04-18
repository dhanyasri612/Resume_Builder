import 'package:flutter/material.dart';

class FirebaseSetupScreen extends StatelessWidget {
  const FirebaseSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Firebase Setup Required')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Firebase Auth scaffold is ready, but Firebase is not configured yet.',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 12),
                Text(
                  'Run `flutterfire configure` and replace lib/firebase_options.dart with the generated file.',
                ),
                SizedBox(height: 8),
                Text(
                  'Then enable Email/Password and Google sign-in in the Firebase Console.',
                ),
                SizedBox(height: 8),
                Text(
                  'After that, the app will use Firebase Auth for login, signup, and logout.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
