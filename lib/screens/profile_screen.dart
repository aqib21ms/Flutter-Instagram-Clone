
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:instagram/screens/saved_posts_screen.dart';
import 'package:instagram/screens/followers_screen.dart';
import 'package:instagram/screens/following_screen.dart';
import 'package:instagram/widgets/follow_button.dart';

class ProfileScreen extends StatelessWidget {
  final String? uid;

  const ProfileScreen({
    super.key,
    this.uid,
  });

  @override
  Widget build(BuildContext context) {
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

    final String profileUid = uid ?? currentUid;
    final bool isOwnProfile = profileUid == currentUid;

    final userStream = FirebaseFirestore.instance
        .collection('users')
        .doc(profileUid)
        .snapshots();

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

          final userData = userSnapshot.data!.data()!;

          final username = userData['username'] ?? '';
          final fullname = userData['fullname'] ?? '';
          final photoUrl = userData['photoUrl'] ?? '';

          // KYUN: Firestore se followers aur followings ki IDs
          // read kar rahe hain taake unki exact count show ho.
          final followers = List<String>.from(
            userData['followers'] ?? [],
          );

          final followings = List<String>.from(
            userData['followings'] ?? [],
          );

          return CustomScrollView(
            slivers: [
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
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: 20),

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

                    Text(
                      fullname,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // KYUN: Posts ki count real-time show karne ke liye.
                        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                          stream: postsStream,
                          builder: (context, postSnapshot) {
                            final count =
                                postSnapshot.data?.docs.length ?? 0;

                            return profileCount(count, 'Posts');
                          },
                        ),

                        // KYUN: Followers count click karne par
                        // FollowersScreen open hogi.
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    FollowersScreen(uid: profileUid),
                              ),
                            );
                          },
                          child: profileCount(
                            followers.length,
                            'Followers',
                          ),
                        ),

                        // KYUN: Following count click karne par
                        // FollowingScreen open hogi.
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    FollowingScreen(uid: profileUid),
                              ),
                            );
                          },
                          child: profileCount(
                            followings.length,
                            'Following',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // KYUN: Apni profile par Saved Posts button
                    // aur doosre user ki profile par FollowButton show hoga.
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
                    else
                      FollowButton(targetUid: profileUid),

                    const SizedBox(height: 20),

                    const Divider(color: Colors.grey),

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

              // KYUN: User ki posts ko 3-column grid mein show karne ke liye.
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

  // KYUN: Posts, Followers aur Following ki count ko
  // ek jaisi styling mein show karne ke liye.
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
