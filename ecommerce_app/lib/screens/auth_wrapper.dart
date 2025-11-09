// Part 1: Imports
import 'package:ecommerce_app/screens/home_screen.dart';
import 'package:ecommerce_app/screens/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// Part 2: Widget Definition
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. We use a StreamBuilder to listen for auth changes
    return StreamBuilder<User?>(
      // 2. This is the stream from Firebase
      stream: FirebaseAuth.instance.authStateChanges(),

      // 3. The builder runs every time the auth state changes
      builder: (context, snapshot) {
        // Debug logging
        print('AuthWrapper: connectionState = ${snapshot.connectionState}');
        print('AuthWrapper: hasError = ${snapshot.hasError}');
        print('AuthWrapper: hasData = ${snapshot.hasData}');
        if (snapshot.hasError) {
          print('AuthWrapper Error: ${snapshot.error}');
        }

        // 4. If the snapshot is still loading, show a spinner with timeout
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Connecting to server...',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // 5. Handle errors (e.g., no internet connection)
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.wifi_off,
                      size: 64,
                      color: Colors.orange[700],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Connection Error',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Please check your internet connection and try again.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        // Retry by rebuilding
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => const AuthWrapper(),
                          ),
                        );
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // 6. If the snapshot has data, a user is logged in
        if (snapshot.hasData) {
          return const HomeScreen(); // Show the home screen
        }

        // 7. If the snapshot has no data, no user is logged in
        return const LoginScreen(); // Show the login screen
      },
    );
  }
}