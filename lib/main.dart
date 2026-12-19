
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'package:instagram/utils/colors.dart';
import 'package:instagram/auth_wrapper.dart';
import 'package:instagram/providers/user_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Web aur Android ke liye Firebase initialize karna.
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
    // UserProvider ko poori application ke liye available karna.
    return ChangeNotifierProvider(
      create: (_) => UserProvider(),

      child: MaterialApp(
        title: 'Instagram Clone',
        debugShowCheckedModeBanner: false,

        // App ki common dark theme aur colors define karna.
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: mobileBackgroundColor,
          primaryColor: const Color(0xFF0095F6),
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF0095F6),
            secondary: Color(0xFF0095F6),
            surface: Color(0xFF121212),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: false,
          ),
          snackBarTheme: const SnackBarThemeData(
            backgroundColor: Color(0xFF262626),
            contentTextStyle: TextStyle(
              color: Colors.white,
            ),
            behavior: SnackBarBehavior.floating,
          ),
          dividerColor: Colors.white12,
        ),

        // AuthWrapper decide karega Login ya Home screen show karni hai.
        home: const AuthWrapper(),
      ),
    );
  }
}
