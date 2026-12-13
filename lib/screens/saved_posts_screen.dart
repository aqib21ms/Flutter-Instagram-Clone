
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          'Saved Posts',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // Firebase se saved posts load hone ka wait karna.
      body: FutureBuilder<List<PostModel>>(
        future: savedPostsFuture,
        builder: (context, snapshot) {

          // Loading indicator.
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          // Firebase error.
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Unable to load saved posts',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          // Saved posts ki list.
          final savedPosts = snapshot.data ?? [];

          // Agar koi saved post nahi hai.
          if (savedPosts.isEmpty) {
            return const Center(
              child: Text(
                'No saved posts yet',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            );
          }

          // Saved posts display karna.
          return ListView.builder(
            itemCount: savedPosts.length,
            itemBuilder: (context, index) {

              final post = savedPosts[index];

              return PostCard(
                postId: post.postId,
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
