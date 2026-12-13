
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

  // Firebase mein comment upload karne ka function.
  Future<void> addComment() async {
    if (commentController.text.trim().isEmpty) return;

    // Current logged-in user ki information Provider se milegi.
    final user = Provider.of<UserProvider>(
      context,
      listen: false,
    ).user!;

    setState(() {
      isLoading = true;
    });

    final result = await CommentMethods().postComment(
      postId: widget.postId,
      text: commentController.text.trim(),
      username: user.username,
      profilePic: user.photoUrl,
    );

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    if (result == 'success') {
      commentController.clear();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result)),
      );
    }
  }

  @override
  void dispose() {
    // Screen close hone par controller dispose karna zaroori hai.
    commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      // Screen ka title.
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          'Comments',
          style: TextStyle(color: Colors.white),
        ),
      ),

      body: Column(
        children: [
          // Firebase se comments real-time receive honge.
          Expanded(
            child: StreamBuilder(
              stream: CommentMethods().getComments(widget.postId),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Colors.white,
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return const Center(
                    child: Text(
                      'Error loading comments',
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }

                if (!snapshot.hasData ||
                    snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'No comments yet',
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }

                final comments = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: comments.length,
                  itemBuilder: (context, index) {
                    final comment = CommentModel.fromJson(
                      comments[index].data(),
                    );

                    return CommentCard(
                      comment: comment,
                      postId: widget.postId,
                    );
                  },
                );
              },
            ),
          ),

          // Neeche comment likhne aur send karne ka section.
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: commentController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Write a comment...',
                        hintStyle: const TextStyle(
                          color: Colors.grey,
                        ),
                        filled: true,
                        fillColor: Colors.grey[900],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding:
                            const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Send button.
                  IconButton(
                    onPressed: isLoading ? null : addComment,
                    icon: isLoading
                        ? const CircularProgressIndicator(
                            color: Colors.blue,
                          )
                        : const Icon(
                            Icons.send,
                            color: Colors.blue,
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
