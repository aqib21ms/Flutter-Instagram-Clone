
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

  // Post owner verify karke post delete karna.
  Future<void> deletePost(String postId) async {
    try {
      // Current logged-in user ki UID lena.
      final currentUser = _auth.currentUser;

      if (currentUser == null) {
        throw Exception('Please login first.');
      }

      // Firestore se post document ka reference lena.
      final postRef = _firestore.collection('posts').doc(postId);

      // Check karna ke post exist karti hai ya nahi.
      final postSnapshot = await postRef.get();

      if (!postSnapshot.exists) {
        throw Exception('Post does not exist.');
      }

      // Post ke original owner ki UID check karna.
      final postOwnerUid = postSnapshot.data()?['uid'];

      // Sirf post owner ko delete karne ki permission hogi.
      if (postOwnerUid != currentUser.uid) {
        throw Exception('You are not allowed to delete this post.');
      }

      // Post ke comments ko 500 ke batches mein delete karna.
      final commentsRef = postRef.collection('comments');

      while (true) {
        final commentsSnapshot = await commentsRef.limit(500).get();

        if (commentsSnapshot.docs.isEmpty) {
          break;
        }

        final commentsBatch = _firestore.batch();

        for (final comment in commentsSnapshot.docs) {
          commentsBatch.delete(comment.reference);
        }

        await commentsBatch.commit();
      }

      // Jin users ne post save ki hai unki savedPosts list se ID remove karna.
      final savedByUsers = await _firestore
          .collection('users')
          .where('savedPosts', arrayContains: postId)
          .get();

      // Firestore batch ki limit 500 operations hai.
      for (int i = 0; i < savedByUsers.docs.length; i += 500) {
        final batch = _firestore.batch();

        final end = (i + 500 < savedByUsers.docs.length)
            ? i + 500
            : savedByUsers.docs.length;

        for (final userDoc in savedByUsers.docs.sublist(i, end)) {
          batch.update(userDoc.reference, {
            'savedPosts': FieldValue.arrayRemove([postId]),
          });
        }

        await batch.commit();
      }

      // Aakhir mein main post document delete karna.
      await postRef.delete();
    } catch (error) {
      debugPrint('Delete post error: $error');
      rethrow;
    }
  }

  // NEW: Post caption ko Firestore mein update karna.
  Future<void> updatePostCaption({
    required String postId,
    required String newCaption,
  }) async {
    try {
      // Current logged-in user check karna.
      final currentUser = _auth.currentUser;

      if (currentUser == null) {
        throw Exception('Please login first.');
      }

      // Post ka reference lena.
      final postRef = _firestore.collection('posts').doc(postId);

      // Post ka existing data fetch karna.
      final postSnapshot = await postRef.get();

      if (!postSnapshot.exists) {
        throw Exception('Post does not exist.');
      }

      // Check karna ke current user post ka owner hai.
      if (postSnapshot.data()?['uid'] != currentUser.uid) {
        throw Exception('You are not allowed to edit this post.');
      }

      // Firestore mein description update karna.
      await postRef.update({
        'description': newCaption.trim(),
      });
    } catch (error) {
      debugPrint('Update caption error: $error');
      rethrow;
    }
  }
}
