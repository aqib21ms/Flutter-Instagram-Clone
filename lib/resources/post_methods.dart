
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:instagram/models/post.dart';
import 'package:instagram/providers/user_provider.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';

class PostMethods {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Ye function post ki information Firestore mein save karega.
  Future<String> uploadPost({
    required String description,
    required String postUrl,
    required BuildContext context,
  }) async {
    String res = 'Some error occurred';

    try {
      final user = Provider.of<UserProvider>(
        context,
        listen: false,
      ).user!;

      String postId = _firestore.collection('posts').doc().id;

      PostModel post = PostModel(
        postId: postId,
        uid: _auth.currentUser!.uid,
        username: user.username,
        description: description,
        postUrl: postUrl,
        datePublished: DateTime.now(),
        likes: [],
      );

      await _firestore.collection('posts').doc(postId).set(
        post.toJson(),
      );

      res = 'success';
    } catch (error) {
      res = error.toString();
    }

    return res;
  }

  // NEW: Current user ki saved posts Firebase se fetch karega.
  Future<List<PostModel>> getSavedPosts() async {
    try {
      // Current logged-in user ki UID.
      final String uid = _auth.currentUser!.uid;

      // User document se savedPosts array fetch karna.
      final userSnapshot = await _firestore
          .collection('users')
          .doc(uid)
          .get();

      // Agar user document available nahi hai to empty list return hogi.
      if (!userSnapshot.exists) {
        return [];
      }

      // Saved post IDs ko list mein convert karna.
      final List<String> savedPostIds = List<String>.from(
        userSnapshot.data()?['savedPosts'] ?? [],
      );

      // Agar user ne koi post save nahi ki to empty list.
      if (savedPostIds.isEmpty) {
        return [];
      }

      // Har saved post ki details fetch karna.
      final List<PostModel> savedPosts = [];

      for (String postId in savedPostIds) {
        final postSnapshot = await _firestore
            .collection('posts')
            .doc(postId)
            .get();

        // Sirf existing posts ko list mein add karna.
        if (postSnapshot.exists && postSnapshot.data() != null) {
          savedPosts.add(
            PostModel.fromJson(postSnapshot.data()!),
          );
        }
      }

      return savedPosts;

    } catch (error) {
      debugPrint('Get saved posts error: $error');
      rethrow;
    }
  }
}
