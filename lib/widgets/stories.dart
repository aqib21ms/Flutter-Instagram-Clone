
import 'package:flutter/material.dart';

// AddStoryScreen open karne ke liye import.
import 'package:instagram/screens/add_story_screen.dart';

class Stories extends StatelessWidget {
  const Stories({super.key});

  // Temporary stories data.
  // Baad mein Firebase se real users load karenge.
  final List<String> stories = const [
    'Your story',
    'ali',
    'ahmed',
    'hamza',
    'usman',
    'hassan',
    'bilal',
  ];

  // Your story par click karne se AddStoryScreen open hogi.
  void openAddStoryScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddStoryScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 105,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: stories.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              children: [
                // Your story ke liye clickable profile circle.
                GestureDetector(
                  onTap: index == 0
                      ? () => openAddStoryScreen(context)
                      : null,
                  child: Stack(
                    children: [
                      // Story profile circle.
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.pink,
                            width: 2,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.grey[800],
                          child: Text(
                            stories[index][0].toUpperCase(),
                            style: const TextStyle(
                              fontSize: 22,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),

                      // Sirf Your story par plus icon show hoga.
                      if (index == 0)
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.black,
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 5),

                // Story username.
                Text(
                  stories[index],
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
