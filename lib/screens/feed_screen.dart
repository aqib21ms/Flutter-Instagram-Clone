
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:instagram/widgets/stories.dart';
import 'package:instagram/widgets/post_card.dart';
import 'package:instagram/widgets/bottom_navigation.dart';

import 'package:instagram/screens/add_post_screen.dart';
import 'package:instagram/screens/profile_screen.dart';

import 'package:instagram/models/post.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  int selectedIndex = 0;

  // Desktop aur tablet par feed ki maximum width set karna.
  // Is se posts bohat zyada stretch nahi hongi.
  static const double maxFeedWidth = 630;

  // Firestore se latest posts ki live stream.
  Stream<QuerySnapshot<Map<String, dynamic>>> postsStream =
      FirebaseFirestore.instance
          .collection('posts')
          .orderBy('datePublished', descending: true)
          .snapshots();

  // Retry button press hone par posts stream dobara create karna.
  void retryLoadingPosts() {
    setState(() {
      postsStream = FirebaseFirestore.instance
          .collection('posts')
          .orderBy('datePublished', descending: true)
          .snapshots();
    });
  }

  // Bottom navigation ke buttons handle karna.
  void onNavigationTap(int index) {
    if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const AddPostScreen(),
        ),
      );
    } else if (index == 4) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const ProfileScreen(),
        ),
      );
    } else {
      setState(() {
        selectedIndex = index;
      });
    }
  }

  // Loading, error aur empty states ke liye reusable UI.
  Widget buildFeedMessage({
    required IconData icon,
    required String title,
    required String subtitle,
    Color iconColor = Colors.white70,
    Widget? action,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 55,
              color: iconColor,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 14,
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: 20),
              action,
            ],
          ],
        ),
      ),
    );
  }

  // Feed content ko responsive width ke andar center karna.
  // Mobile par available full width use hogi.
  Widget buildResponsiveFeedContent(Widget child) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: maxFeedWidth,
        ),
        child: SizedBox(
          width: double.infinity,
          child: child,
        ),
      ),
    );
  }

  // Firestore se real posts show karne ka function.
  Widget buildHomeFeed() {
    return Column(
      children: [
        // Stories ko bhi posts ke saath same width mein rakhna.
        buildResponsiveFeedContent(
          const Stories(),
        ),

        const Divider(
          color: Color(0xFF303030),
          height: 1,
        ),

        Expanded(
          child: buildResponsiveFeedContent(
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: postsStream,
              builder: (context, snapshot) {
                // Loading state.
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF0095F6),
                    ),
                  );
                }

                // Error state.
                if (snapshot.hasError) {
                  return buildFeedMessage(
                    icon: Icons.wifi_off_rounded,
                    title: 'Something went wrong',
                    subtitle:
                        'Unable to load posts. Please try again.',
                    iconColor: Colors.redAccent,
                    action: OutlinedButton.icon(
                      onPressed: retryLoadingPosts,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(
                          color: Colors.white54,
                        ),
                      ),
                    ),
                  );
                }

                // Empty feed state.
                if (!snapshot.hasData ||
                    snapshot.data!.docs.isEmpty) {
                  return buildFeedMessage(
                    icon: Icons.photo_camera_outlined,
                    title: 'No Posts Yet',
                    subtitle:
                        'When people share photos and videos, '
                        'you will see them here.',
                  );
                }

                final postDocs = snapshot.data!.docs;

                // Firebase se posts display karna.
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 12),
                  itemCount: postDocs.length,
                  itemBuilder: (context, index) {
                    final postData = postDocs[index].data();

                    // Har post ko safely parse karna.
                    // Incorrect post ki wajah se feed crash nahi hogi.
                    try {
                      final post = PostModel.fromJson(postData);

                      return PostCard(
                        postId: post.postId,
                        uid: post.uid,
                        username: post.username,
                        initial: post.username.isNotEmpty
                            ? post.username[0].toUpperCase()
                            : '?',
                        imageUrl: post.postUrl,
                        likedBy: post.likes,
                        caption: post.description,
                      );
                    } catch (error) {
                      // Incorrect post ko skip karke console mein error show karna.
                      debugPrint(
                        'Unable to load post '
                        '${postDocs[index].id}: $error',
                      );

                      return const SizedBox.shrink();
                    }
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  // Search aur Reels ke temporary screens.
  Widget buildOtherScreen() {
    final List<String> screenNames = [
      'Home',
      'Search Screen',
      'Add Post Screen',
      'Reels Screen',
      'Profile Screen',
    ];

    return Center(
      child: Text(
        screenNames[selectedIndex],
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      // Clean Instagram-style AppBar.
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 16,
        title: const Text(
          'Instagram',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            fontFamily: 'Billabong',
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            tooltip: 'Notifications',
            icon: const Icon(
              Icons.favorite_border,
              color: Colors.white,
              size: 27,
            ),
          ),
          IconButton(
            onPressed: () {},
            tooltip: 'Messages',
            icon: const Icon(
              Icons.send_outlined,
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(width: 5),
        ],
      ),

      body: selectedIndex == 0
          ? buildHomeFeed()
          : buildOtherScreen(),

      // Existing bottom navigation unchanged.
      bottomNavigationBar: BottomNavigation(
        currentIndex: selectedIndex,
        onTap: onNavigationTap,
      ),
    );
  }
}
