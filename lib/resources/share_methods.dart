
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ShareMethods Firestore mein shared post ka record save karega.
class ShareMethods {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Selected users ke saath post share karne ka method.
  Future<void> sharePost({
    required String postId,
    required String postOwnerUid,
    required String username,
    required String imageUrl,
    required String caption,
    required List<String> receiverIds,
  }) async {
    // Current logged-in user ki UID lena.
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      throw Exception('User is not logged in.');
    }

    if (receiverIds.isEmpty) {
      throw Exception('Please select at least one user.');
    }

    // Batch multiple Firestore documents ko ek saath save karega.
    final batch = _firestore.batch();

    // Har selected recipient ke liye separate document banana.
    for (final receiverId in receiverIds.toSet()) {
      if (receiverId.isEmpty) continue;

      final documentRef =
          _firestore.collection('sharedPosts').doc();

      batch.set(documentRef, {
        'postId': postId,
        'postOwnerUid': postOwnerUid,
        'senderUid': currentUser.uid,
        'receiverUid': receiverId,
        'username': username,
        'imageUrl': imageUrl,
        'caption': caption,
        'sharedAt': FieldValue.serverTimestamp(),
      });
    }

    // Batch ke tamam documents Firestore mein save karna.
    await batch.commit();
  }
}
