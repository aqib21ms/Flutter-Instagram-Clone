
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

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
  late PageController _pageController;

  // Stories ki local list taake delete hone par UI update ho.
  late List<StoryModel> _stories;

  int currentIndex = 0;
  bool isDeleting = false;

  // Current story ka view Firestore mein save karna.
  Future<void> recordStoryView(int index) async {
    if (index < 0 || index >= _stories.length) {
      return;
    }

    final storyId = _stories[index].storyId;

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
    _stories = List.from(widget.stories);

    if (_stories.isNotEmpty) {
      recordStoryView(0);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // Confirmation dialog ke baad story delete karna.
  Future<void> deleteCurrentStory() async {
    if (isDeleting || _stories.isEmpty) return;

    final story = _stories[currentIndex];

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Story?'),
          content: const Text(
            'Are you sure you want to delete this story?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    setState(() {
      isDeleting = true;
    });

    final result =
        await StoryMethods().deleteStory(story.storyId);

    if (!mounted) return;

    if (result == 'success') {
      setState(() {
        _stories.removeAt(currentIndex);
        isDeleting = false;

        if (currentIndex >= _stories.length) {
          currentIndex = _stories.length - 1;
        }
      });

      // Agar koi story baqi nahi to viewer close karna.
      if (_stories.isEmpty) {
        Navigator.pop(context);
        return;
      }

      // Next available story par jana.
      _pageController.jumpToPage(currentIndex);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Story deleted successfully'),
        ),
      );
    } else {
      setState(() {
        isDeleting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete story: $result'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_stories.isEmpty) {
      return const Scaffold(
        backgroundColor: Colors.black,
      );
    }

    // Check karna ke current story logged-in user ki hai.
    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    final isOwnStory = _stories[currentIndex].uid == currentUid;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Stories ko swipe karke dekhna.
            PageView.builder(
              controller: _pageController,
              itemCount: _stories.length,
              onPageChanged: (index) {
                setState(() {
                  currentIndex = index;
                });

                recordStoryView(index);
              },
              itemBuilder: (context, index) {
                final story = _stories[index];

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
                  _stories.length,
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

            // Username, profile picture, delete aur close buttons.
            Positioned(
              top: 25,
              left: 12,
              right: 12,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundImage:
                        _stories[currentIndex].photoUrl.isNotEmpty
                            ? NetworkImage(
                                _stories[currentIndex].photoUrl,
                              )
                            : null,
                    child: _stories[currentIndex].photoUrl.isEmpty
                        ? const Icon(Icons.person)
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _stories[currentIndex].username,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  // Delete icon sirf apni story par show hoga.
                  if (isOwnStory)
                    IconButton(
                      onPressed:
                          isDeleting ? null : deleteCurrentStory,
                      icon: isDeleting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.delete_outline,
                              color: Colors.white,
                              size: 26,
                            ),
                    ),

                  // Viewer close button.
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
