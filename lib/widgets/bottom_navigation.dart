
import 'package:flutter/material.dart';

// Ye widget bottom navigation ke 5 icons show karega.
class BottomNavigation extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // Bottom navigation ke upar subtle border show karega.
      decoration: const BoxDecoration(
        color: Colors.black,
        border: Border(
          top: BorderSide(
            color: Color(0xFF262626),
            width: 0.5,
          ),
        ),
      ),
      child: BottomNavigationBar(
        backgroundColor: Colors.black,
        currentIndex: currentIndex,
        onTap: onTap,

        // Selected aur unselected icons ke colors.
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white,

        // 5 icons ko equal space dene ke liye fixed type.
        type: BottomNavigationBarType.fixed,

        // Instagram style mein labels hide rahenge.
        showSelectedLabels: false,
        showUnselectedLabels: false,

        // Bottom bar ka extra shadow remove karega.
        elevation: 0,

        // Selected aur unselected icons ke sizes.
        selectedIconTheme: const IconThemeData(
          size: 27,
          color: Colors.white,
        ),
        unselectedIconTheme: const IconThemeData(
          size: 25,
          color: Colors.white,
        ),

        items: [
          // Selected hone par filled Home icon show hoga.
          BottomNavigationBarItem(
            icon: Icon(
              currentIndex == 0 ? Icons.home : Icons.home_outlined,
            ),
            label: 'Home',
          ),

          // Search icon selected aur unselected dono states mein same rahega.
          const BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),

          // Selected hone par filled Add icon show hoga.
          BottomNavigationBarItem(
            icon: Icon(
              currentIndex == 2
                  ? Icons.add_box
                  : Icons.add_box_outlined,
            ),
            label: 'Add',
          ),

          // Selected hone par filled Reels icon show hoga.
          BottomNavigationBarItem(
            icon: Icon(
              currentIndex == 3
                  ? Icons.video_library
                  : Icons.video_library_outlined,
            ),
            label: 'Reels',
          ),

          // Selected hone par filled Profile icon show hoga.
          BottomNavigationBarItem(
            icon: Icon(
              currentIndex == 4
                  ? Icons.account_circle
                  : Icons.account_circle_outlined,
            ),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
