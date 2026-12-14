
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:instagram/screens/saved_posts_screen.dart';
import 'package:instagram/screens/followers_screen.dart';
import 'package:instagram/widgets/follow_button.dart';

class ProfileScreen extends StatelessWidget {
  // UID optional hai. Agar UID nahi di to current user ki profile open hogi.
  final String? uid;

  const ProfileScreen({
    super.key,
    this.uid,
  });

  @override
  Widget build(BuildContext context) {
    // Current logged-in user ki UID.
    final currentUid = FirebaseAuth.instance.currentUser?.uid;

    if (currentUid == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            'Please login first',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    // Check karna ke apni profile dekh rahe hain ya kisi doosre ki.
    final String profileUid = uid ?? currentUid;
    final bool isOwnProfile = profileUid == currentUid;

    // Selected user ka Firestore data live listen karna.
    final userStream = FirebaseFirestore.instance
        .collection('users')
        .doc(profileUid)
        .snapshots();

    // Selected user ki posts ki live stream.
    final postsStream = FirebaseFirestore.instance
        .collection('posts')
        .where('uid', isEqualTo: profileUid)
        .snapshots();

    return Scaffold(
      backgroundColor: Colors.black,

      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: userStream,
        builder: (context, userSnapshot) {

          if (userSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
            return const Center(
              child: Text(
                'User not found',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          // Firestore se selected user ka data lena.
          final userData = userSnapshot.data!.data()!;

          final username = userData['username'] ?? '';
          final fullname = userData['fullname'] ?? '';
          final photoUrl = userData['photoUrl'] ?? '';

          final followers = List<String>.from(
            userData['followers'] ?? [],
          );

          final followings = List<String>.from(
            userData['followings'] ?? [],
          );

          return CustomScrollView(
            slivers: [

              // Profile AppBar.
              SliverAppBar(
                backgroundColor: Colors.black,
                pinned: true,
                title: Text(
                  username,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // Profile information.
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    // Profile picture.
                    CircleAvatar(
                      radius: 45,
                      backgroundColor: Colors.grey,
                      backgroundImage: photoUrl.isNotEmpty
                          ? NetworkImage(photoUrl)
                          : null,
                      child: photoUrl.isEmpty
                          ? Text(
                              username.isNotEmpty
                                  ? username[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 30,
                              ),
                            )
                          : null,
                    ),

                    const SizedBox(height: 12),

                    // Full name.
                    Text(
                      fullname,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Posts, Followers aur Following counts.
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                          stream: postsStream,
                          builder: (context, postSnapshot) {
                            final count =
                                postSnapshot.data?.docs.length ?? 0;

                            return profileCount(count, 'Posts');
                          },
                        ),

                        // UPDATED: Followers count par click karne se list open hogi.
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => FollowersScreen(
                                  uid: profileUid,
                                ),
                              ),
                            );
                          },
                          child: profileCount(
                            followers.length,
                            'Followers',
                          ),
                        ),

                        profileCount(followings.length, 'Following'),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Apni profile par Saved Posts button.
                    if (isOwnProfile)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const SavedPostsScreen(),
                                ),
                              );
                            },
                            child: const Text(
                              'Saved Posts',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      )

                    // Doosre user ki profile par Follow Button.
                    else
                      FollowButton(targetUid: profileUid),

                    const SizedBox(height: 20),

                    const Divider(color: Colors.grey),

                    // Posts heading.
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Posts',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Selected user ki posts ka grid.
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: postsStream,
                builder: (context, snapshot) {

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SliverToBoxAdapter(
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                        ),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return const SliverToBoxAdapter(
                      child: Center(
                        child: Text(
                          'Unable to load posts',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    );
                  }

                  final posts = snapshot.data?.docs ?? [];

                  if (posts.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(
                          child: Text(
                            'No posts yet',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    );
                  }

                  return SliverPadding(
                    padding: const EdgeInsets.only(bottom: 20),
                    sliver: SliverGrid(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final post = posts[index].data();

                          return Image.network(
                            post['postUrl'] ?? '',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey,
                                child: const Icon(
                                  Icons.broken_image,
                                  color: Colors.white,
                                ),
                              );
                            },
                          );
                        },
                        childCount: posts.length,
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 2,
                        mainAxisSpacing: 2,
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  // Profile counts display karne ka reusable widget.
  Widget profileCount(int count, String label) {
    return Column(
      children: [
        Text(
          '$count',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white),
        ),
      ],
    );
  }
}
