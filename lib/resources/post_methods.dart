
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

  // Current user ki saved posts Firebase se fetch karega.
  Future<List<PostModel>> getSavedPosts() async {
    try {
      final String uid = _auth.currentUser!.uid;

      final userSnapshot = await _firestore
          .collection('users')
          .doc(uid)
          .get();

      if (!userSnapshot.exists) {
        return [];
      }

      final List<String> savedPostIds = List<String>.from(
        userSnapshot.data()?['savedPosts'] ?? [],
      );

      if (savedPostIds.isEmpty) {
        return [];
      }

      final List<PostModel> savedPosts = [];

      for (String postId in savedPostIds) {
        final postSnapshot = await _firestore
            .collection('posts')
            .doc(postId)
            .get();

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

  // NEW: Post ko sirf uska owner delete kar sakta hai.
  Future<void> deletePost(String postId) async {
    // Current logged-in user ki UID lena.
    final currentUser = _auth.currentUser;

    if (currentUser == null) {
      throw Exception('Please login first.');
    }

    final String currentUid = currentUser.uid;

    // Firestore se post ka document reference lena.
    final postRef = _firestore.collection('posts').doc(postId);

    // Delete karne se pehle post ki information check karna.
    final postSnapshot = await postRef.get();

    if (!postSnapshot.exists) {
      throw Exception('Post does not exist.');
    }

    // Ownership verify karna.
    final postData = postSnapshot.data();

    if (postData == null || postData['uid'] != currentUid) {
      throw Exception('You are not allowed to delete this post.');
    }

    // Post ke comments fetch karna.
    final commentsSnapshot = await postRef
        .collection('comments')
        .get();

    // Firestore batch mein maximum 500 operations rakhna.
    for (int i = 0; i < commentsSnapshot.docs.length; i += 500) {
      final batch = _firestore.batch();

      final end = (i + 500 < commentsSnapshot.docs.length)
          ? i + 500
          : commentsSnapshot.docs.length;

      for (int j = i; j < end; j++) {
        batch.delete(commentsSnapshot.docs[j].reference);
      }

      await batch.commit();
    }

    // Users ki savedPosts list se deleted post ka ID remove karna.
    final savedUsersSnapshot = await _firestore
        .collection('users')
        .where('savedPosts', arrayContains: postId)
        .get();

    for (int i = 0; i < savedUsersSnapshot.docs.length; i += 500) {
      final batch = _firestore.batch();

      final end = (i + 500 < savedUsersSnapshot.docs.length)
          ? i + 500
          : savedUsersSnapshot.docs.length;

      for (int j = i; j < end; j++) {
        batch.update(
          savedUsersSnapshot.docs[j].reference,
          {
            'savedPosts': FieldValue.arrayRemove([postId]),
          },
        );
      }

      await batch.commit();
    }

    // Comments aur saved references cleanup hone ke baad post delete karna.
    await postRef.delete();
  }
}
