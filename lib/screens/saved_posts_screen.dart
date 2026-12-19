
import 'package:flutter/material.dart';
import 'package:instagram/models/post.dart';
import 'package:instagram/resources/post_methods.dart';
import 'package:instagram/widgets/post_card.dart';

class SavedPostsScreen extends StatefulWidget {
  const SavedPostsScreen({super.key});

  @override
  State<SavedPostsScreen> createState() => _SavedPostsScreenState();
}

class _SavedPostsScreenState extends State<SavedPostsScreen> {
  // PostMethods se saved posts fetch karne ka Future.
  late Future<List<PostModel>> savedPostsFuture;

  @override
  void initState() {
    super.initState();

    // Screen open hone par saved posts load hongi.
    savedPostsFuture = PostMethods().getSavedPosts();
  }

  // Loading, error aur empty states ke liye reusable UI.
  Widget buildMessage({
    required IconData icon,
    required String title,
    required String subtitle,
    bool isLoading = false,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLoading)
              const CircularProgressIndicator(
                color: Colors.blue,
              )
            else
              Icon(
                icon,
                size: 65,
                color: Colors.grey,
              ),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      // Clean AppBar design.
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const Text(
          'Saved Posts',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: Colors.grey.shade900,
          ),
        ),
      ),

      body: FutureBuilder<List<PostModel>>(
        future: savedPostsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return buildMessage(
              icon: Icons.bookmark_outline,
              title: 'Loading saved posts',
              subtitle: 'Please wait...',
              isLoading: true,
            );
          }

          if (snapshot.hasError) {
            return buildMessage(
              icon: Icons.wifi_off_rounded,
              title: 'Something went wrong',
              subtitle: 'Unable to load saved posts.',
            );
          }

          final savedPosts = snapshot.data ?? [];

          if (savedPosts.isEmpty) {
            return buildMessage(
              icon: Icons.bookmark_border_rounded,
              title: 'No saved posts yet',
              subtitle:
                  'Posts you save will appear here so you can easily find them later.',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(
              top: 8,
              bottom: 20,
            ),
            itemCount: savedPosts.length,
            itemBuilder: (context, index) {
              final post = savedPosts[index];

              // Post owner ki UID PostCard ko pass karna.
              // KYUN: Saved post se bhi us user ki profile open ho sake.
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
    );
  }
}
