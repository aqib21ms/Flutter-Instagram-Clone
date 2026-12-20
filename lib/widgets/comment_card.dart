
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

  // Profile picture unavailable hone par username ka initial show karna.
  Widget buildAvatarFallback() {
    return Center(
      child: Text(
        comment.username.isNotEmpty
            ? comment.username[0].toUpperCase()
            : '?',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // Reusable avatar mein loading aur error handling add karna.
  Widget buildAvatar() {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white24,
          width: 1,
        ),
      ),
      child: CircleAvatar(
        radius: 18,
        backgroundColor: const Color(0xFF262626),
        child: ClipOval(
          child: comment.profilePic.isEmpty
              ? buildAvatarFallback()
              : Image.network(
                  comment.profilePic,
                  width: 36,
                  height: 36,
                  fit: BoxFit.cover,
                  loadingBuilder: (
                    context,
                    child,
                    loadingProgress,
                  ) {
                    if (loadingProgress == null) {
                      return child;
                    }

                    return const Center(
                      child: SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return buildAvatarFallback();
                  },
                ),
        ),
      ),
    );
  }

  // Comment owner ke liye delete menu show karna.
  Widget buildDeleteMenu(BuildContext context) {
    return PopupMenuButton<String>(
      color: const Color(0xFF262626),
      icon: const Icon(
        Icons.more_horiz,
        color: Colors.white54,
        size: 21,
      ),
      onSelected: (value) {
        if (value == 'delete') {
          deleteComment(context);
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem<String>(
          value: 'delete',
          child: Row(
            children: [
              Icon(
                Icons.delete_outline,
                color: Colors.redAccent,
                size: 19,
              ),
              SizedBox(width: 10),
              Text(
                'Delete',
                style: TextStyle(
                  color: Colors.redAccent,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User ki profile picture ya initial show karna.
          buildAvatar(),

          const SizedBox(width: 12),

          // Username aur comment ko separate styling dena.
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    comment.username,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    comment.text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Delete menu sirf comment ke owner ko nazar aayega.
          if (isOwner)
            SizedBox(
              height: 36,
              width: 36,
              child: buildDeleteMenu(context),
            ),
        ],
      ),
    );
  }
}
