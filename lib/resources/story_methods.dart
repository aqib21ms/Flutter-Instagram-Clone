
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:instagram/models/story.dart';
import 'package:instagram/providers/user_provider.dart';

class StoryMethods {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Expired stories ko Firestore se delete karna.
  Future<void> cleanupExpiredStories() async {
    try {
      // Sirf woh stories fetch karna jinki expiry guzar chuki hai.
      final expiredStories = await _firestore
          .collection('stories')
          .where(
            'expiresAt',
            isLessThanOrEqualTo: Timestamp.now(),
          )
          .get();

      // Agar koi expired story nahi hai to kuch nahi karna.
      if (expiredStories.docs.isEmpty) {
        return;
      }

      // Firestore batch mein maximum 500 operations hoti hain.
      for (int i = 0; i < expiredStories.docs.length; i += 500) {
        final batch = _firestore.batch();

        final end = (i + 500 < expiredStories.docs.length)
            ? i + 500
            : expiredStories.docs.length;

        // Batch mein expired story documents add karna.
        for (final doc in expiredStories.docs.sublist(i, end)) {
          batch.delete(doc.reference);
        }

        // Saare selected documents delete karna.
        await batch.commit();
      }

      debugPrint(
        '${expiredStories.docs.length} expired stories deleted',
      );
    } catch (error) {
      // Cleanup fail ho to active stories ka stream band na ho.
      debugPrint('Story cleanup error: $error');
    }
  }

  // Story ki image URL aur user details Firestore mein save karna.
  Future<String> uploadStory({
    required String imageUrl,
    required BuildContext context,
  }) async {
    try {
      final user = Provider.of<UserProvider>(
        context,
        listen: false,
      ).user;

      if (user == null || _auth.currentUser == null) {
        return 'User information not available';
      }

      final String storyId =
          _firestore.collection('stories').doc().id;

      final DateTime now = DateTime.now();

      final DateTime expiryTime =
          now.add(const Duration(hours: 24));

      final StoryModel story = StoryModel(
        storyId: storyId,
        uid: _auth.currentUser!.uid,
        username: user.username,
        photoUrl: user.photoUrl,
        imageUrl: imageUrl,
        datePublished: now,
        expiresAt: expiryTime,
        views: [],
      );

      await _firestore
          .collection('stories')
          .doc(storyId)
          .set(story.toJson());

      return 'success';
    } catch (error) {
      debugPrint('Upload story error: $error');
      return error.toString();
    }
  }

  // Active stories fetch karna aur stream update hone par cleanup chalana.
  Stream<List<StoryModel>> getActiveStories() {
    return _firestore
        .collection('stories')
        .where(
          'expiresAt',
          isGreaterThan: Timestamp.now(),
        )
        .snapshots()
        .asyncMap((snapshot) async {
          // Firestore mein purani expired stories delete karna.
          await cleanupExpiredStories();

          // Sirf abhi bhi active stories return karna.
          final now = DateTime.now();

          // Valid stories ko alag list mein collect karna.
          final List<StoryModel> activeStories = [];

          // Har document ko independently parse karna.
          for (final doc in snapshot.docs) {
            try {
              // Document ID ko storyId ke taur par bhi use karna.
              final story = StoryModel.fromJson({
                ...doc.data(),
                'storyId': doc.id,
              });

              // Expired stories ko display nahi karna.
              if (story.expiresAt.isAfter(now)) {
                activeStories.add(story);
              }
            } catch (error) {
              // Ek invalid document ki wajah se baqi stories fail nahi hongi.
              debugPrint(
                'Unable to load story ${doc.id}: $error',
              );
            }
          }

          return activeStories;
        });
  }

  // Story dekhne wale user ki UID views array mein save karna.
  Future<String> addStoryView(String storyId) async {
    try {
      final String currentUid = _auth.currentUser!.uid;

      final storyRef = _firestore
          .collection('stories')
          .doc(storyId);

      final storySnapshot = await storyRef.get();

      if (!storySnapshot.exists) {
        return 'Story not found';
      }

      final String ownerUid =
          storySnapshot.data()?['uid'] ?? '';

      if (ownerUid == currentUid) {
        return 'Owner view skipped';
      }

      await storyRef.update({
        'views': FieldValue.arrayUnion([currentUid]),
      });

      return 'success';
    } catch (error) {
      debugPrint('Add story view error: $error');
      return error.toString();
    }
  }

  // Current user ko sirf apni story delete karne dena.
  Future<String> deleteStory(String storyId) async {
    try {
      final String currentUid = _auth.currentUser!.uid;

      final storyRef = _firestore
          .collection('stories')
          .doc(storyId);

      final storySnapshot = await storyRef.get();

      if (!storySnapshot.exists) {
        return 'Story not found';
      }

      final String ownerUid =
          storySnapshot.data()?['uid'] ?? '';

      if (ownerUid != currentUid) {
        return 'You cannot delete another user story';
      }

      await storyRef.delete();

      return 'success';
    } catch (error) {
      debugPrint('Delete story error: $error');
      return error.toString();
    }
  }
}
