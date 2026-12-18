
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:instagram/models/story.dart';
import 'package:instagram/providers/user_provider.dart';

class StoryMethods {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Story ki image URL aur user details Firestore mein save karna.
  Future<String> uploadStory({
    required String imageUrl,
    required BuildContext context,
  }) async {
    try {
      // Current logged-in user ki information UserProvider se lena.
      final user = Provider.of<UserProvider>(
        context,
        listen: false,
      ).user;

      // Agar user information available nahi hai to upload rok dena.
      if (user == null || _auth.currentUser == null) {
        return 'User information not available';
      }

      // Har story ke liye unique document ID generate karna.
      final String storyId =
          _firestore.collection('stories').doc().id;

      // Story upload hone ka current time.
      final DateTime now = DateTime.now();

      // Story ki expiry upload ke 24 hours baad hogi.
      final DateTime expiryTime =
          now.add(const Duration(hours: 24));

      // StoryModel object create karna.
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

      // Story ka data Firestore mein save karna.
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

  // Sirf un stories ko real-time fetch karna jo expire nahi hui.
  Stream<List<StoryModel>> getActiveStories() {
    return _firestore
        .collection('stories')
        .where(
          'expiresAt',
          isGreaterThan: Timestamp.now(),
        )
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return StoryModel.fromJson(doc.data());
          }).toList();
        });
  }

  // Story dekhne wale user ki UID views array mein save karna.
  Future<String> addStoryView(String storyId) async {
    try {
      // Current logged-in user ki UID lena.
      final String currentUid = _auth.currentUser!.uid;

      // Story ka Firestore document reference.
      final storyRef = _firestore
          .collection('stories')
          .doc(storyId);

      // Story document fetch karna.
      final storySnapshot = await storyRef.get();

      // Story exist nahi karti to view save nahi hoga.
      if (!storySnapshot.exists) {
        return 'Story not found';
      }

      // Story owner ki UID check karna.
      final String ownerUid =
          storySnapshot.data()?['uid'] ?? '';

      // Owner ka apna view count nahi karna.
      if (ownerUid == currentUid) {
        return 'Owner view skipped';
      }

      // Viewer ki UID views array mein add karna.
      // arrayUnion duplicate UID automatically prevent karta hai.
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
      // Current logged-in user ki UID.
      final String currentUid = _auth.currentUser!.uid;

      // Requested story ka document fetch karna.
      final storyRef = _firestore
          .collection('stories')
          .doc(storyId);

      final storySnapshot = await storyRef.get();

      // Agar story available nahi hai to delete nahi hogi.
      if (!storySnapshot.exists) {
        return 'Story not found';
      }

      // Story ke owner ki UID check karna.
      final String ownerUid =
          storySnapshot.data()?['uid'] ?? '';

      if (ownerUid != currentUid) {
        return 'You cannot delete another user story';
      }

      // Owner ki story Firestore se delete karna.
      await storyRef.delete();

      return 'success';
    } catch (error) {
      debugPrint('Delete story error: $error');
      return error.toString();
    }
  }
}
