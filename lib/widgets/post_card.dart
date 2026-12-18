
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

  // Delete aur Edit operations ke loading controls.
  bool isDeleteLoading = false;
  bool isCaptionLoading = false;

  String get currentUid => FirebaseAuth.instance.currentUser!.uid;

  bool get isLiked => widget.likedBy.contains(currentUid);

  DocumentReference<Map<String, dynamic>> get userRef =>
      FirebaseFirestore.instance.collection('users').doc(currentUid);

  // Post owner ki latest profile information ka real-time stream.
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

  // Delete se pehle user se confirmation lena.
  Future<void> confirmDeletePost() async {
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Post'),
          content: const Text(
            'Are you sure you want to delete this post? '
            'This action cannot be undone.',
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

  // NEW: Existing caption ko edit karne ke liye dialog open karna.
  Future<void> editCaption() async {
    if (isCaptionLoading) return;

    // Existing caption TextField mein load karna.
    final captionController = TextEditingController(
      text: widget.caption,
    );

    // Dialog se updated caption receive karna.
    final String? newCaption = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Caption'),
          content: TextField(
            controller: captionController,
            maxLines: 5,
            minLines: 1,
            maxLength: 2200,
            decoration: const InputDecoration(
              hintText: 'Write your caption...',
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

    // Dialog band hone ke baad controller dispose karna.
    captionController.dispose();

    if (newCaption == null || !mounted) return;

    // Empty caption allow nahi karni.
    if (newCaption.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Caption cannot be empty.'),
        ),
      );
      return;
    }

    // Agar caption change nahi hui to update ki zaroorat nahi.
    if (newCaption == widget.caption.trim()) return;

    setState(() {
      isCaptionLoading = true;
    });

    try {
      // PostMethods ke through Firestore mein caption update karna.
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

  @override
  Widget build(BuildContext context) {
    // Post owner ki latest information fetch karna.
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: postOwnerStream,
      builder: (context, userSnapshot) {
        final userData = userSnapshot.data?.data();

        // Latest username aur photo URL use karna.
        final latestUsername =
            userData?['username'] ?? widget.username;

        final latestPhotoUrl = userData?['photoUrl'] ?? '';

        final latestInitial = latestUsername.isNotEmpty
            ? latestUsername[0].toUpperCase()
            : '?';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Updated profile picture aur username.
            ListTile(
              leading: GestureDetector(
                onTap: openUserProfile,
                child: CircleAvatar(
                  backgroundColor: Colors.grey[800],
                  backgroundImage: latestPhotoUrl.isNotEmpty
                      ? NetworkImage(latestPhotoUrl)
                      : null,
                  child: latestPhotoUrl.isEmpty
                      ? Text(
                          latestInitial,
                          style: const TextStyle(color: Colors.white),
                        )
                      : null,
                ),
              ),

              // Latest username par click karne se profile open hogi.
              title: GestureDetector(
                onTap: openUserProfile,
                child: Text(
                  latestUsername,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // Delete aur Edit Caption options sirf owner ko show karna.
              trailing: widget.uid == currentUid
                  ? PopupMenuButton<String>(
                      icon: const Icon(
                        Icons.more_vert,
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
                              Text('Edit Caption'),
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
                              Text('Delete Post'),
                            ],
                          ),
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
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

            // Caption show karna.
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 5, 12, 15),
              child: Text(
                '$latestUsername ${widget.caption}',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}
