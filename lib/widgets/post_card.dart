
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:instagram/screens/comments_screen.dart';
import 'package:instagram/screens/profile_screen.dart';
import 'package:instagram/resources/post_methods.dart';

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

  bool isDeleteLoading = false;
  bool isCaptionLoading = false;

  String get currentUid => FirebaseAuth.instance.currentUser!.uid;

  bool get isLiked => widget.likedBy.contains(currentUid);

  DocumentReference<Map<String, dynamic>> get userRef =>
      FirebaseFirestore.instance.collection('users').doc(currentUid);

  // Post owner ki latest profile information real-time fetch karna.
  Stream<DocumentSnapshot<Map<String, dynamic>>> get postOwnerStream {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(widget.uid)
        .snapshots();
  }

  // Post owner ki profile open karna.
  void openUserProfile() {
    if (widget.uid.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfileScreen(uid: widget.uid),
      ),
    );
  }

  // Username ka initial show karne ke liye reusable widget.
  // Isay empty URL aur failed image dono situations mein use karenge.
  Widget buildProfileInitial(String initial) {
    return Center(
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // Profile picture ke liye loading aur error handling.
  // Image fail hone par username ka initial show hoga.
  Widget buildProfileAvatar(String photoUrl, String initial) {
    return GestureDetector(
      onTap: openUserProfile,
      child: CircleAvatar(
        radius: 19,
        backgroundColor: Colors.grey[800],
        child: photoUrl.isEmpty
            ? buildProfileInitial(initial)
            : ClipOval(
                child: Image.network(
                  photoUrl,
                  width: 38,
                  height: 38,
                  fit: BoxFit.cover,

                  // Image load hone tak progress indicator show karna.
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) {
                      return child;
                    }

                    return const SizedBox(
                      width: 38,
                      height: 38,
                      child: Center(
                        child: SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 1.5,
                          ),
                        ),
                      ),
                    );
                  },

                  // Image load fail hone par username ka initial show karna.
                  errorBuilder: (context, error, stackTrace) {
                    debugPrint(
                      'Profile image loading failed: $error',
                    );

                    return SizedBox(
                      width: 38,
                      height: 38,
                      child: buildProfileInitial(initial),
                    );
                  },
                ),
              ),
      ),
    );
  }

  // Like aur Unlike Firestore mein save karna.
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

  // Firebase mein post Save aur Unsave karna.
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

  // Delete se pehle confirmation lena.
  Future<void> confirmDeletePost() async {
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF262626),
          title: const Text(
            'Delete Post',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Are you sure you want to delete this post? '
            'This action cannot be undone.',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !mounted) return;

    await deletePost();
  }

  // PostMethods ke through Firebase se post delete karna.
  Future<void> deletePost() async {
    if (isDeleteLoading) return;

    setState(() {
      isDeleteLoading = true;
    });

    try {
      await PostMethods().deletePost(widget.postId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Post deleted successfully.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Post deletion failed: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isDeleteLoading = false;
        });
      }
    }
  }

  // Existing caption edit karne ke liye dialog open karna.
  Future<void> editCaption() async {
    if (isCaptionLoading) return;

    final captionController = TextEditingController(
      text: widget.caption,
    );

    final String? newCaption = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF262626),
          title: const Text(
            'Edit Caption',
            style: TextStyle(color: Colors.white),
          ),
          content: TextField(
            controller: captionController,
            maxLines: 5,
            minLines: 1,
            maxLength: 2200,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'Write your caption...',
              hintStyle: TextStyle(color: Colors.grey),
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  captionController.text.trim(),
                );
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    captionController.dispose();

    if (newCaption == null || !mounted) return;

    if (newCaption.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Caption cannot be empty.'),
        ),
      );
      return;
    }

    if (newCaption == widget.caption.trim()) return;

    setState(() {
      isCaptionLoading = true;
    });

    try {
      await PostMethods().updatePostCaption(
        postId: widget.postId,
        newCaption: newCaption,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Caption updated successfully.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Caption update failed: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isCaptionLoading = false;
        });
      }
    }
  }

  // Reusable icon button: saare post actions ki styling consistent rakhna.
  Widget buildActionButton({
    required IconData icon,
    required VoidCallback? onPressed,
    Color color = Colors.white,
    double size = 27,
  }) {
    return IconButton(
      onPressed: onPressed,
      padding: const EdgeInsets.all(8),
      constraints: const BoxConstraints(
        minWidth: 42,
        minHeight: 42,
      ),
      visualDensity: VisualDensity.compact,
      icon: Icon(
        icon,
        color: color,
        size: size,
      ),
    );
  }

  // Post image ke liye loading aur error UI.
  Widget buildPostImage() {
    return Image.network(
      widget.imageUrl,
      width: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;

        return Container(
          height: 350,
          color: const Color(0xFF1C1C1C),
          child: Center(
            child: CircularProgressIndicator(
              color: Colors.blue,
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                  : null,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: 350,
          width: double.infinity,
          color: const Color(0xFF1C1C1C),
          child: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.broken_image_outlined,
                  color: Colors.grey,
                  size: 42,
                ),
                SizedBox(height: 8),
                Text(
                  'Unable to load image',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: postOwnerStream,
      builder: (context, userSnapshot) {
        final userData = userSnapshot.data?.data();

        final latestUsername =
            userData?['username'] ?? widget.username;

        final latestPhotoUrl = userData?['photoUrl'] ?? '';

        final latestInitial = latestUsername.isNotEmpty
            ? latestUsername[0].toUpperCase()
            : '?';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: profile picture, username aur owner menu.
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              child: Row(
                children: [
                  // Updated profile avatar with loading and error fallback.
                  buildProfileAvatar(
                    latestPhotoUrl,
                    latestInitial,
                  ),

                  const SizedBox(width: 11),
                  Expanded(
                    child: GestureDetector(
                      onTap: openUserProfile,
                      child: Text(
                        latestUsername,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),

                  // Edit/Delete menu sirf post owner ko show karna.
                  if (widget.uid == currentUid)
                    PopupMenuButton<String>(
                      color: const Color(0xFF262626),
                      icon: const Icon(
                        Icons.more_horiz,
                        color: Colors.white,
                      ),
                      onSelected: (value) {
                        if (value == 'edit') {
                          editCaption();
                        } else if (value == 'delete') {
                          confirmDeletePost();
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem<String>(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(
                                Icons.edit_outlined,
                                color: Colors.blue,
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Edit Caption',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuItem<String>(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Delete Post',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),

            // Main post image with loading and error handling.
            buildPostImage(),

            // Like, Comment, Share aur Save actions.
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 3,
              ),
              child: Row(
                children: [
                  buildActionButton(
                    icon: isLiked
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: isLiked ? Colors.red : Colors.white,
                    onPressed: isLikeLoading ? null : toggleLike,
                  ),
                  buildActionButton(
                    icon: Icons.mode_comment_outlined,
                    onPressed: openCommentsScreen,
                  ),
                  buildActionButton(
                    icon: Icons.send_outlined,
                    onPressed: () {},
                  ),
                  const Spacer(),
                  buildActionButton(
                    icon: isSaved
                        ? Icons.bookmark
                        : Icons.bookmark_border,
                    onPressed: isSaveLoading ? null : toggleSave,
                  ),
                ],
              ),
            ),

            // Likes count ko clear aur bold style mein show karna.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13),
              child: Text(
                '${widget.likedBy.length} likes',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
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
                  padding: const EdgeInsets.only(
                    left: 13,
                    right: 13,
                    top: 5,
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

            // Caption mein username bold aur caption normal show karna.
            Padding(
              padding: const EdgeInsets.fromLTRB(13, 7, 13, 15),
              child: RichText(
                text: TextSpan(
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                  children: [
                    TextSpan(
                      text: '$latestUsername ',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(
                      text: widget.caption,
                    ),
                  ],
                ),
              ),
            ),

            // Posts ke darmiyan subtle divider.
            const Divider(
              color: Color(0xFF292929),
              height: 1,
              thickness: 0.5,
            ),
          ],
        );
      },
    );
  }
}
