
import 'package:flutter/material.dart';

import 'package:instagram/models/story.dart';
import 'package:instagram/resources/story_methods.dart';

class StoryViewerScreen extends StatefulWidget {
  final List<StoryModel> stories;

  const StoryViewerScreen({
    super.key,
    required this.stories,
  });

  @override
  State<StoryViewerScreen> createState() =>
      _StoryViewerScreenState();
}

class _StoryViewerScreenState extends State<StoryViewerScreen> {
  // Current story ka page track karna.
  late PageController _pageController;

  int currentIndex = 0;

  // Current story ka view Firestore mein save karna.
  Future<void> recordStoryView(int index) async {
    if (index < 0 || index >= widget.stories.length) {
      return;
    }

    final storyId = widget.stories[index].storyId;

    final result = await StoryMethods().addStoryView(storyId);

    if (result != 'success' &&
        result != 'Owner view skipped') {
      debugPrint('Story view result: $result');
    }
  }

  @override
  void initState() {
    super.initState();

    _pageController = PageController();

    // Viewer open hote hi first story ka view record karna.
    if (widget.stories.isNotEmpty) {
      recordStoryView(0);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.stories.isEmpty) {
      return const Scaffold(
        backgroundColor: Colors.black,
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // PageView se stories ko swipe karke dekhna.
            PageView.builder(
              controller: _pageController,
              itemCount: widget.stories.length,
              onPageChanged: (index) {
                setState(() {
                  currentIndex = index;
                });

                // Nayi story open hone par uska view save karna.
                recordStoryView(index);
              },
              itemBuilder: (context, index) {
                final story = widget.stories[index];

                return Center(
                  child: Image.network(
                    story.imageUrl,
                    fit: BoxFit.contain,
                    width: double.infinity,
                    height: double.infinity,
                    loadingBuilder: (
                      context,
                      child,
                      loadingProgress,
                    ) {
                      if (loadingProgress == null) {
                        return child;
                      }

                      return const Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(
                          Icons.broken_image,
                          color: Colors.white,
                          size: 60,
                        ),
                      );
                    },
                  ),
                );
              },
            ),

            // Story progress indicators.
            Positioned(
              top: 10,
              left: 10,
              right: 10,
              child: Row(
                children: List.generate(
                  widget.stories.length,
                  (index) {
                    return Expanded(
                      child: Container(
                        height: 3,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 2,
                        ),
                        decoration: BoxDecoration(
                          color: index <= currentIndex
                              ? Colors.white
                              : Colors.grey,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Username, profile picture aur close button.
            Positioned(
              top: 25,
              left: 12,
              right: 12,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundImage:
                        widget.stories[currentIndex].photoUrl.isNotEmpty
                            ? NetworkImage(
                                widget.stories[currentIndex].photoUrl,
                              )
                            : null,
                    child:
                        widget.stories[currentIndex].photoUrl.isEmpty
                            ? const Icon(Icons.person)
                            : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.stories[currentIndex].username,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
