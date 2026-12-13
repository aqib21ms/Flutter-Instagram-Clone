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
    return LayoutBuilder(
      builder:(context,constraints){
        if(constraints.maxWidth > webScreensize){
          return webScreenlayout;
        }
        else{
          return mobileScreenlayout;
        }
      } 
    );
  }
}