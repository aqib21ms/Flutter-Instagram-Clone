
import 'package:flutter/material.dart';
import 'package:instagram/dimensions.dart';

class ResponsiveLayout extends StatelessWidget {
  final Widget mobileScreenlayout;
  final Widget webScreenlayout;

  const ResponsiveLayout({
    super.key,
    required this.mobileScreenlayout,
    required this.webScreenlayout,
  });

  @override
  Widget build(BuildContext context) {
    // Available screen width check karke mobile ya web layout select karna.
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > webScreensize) {
          return webScreenlayout;
        }

        return mobileScreenlayout;
      },
    );
  }
}
