
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import 'package:instagram/screens/saved_posts_screen.dart';
import 'package:instagram/screens/followers_screen.dart';
import 'package:instagram/screens/following_screen.dart';
import 'package:instagram/screens/edit_profile_screen.dart';
import 'package:instagram/widgets/follow_button.dart';
import 'package:instagram/providers/user_provider.dart';

class ProfileScreen extends StatelessWidget {
  final String? uid;

  const ProfileScreen({
    super.key,
    this.uid,
  });

  // Profile screen ke common colors.
  static const Color backgroundColor = Colors.black;
  static const Color cardColor = Color(0xFF262626);
  static const Color accentColor = Color(0xFF0095F6);

  // Logout se pehle user se confirmation lena.
  Future<void> confirmLogout(BuildContext context) async {
    final bool? shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          title: const Text(
            'Logout',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Are you sure you want to logout?',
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
                'Logout',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true || !context.mounted) return;

    try {
      await FirebaseAuth.instance.signOut();

      // Logout ke baad Provider se purana user data clear karna.
      // Is se previous account ka data memory mein nahi rahega.
      Provider.of<UserProvider>(
        context,
        listen: false,
      ).clearUser();

      // Logout ke baad purani navigation routes clear karna.
      if (context.mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logout failed: $error'),
        ),
      );
    }
  }

  // Profile statistics ki reusable styling.
  Widget profileCount(int count, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$count',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  // Profile action button ki common styling.
  Widget profileActionButton({
    required String title,
    required VoidCallback onPressed,
    IconData? icon,
  }) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: icon != null
          ? Icon(icon, size: 17, color: Colors.white)
          : const SizedBox.shrink(),
      label: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
      style: OutlinedButton.styleFrom(
        backgroundColor: cardColor,
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(9),
        ),
      ),
    );
  }

  // Profile picture ki reusable UI.
  // Image load hone tak indicator aur fail hone par initial show hoga.
  Widget buildProfileAvatar({
    required String username,
    required String photoUrl,
  }) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            Color(0xFFFFB347),
            Color(0xFFFF5F6D),
            Color(0xFFC13584),
            Color(0xFF833AB4),
          ],
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: backgroundColor,
        ),
        child: CircleAvatar(
          radius: 43,
          backgroundColor: Colors.grey[800],
          child: ClipOval(
            child: photoUrl.isEmpty
                ? _buildAvatarInitial(username)
                : Image.network(
                    photoUrl,
                    width: 86,
                    height: 86,
                    fit: BoxFit.cover,

                    // Image load hone tak progress indicator.
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;

                      return const SizedBox(
                        width: 86,
                        height: 86,
                        child: Center(
                          child: SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: accentColor,
                            ),
                          ),
                        ),
                      );
                    },

                    // Image fail hone par username ka initial show karna.
                    errorBuilder: (context, error, stackTrace) {
                      debugPrint('Profile image failed: $error');
                      return _buildAvatarInitial(username);
                    },
                  ),
          ),
        ),
      ),
    );
  }

  // Empty ya broken profile image ke liye initial show karna.
  Widget _buildAvatarInitial(String username) {
    return Center(
      child: Text(
        username.isNotEmpty ? username[0].toUpperCase() : '?',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // Profile grid image ke liye loading aur error UI.
  Widget buildPostGridImage(String imageUrl) {
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;

        return Container(
          color: cardColor,
          child: const Center(
            child: SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: accentColor,
              ),
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: cardColor,
          child: const Center(
            child: Icon(
              Icons.broken_image_outlined,
              color: Colors.grey,
              size: 28,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser?.uid;

    if (currentUid == null) {
      return const Scaffold(
        backgroundColor: backgroundColor,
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
      backgroundColor: backgroundColor,
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: userStream,
        builder: (context, userSnapshot) {
          if (userSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: accentColor,
              ),
            );
          }

          if (userSnapshot.hasError) {
            return const Center(
              child: Text(
                'Unable to load profile',
                style: TextStyle(color: Colors.white),
              ),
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
          final bio = userData['bio'] ?? '';

          final followers = List<String>.from(
            userData['followers'] ?? [],
          );

          final followings = List<String>.from(
            userData['followings'] ?? [],
          );

          return CustomScrollView(
            slivers: [
              // Cleaner pinned profile AppBar.
              SliverAppBar(
                backgroundColor: backgroundColor,
                pinned: true,
                elevation: 0,
                scrolledUnderElevation: 0,
                title: Text(
                  username,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 19,
                  ),
                ),
                actions: [
                  if (isOwnProfile)
                    IconButton(
                      tooltip: 'Logout',
                      onPressed: () => confirmLogout(context),
                      icon: const Icon(
                        Icons.logout,
                        color: Colors.white,
                      ),
                    ),
                ],
              ),

              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: 18),

                    // Profile picture aur statistics ko ek row mein show karna.
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Row(
                        children: [
                          buildProfileAvatar(
                            username: username,
                            photoUrl: photoUrl,
                          ),
                          const SizedBox(width: 22),
                          Expanded(
                            child: StreamBuilder<
                                QuerySnapshot<Map<String, dynamic>>>(
                              stream: postsStream,
                              builder: (context, postSnapshot) {
                                final count =
                                    postSnapshot.data?.docs.length ?? 0;

                                return Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    profileCount(count, 'Posts'),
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
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 17),

                    // Full name aur bio show karna.
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              fullname,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (bio.isNotEmpty) ...[
                              const SizedBox(height: 5),
                              Text(
                                bio,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 17),

                    // Own profile ke liye Edit Profile aur Saved Posts.
                    // Other profile ke liye Follow button.
                    if (isOwnProfile)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: profileActionButton(
                                title: 'Edit Profile',
                                icon: Icons.edit_outlined,
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const EditProfileScreen(),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: profileActionButton(
                                title: 'Saved Posts',
                                icon: Icons.bookmark_border,
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const SavedPostsScreen(),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: FollowButton(targetUid: profileUid),
                      ),

                    const SizedBox(height: 18),

                    const Divider(
                      color: Color(0xFF292929),
                      height: 1,
                    ),

                    // Posts grid section heading.
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 13),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.grid_on,
                            color: Colors.white,
                            size: 19,
                          ),
                          SizedBox(width: 7),
                          Text(
                            'POSTS',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // User ki posts ko 3-column grid mein show karna.
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: postsStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(30),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: accentColor,
                          ),
                        ),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(25),
                        child: Center(
                          child: Text(
                            'Unable to load posts',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ),
                      ),
                    );
                  }

                  final posts = snapshot.data?.docs ?? [];

                  if (posts.isEmpty) {
                    return SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 45),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.camera_alt_outlined,
                              color: Colors.white,
                              size: 45,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'No Posts Yet',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              isOwnProfile
                                  ? 'Share your first photo with the world.'
                                  : 'This user has not shared any posts.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          ],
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

                          return buildPostGridImage(
                            post['postUrl'] ?? '',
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
}
