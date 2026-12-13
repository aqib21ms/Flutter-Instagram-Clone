
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FollowMethods {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Current logged-in user ki UID.
  String get currentUid => _auth.currentUser!.uid;

  // Kisi user ko Follow karne ka function.
  Future<String> followUser(String targetUid) async {
    try {
      // User apne aap ko follow nahi kar sakta.
      if (currentUid == targetUid) {
        return 'You cannot follow yourself';
      }

      // Dono users ke Firestore document references.
      final currentUserRef =
          _firestore.collection('users').doc(currentUid);

      final targetUserRef =
          _firestore.collection('users').doc(targetUid);

      // Transaction se dono users ka data safely update hoga.
      await _firestore.runTransaction((transaction) async {
        final currentUserSnapshot =
            await transaction.get(currentUserRef);

        final targetUserSnapshot =
            await transaction.get(targetUserRef);

        if (!currentUserSnapshot.exists ||
            !targetUserSnapshot.exists) {
          throw Exception('User not found');
        }

        final currentUserData = currentUserSnapshot.data()!;
        final targetUserData = targetUserSnapshot.data()!;

        final List<String> currentFollowings = List<String>.from(
          currentUserData['followings'] ?? [],
        );

        final List<String> targetFollowers = List<String>.from(
          targetUserData['followers'] ?? [],
        );

        // Already followed ho to dobara add nahi karna.
        if (currentFollowings.contains(targetUid)) return;

        // Current user ki following list mein target user add.
        transaction.update(currentUserRef, {
          'followings': FieldValue.arrayUnion([targetUid]),
        });

        // Target user ki followers list mein current user add.
        transaction.update(targetUserRef, {
          'followers': FieldValue.arrayUnion([currentUid]),
        });
      });

      return 'success';
    } catch (error) {
      return error.toString();
    }
  }

  // Kisi user ko Unfollow karne ka function.
  Future<String> unfollowUser(String targetUid) async {
    try {
      if (currentUid == targetUid) {
        return 'You cannot unfollow yourself';
      }

      final currentUserRef =
          _firestore.collection('users').doc(currentUid);

      final targetUserRef =
          _firestore.collection('users').doc(targetUid);

      await _firestore.runTransaction((transaction) async {
        final currentUserSnapshot =
            await transaction.get(currentUserRef);

        final targetUserSnapshot =
            await transaction.get(targetUserRef);

        if (!currentUserSnapshot.exists ||
            !targetUserSnapshot.exists) {
          throw Exception('User not found');
        }

        final currentUserData = currentUserSnapshot.data()!;

        final List<String> currentFollowings = List<String>.from(
          currentUserData['followings'] ?? [],
        );

        // Agar follow hi nahi kiya to kuch change nahi karna.
        if (!currentFollowings.contains(targetUid)) return;

        // Current user ki following list se target user remove.
        transaction.update(currentUserRef, {
          'followings': FieldValue.arrayRemove([targetUid]),
        });

        // Target user ki followers list se current user remove.
        transaction.update(targetUserRef, {
          'followers': FieldValue.arrayRemove([currentUid]),
        });
      });

      return 'success';
    } catch (error) {
      return error.toString();
    }
  }

  // Check karna ke current user ne target user ko follow kiya hai ya nahi.
  Future<bool> isFollowing(String targetUid) async {
    final userSnapshot = await _firestore
        .collection('users')
        .doc(currentUid)
        .get();

    final List<String> followings = List<String>.from(
      userSnapshot.data()?['followings'] ?? [],
    );

    return followings.contains(targetUid);
  }
}
