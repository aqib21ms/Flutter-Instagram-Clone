
import 'package:flutter/material.dart';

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
