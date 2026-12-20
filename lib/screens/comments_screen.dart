
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:instagram/models/comment.dart';
import 'package:instagram/providers/user_provider.dart';
import 'package:instagram/resources/comment_methods.dart';
import 'package:instagram/widgets/comment_card.dart';

class CommentsScreen extends StatefulWidget {
  final String postId;

  const CommentsScreen({
    super.key,
    required this.postId,
  });

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  // Comment likhne ke liye controller.
  final TextEditingController commentController =
      TextEditingController();

  bool isLoading = false;

  // Firebase mein comment upload karna aur errors handle karna.
  Future<void> addComment() async {
    if (commentController.text.trim().isEmpty || isLoading) {
      return;
    }

    // Current logged-in user ki information Provider se lena.
    final user = Provider.of<UserProvider>(
      context,
      listen: false,
    ).user;

    // User information available na ho to app crash hone se bachana.
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User information not available. Please login again.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // Comment ko Firebase mein upload karna.
      final result = await CommentMethods().postComment(
        postId: widget.postId,
        text: commentController.text.trim(),
        username: user.username,
        profilePic: user.photoUrl,
      );

      if (!mounted) return;

      if (result == 'success') {
        commentController.clear();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } catch (error) {
      // Unexpected upload error ko handle karna.
      debugPrint('Add comment screen error: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to post comment. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      // Upload complete hone par loading state remove karna.
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Loading, error aur empty states ke liye reusable UI.
  Widget buildMessage({
    required IconData icon,
    required String title,
    required String subtitle,
    bool isLoading = false,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isLoading)
            const CircularProgressIndicator(
              color: Colors.blue,
            )
          else
            Icon(
              icon,
              color: Colors.grey,
              size: 55,
            ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // Screen close hone par controller dispose karna.
  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      // Clean AppBar design.
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const Text(
          'Comments',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: Colors.grey.shade900,
            height: 1,
          ),
        ),
      ),

      body: Column(
        children: [
          // Firebase se comments real-time receive karna.
          Expanded(
            child: StreamBuilder(
              stream: CommentMethods().getComments(widget.postId),
              builder: (context, snapshot) {
                // Firestore stream error handle karna.
                if (snapshot.hasError) {
                  return buildMessage(
                    icon: Icons.wifi_off_rounded,
                    title: 'Something went wrong',
                    subtitle: 'Unable to load comments.',
                  );
                }

                // Comments load hone tak progress indicator show karna.
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return buildMessage(
                    icon: Icons.comment_outlined,
                    title: 'Loading comments',
                    subtitle: 'Please wait...',
                    isLoading: true,
                  );
                }

                if (!snapshot.hasData ||
                    snapshot.data!.docs.isEmpty) {
                  return buildMessage(
                    icon: Icons.chat_bubble_outline,
                    title: 'No comments yet',
                    subtitle: 'Be the first one to comment!',
                  );
                }

                final commentDocs = snapshot.data!.docs;

                // Valid comments ko alag list mein collect karna.
                final List<CommentModel> validComments = [];

                // Har comment document ko independently parse karna.
                for (final doc in commentDocs) {
                  try {
                    final comment = CommentModel.fromJson({
                      ...doc.data(),
                      'commentId': doc.id,
                    });

                    validComments.add(comment);
                  } catch (error) {
                    // Ek invalid comment ki wajah se poori list crash nahi hogi.
                    debugPrint(
                      'Unable to load comment ${doc.id}: $error',
                    );
                  }
                }

                // Agar tamam documents invalid hon to empty state show karna.
                if (validComments.isEmpty) {
                  return buildMessage(
                    icon: Icons.chat_bubble_outline,
                    title: 'No comments available',
                    subtitle: 'There are no valid comments to display.',
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(
                    top: 8,
                    bottom: 12,
                  ),
                  itemCount: validComments.length,
                  itemBuilder: (context, index) {
                    return CommentCard(
                      comment: validComments[index],
                      postId: widget.postId,
                    );
                  },
                );
              },
            ),
          ),

          // Bottom comment input section.
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border(
                  top: BorderSide(
                    color: Colors.grey.shade900,
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Rounded comment text field.
                  Expanded(
                    child: TextField(
                      controller: commentController,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) {
                        if (!isLoading) addComment();
                      },
                      decoration: InputDecoration(
                        hintText: 'Write a comment...',
                        hintStyle: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                        filled: true,
                        fillColor: const Color(0xFF1E1E1E),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: const BorderSide(
                            color: Colors.blue,
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Circular send button with loading indicator.
                  Container(
                    height: 44,
                    width: 44,
                    decoration: BoxDecoration(
                      color: isLoading
                          ? Colors.blue.withValues(alpha: 0.5)
                          : Colors.blue,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: isLoading ? null : addComment,
                      tooltip: 'Send comment',
                      icon: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.send_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
