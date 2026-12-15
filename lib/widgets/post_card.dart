
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:instagram/screens/comments_screen.dart';
import 'package:instagram/screens/profile_screen.dart';

class PostCard extends StatefulWidget {
  final String postId;
  final String uid;
  final String username;
  final String initial;
  final String imageUrl;
  final List<String> likedBy;
  final String caption;

  const PostCard({
    super.key,
    required this.postId,
    required this.uid,
    required this.username,
    required this.initial,
    required this.imageUrl,
    required this.likedBy,
    required this.caption,
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool isSaveLoading = false;
  bool isLikeLoading = false;
  bool isSaved = false;

  String get currentUid => FirebaseAuth.instance.currentUser!.uid;

  bool get isLiked => widget.likedBy.contains(currentUid);

  DocumentReference<Map<String, dynamic>> get userRef =>
      FirebaseFirestore.instance.collection('users').doc(currentUid);

  // NEW: Post ke owner ki profile open karne ka function.
  // KYUN: Username aur profile picture dono se profile open hogi.
  void openUserProfile() {
    if (widget.uid.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfileScreen(uid: widget.uid),
      ),
    );
  }

  // Like aur Unlike ko Firestore mein save karne ka function.
  Future<void> toggleLike() async {
    if (isLikeLoading) return;

    setState(() {
      isLikeLoading = true;
    });

    try {
      final postRef = FirebaseFirestore.instance
          .collection('posts')
          .doc(widget.postId);

      if (isLiked) {
        await postRef.update({
          'likes': FieldValue.arrayRemove([currentUid]),
        });
      } else {
        await postRef.update({
          'likes': FieldValue.arrayUnion([currentUid]),
        });
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Like update failed: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLikeLoading = false;
        });
      }
    }
  }

  // Firebase mein post Save aur Unsave karne ka function.
  Future<void> toggleSave() async {
    if (isSaveLoading) return;

    setState(() {
      isSaveLoading = true;
    });

    try {
      final userSnapshot = await userRef.get();

      final List<String> savedPosts = List<String>.from(
        userSnapshot.data()?['savedPosts'] ?? [],
      );

      if (savedPosts.contains(widget.postId)) {
        await userRef.update({
          'savedPosts': FieldValue.arrayRemove([widget.postId]),
        });

        if (mounted) {
          setState(() {
            isSaved = false;
          });
        }
      } else {
        await userRef.set({
          'savedPosts': FieldValue.arrayUnion([widget.postId]),
        }, SetOptions(merge: true));

        if (mounted) {
          setState(() {
            isSaved = true;
          });
        }
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Save update failed: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isSaveLoading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    loadSavedStatus();
  }

  // Check karna ke current post pehle se saved hai ya nahi.
  Future<void> loadSavedStatus() async {
    try {
      final userSnapshot = await userRef.get();

      final List<String> savedPosts = List<String>.from(
        userSnapshot.data()?['savedPosts'] ?? [],
      );

      if (mounted) {
        setState(() {
          isSaved = savedPosts.contains(widget.postId);
        });
      }
    } catch (error) {
      debugPrint('Saved status loading failed: $error');
    }
  }

  // Comments Screen open karna.
  void openCommentsScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CommentsScreen(
          postId: widget.postId,
        ),
      ),
    );
  }

  // Firebase se comments ka real-time count lena.
  Stream<int> getCommentsCount() {
    return FirebaseFirestore.instance
        .collection('posts')
        .doc(widget.postId)
        .collection('comments')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // UPDATED: Profile picture par click karne se
        // post owner ki ProfileScreen open hogi.
        ListTile(
          leading: GestureDetector(
            onTap: openUserProfile,
            child: CircleAvatar(
              backgroundColor: Colors.grey[800],
              child: Text(
                widget.initial,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),

          // UPDATED: Username bhi clickable hai.
          title: GestureDetector(
            onTap: openUserProfile,
            child: Text(
              widget.username,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          trailing: IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.more_vert,
              color: Colors.white,
            ),
          ),
        ),

        // Post image.
        Image.network(
          widget.imageUrl,
          width: double.infinity,
          height: 350,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              height: 350,
              color: Colors.grey[900],
              child: const Center(
                child: Icon(
                  Icons.broken_image,
                  color: Colors.white,
                  size: 40,
                ),
              ),
            );
          },
        ),

        // Like, Comment, Share aur Save buttons.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              IconButton(
                onPressed: isLikeLoading ? null : toggleLike,
                icon: Icon(
                  isLiked ? Icons.favorite : Icons.favorite_border,
                  color: isLiked ? Colors.red : Colors.white,
                ),
              ),

              IconButton(
                onPressed: openCommentsScreen,
                icon: const Icon(
                  Icons.mode_comment_outlined,
                  color: Colors.white,
                ),
              ),

              IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.send_outlined,
                  color: Colors.white,
                ),
              ),

              const Spacer(),

              IconButton(
                onPressed: isSaveLoading ? null : toggleSave,
                icon: Icon(
                  isSaved ? Icons.bookmark : Icons.bookmark_border,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),

        // Total likes show karna.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            '${widget.likedBy.length} likes',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        // Real-time comments count.
        StreamBuilder<int>(
          stream: getCommentsCount(),
          builder: (context, snapshot) {
            final count = snapshot.data ?? 0;

            if (count == 0) {
              return const SizedBox.shrink();
            }

            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 5,
              ),
              child: GestureDetector(
                onTap: openCommentsScreen,
                child: Text(
                  'View all $count comments',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
              ),
            );
          },
        ),

        // Post caption.
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 5, 12, 15),
          child: Text(
            '${widget.username} ${widget.caption}',
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }
}
