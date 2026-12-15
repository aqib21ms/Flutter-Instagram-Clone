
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

  // Firestore se latest posts ki live stream.
  Stream<QuerySnapshot<Map<String, dynamic>>> postsStream =
      FirebaseFirestore.instance
          .collection('posts')
          .orderBy('datePublished', descending: true)
          .snapshots();

  // Retry button press hone par posts stream dobara create karna.
  // KYUN: Firebase se posts dobara load karne ki koshish hogi.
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

  // Firestore se real posts show karne ka function.
  Widget buildHomeFeed() {
    return Column(
      children: [
        const Stories(),

        const Divider(
          color: Colors.grey,
          height: 1,
        ),

        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: postsStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: Colors.white,
                  ),
                );
              }

              // Error hone par message aur Retry button show karna.
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 40,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Unable to load posts.',
                        style: TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: retryLoadingPosts,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(
                  child: Text(
                    'No posts available',
                    style: TextStyle(color: Colors.white),
                  ),
                );
              }

              final postDocs = snapshot.data!.docs;

              return ListView.builder(
                itemCount: postDocs.length,
                itemBuilder: (context, index) {
                  final postData = postDocs[index].data();

                  final post = PostModel.fromJson(postData);

                  // Post ki UID PostCard ko pass karna.
                  // KYUN: Correct user ki profile open hogi.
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
                },
              );
            },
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

      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          'Instagram',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            fontFamily: 'Billabong',
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.favorite_border),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.send_outlined),
          ),
        ],
      ),

      body: selectedIndex == 0
          ? buildHomeFeed()
          : buildOtherScreen(),

      bottomNavigationBar: BottomNavigation(
        currentIndex: selectedIndex,
        onTap: onNavigationTap,
      ),
    );
  }
}
