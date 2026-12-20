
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
  State<StoryViewerScreen> createState() => _StoryViewerScreenState();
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

    if (result != 'success' && result != 'Owner view skipped') {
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
          backgroundColor: const Color(0xFF202020),
          title: const Text(
            'Delete Story?',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to delete this story?',
            style: TextStyle(color: Colors.white70),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white70),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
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

    final result = await StoryMethods().deleteStory(story.storyId);

    if (!mounted) return;

    if (result == 'success') {
      setState(() {
        _stories.removeAt(currentIndex);
        isDeleting = false;

        if (currentIndex >= _stories.length) {
          currentIndex = _stories.length - 1;
        }
      });

      if (_stories.isEmpty) {
        Navigator.pop(context);
        return;
      }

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

  // Circular background wale header buttons ka reusable design.
  Widget buildHeaderButton({
    required Widget icon,
    required VoidCallback? onPressed,
  }) {
    return Container(
      width: 38,
      height: 38,
      decoration: const BoxDecoration(
        color: Color(0x66000000),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        icon: icon,
      ),
    );
  }

  // Profile image unavailable hone par default person icon show karna.
  Widget buildDefaultProfileIcon() {
    return const Center(
      child: Icon(
        Icons.person,
        color: Colors.white,
        size: 21,
      ),
    );
  }

  // Profile picture ke liye loading aur error handling.
  Widget buildProfileImage(String photoUrl) {
    if (photoUrl.isEmpty) {
      return buildDefaultProfileIcon();
    }

    return Image.network(
      photoUrl,
      width: 38,
      height: 38,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }

        return const Center(
          child: SizedBox(
            width: 17,
            height: 17,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return buildDefaultProfileIcon();
      },
    );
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
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Loading story...',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.broken_image_outlined,
                              color: Colors.white70,
                              size: 60,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Unable to load story',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),

            // Story progress indicators ko rounded design dena.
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
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: index <= currentIndex
                              ? Colors.white
                              : Colors.white38,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Username, profile picture, delete aur close buttons.
            Positioned(
              top: 24,
              left: 12,
              right: 12,
              child: Row(
                children: [
                  // Profile picture ko loading aur error fallback dena.
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white70,
                        width: 1.2,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 19,
                      backgroundColor: const Color(0xFF262626),
                      child: ClipOval(
                        child: buildProfileImage(
                          _stories[currentIndex].photoUrl,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Username ko clearly show karna.
                  Expanded(
                    child: Text(
                      _stories[currentIndex].username,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        shadows: [
                          Shadow(
                            color: Colors.black54,
                            blurRadius: 5,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Delete icon sirf apni story par show hoga.
                  if (isOwnStory) ...[
                    const SizedBox(width: 8),
                    buildHeaderButton(
                      onPressed:
                          isDeleting ? null : deleteCurrentStory,
                      icon: isDeleting
                          ? const SizedBox(
                              width: 19,
                              height: 19,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.delete_outline,
                              color: Colors.white,
                              size: 22,
                            ),
                    ),
                  ],

                  const SizedBox(width: 8),

                  // Viewer close button.
                  buildHeaderButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 23,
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
