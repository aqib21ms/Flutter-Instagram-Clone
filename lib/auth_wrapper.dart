
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import 'package:instagram/screens/login_screen.dart';
import 'package:instagram/responsive/responsive_layout_screen.dart';
import 'package:instagram/responsive/mobile_screen_layout.dart';
import 'package:instagram/responsive/web_screen_layout.dart';
import 'package:instagram/providers/user_provider.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  // Firebase authentication ka stream.
  late Stream<User?> _authStateChanges;

  // User ka data load karne ke liye Future store karenge.
  String? _loadedUid;
  Future<void>? _userFuture;

  @override
  void initState() {
    super.initState();

    // Firebase se login/logout ki updates listen kar rahe hain.
    _authStateChanges = FirebaseAuth.instance.authStateChanges();
  }

  // Firestore se current user ka data load karta hai.
  Future<void> _loadUser(String uid) {
    if (_loadedUid != uid || _userFuture == null) {
      _loadedUid = uid;

      // Existing Provider instance se user ka latest data load karna.
      _userFuture = Provider.of<UserProvider>(
        context,
        listen: false,
      ).refreshUser(uid);
    }

    return _userFuture!;
  }

  // Firestore loading fail hone par dobara data load karna.
  void _retryUserLoading(String uid) {
    setState(() {
      _loadedUid = uid;

      // Purana failed Future clear karke naya Future banana.
      _userFuture = Provider.of<UserProvider>(
        context,
        listen: false,
      ).refreshUser(uid);
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authStateChanges,
      builder: (context, snapshot) {
        // Jab Firebase login status check kar raha ho.
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Agar authentication mein error aaye.
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Text("Something went wrong"),
            ),
          );
        }

        // Agar user logout ho jaye to purani cache reset karna.
        if (snapshot.data == null) {
          _loadedUid = null;
          _userFuture = null;

          return const LoginScreen();
        }

        // Logged-in user ki UID se Firestore data load karo.
        final uid = snapshot.data!.uid;

        return FutureBuilder<void>(
          future: _loadUser(uid),
          builder: (context, userSnapshot) {
            // Jab tak user ka data load ho raha hai.
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            // Agar Firestore se data load karte waqt error aaye.
            if (userSnapshot.hasError) {
              return Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 50,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "Unable to load user data",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Please check your internet connection and try again.",
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),

                        // Failed request ko dobara execute karna.
                        ElevatedButton(
                          onPressed: () => _retryUserLoading(uid),
                          child: const Text("Retry"),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            // User data load hone ke baad responsive screen dikhao.
            return const ResponsiveLayout(
              mobileScreenlayout: MobileScreenLayout(),
              webScreenlayout: WebScreenLayout(),
            );
          },
        );
      },
    );
  }
}
