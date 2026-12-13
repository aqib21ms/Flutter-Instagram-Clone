
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:instagram/models/comment.dart';

class CommentMethods {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Firebase mein naya comment save karta hai.
  Future<String> postComment({
    required String postId,
    required String text,
    required String username,
    required String profilePic,
  }) async {
    String res = 'Some error occurred';

    try {
      final String uid = _auth.currentUser!.uid;

      // Har comment ke liye unique document ID generate hoti hai.
      final String commentId = _firestore
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .doc()
          .id;

      // Comment ka complete data model mein store hota hai.
      CommentModel comment = CommentModel(
        commentId: commentId,
        uid: uid,
        username: username,
        profilePic: profilePic,
        text: text,
        datePublished: DateTime.now(),
      );

      // Comment ko selected post ke comments collection mein save karta hai.
      await _firestore
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .doc(commentId)
          .set(comment.toJson());

      res = 'success';
    } catch (error) {
      res = error.toString();
    }

    return res;
  }

  // Kisi post ke tamam comments ka real-time stream return karta hai.
  Stream<QuerySnapshot<Map<String, dynamic>>> getComments(String postId) {
    return _firestore
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .orderBy('datePublished', descending: true)
        .snapshots();
  }

  // Sirf apna comment delete karne ke liye.
  Future<String> deleteComment({
    required String postId,
    required String commentId,
  }) async {
    try {
      await _firestore
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .doc(commentId)
          .delete();

      return 'success';
    } catch (error) {
      return error.toString();
    }
  }
}
