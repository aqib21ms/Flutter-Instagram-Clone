
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'package:instagram/utils/colors.dart';
import 'package:instagram/auth_wrapper.dart';
import 'package:instagram/providers/user_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Web aur Android ke liye Firebase initialize kar rahe hain.
  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyD-RsVEuyJ8Mg4C0lQaRobMJprOspysgvc",
        appId: "1:389212361470:web:d8bcf42049f72833e6cbaf",
        messagingSenderId: "389212361470",
        projectId: "instagram-df72d",
        storageBucket: "instagram-df72d.firebasestorage.app",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // UserProvider ko poori application ke liye available kar rahe hain.
    return ChangeNotifierProvider(
      create: (_) => UserProvider(),

      // MaterialApp ab UserProvider ko access kar sakti hai.
      child: MaterialApp(
        title: 'Instagram Clone',

        // App ki dark theme aur background color.
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: mobileBackgroundColor,
        ),

        // AuthWrapper decide karega user ko Login ya Home screen dikhani hai.
        home: const AuthWrapper(),
      ),
    );
  }
}
