
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:instagram/models/comment.dart';
import 'package:instagram/resources/comment_methods.dart';

class CommentCard extends StatelessWidget {
  final CommentModel comment;
  final String postId;

  const CommentCard({
    super.key,
    required this.comment,
    required this.postId,
  });

  // Check karta hai ke current user comment ka owner hai ya nahi.
  bool get isOwner =>
      FirebaseAuth.instance.currentUser?.uid == comment.uid;

  // Apna comment delete karne ka function.
  Future<void> deleteComment(BuildContext context) async {
    final result = await CommentMethods().deleteComment(
      postId: postId,
      commentId: comment.commentId,
    );

    if (!context.mounted) return;

    if (result == 'success') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Comment deleted')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User ki profile picture ya initial show hota hai.
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.grey,
            backgroundImage: comment.profilePic.isNotEmpty
                ? NetworkImage(comment.profilePic)
                : null,
            child: comment.profilePic.isEmpty
                ? Text(
                    comment.username.isNotEmpty
                        ? comment.username[0].toUpperCase()
                        : '?',
                    style: const TextStyle(color: Colors.white),
                  )
                : null,
          ),

          const SizedBox(width: 10),

          // Username aur comment text show hota hai.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  comment.username,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  comment.text,
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),

          // Delete option sirf comment ke owner ko nazar aayega.
          if (isOwner)
            IconButton(
              onPressed: () => deleteComment(context),
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.red,
                size: 20,
              ),
            ),
        ],
      ),
    );
  }
}
