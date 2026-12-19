
import 'package:flutter/material.dart';
import 'package:instagram/screens/feed_screen.dart';

class WebScreenLayout extends StatelessWidget {
  const WebScreenLayout({super.key});

  @override
  Widget build(BuildContext context) {
    // Web layout mein bhi actual Instagram Feed display karna.
    // Is se placeholder text ki jagah application ka real content show hoga.
    return const FeedScreen();
  }
}
