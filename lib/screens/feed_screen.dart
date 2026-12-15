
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
  final Stream<QuerySnapshot<Map<String, dynamic>>> postsStream =
      FirebaseFirestore.instance
          .collection('posts')
          .orderBy('datePublished', descending: true)
          .snapshots();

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

              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Error loading posts: ${snapshot.error}',
                    style: const TextStyle(color: Colors.white),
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

                  // UPDATED: Post ki UID bhi PostCard ko pass karna.
                  // KYUN: Isi UID se correct user ki profile open hogi.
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
