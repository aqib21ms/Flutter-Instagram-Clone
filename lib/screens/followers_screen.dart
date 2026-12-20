
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FollowersScreen extends StatelessWidget {
  // Jis user ki followers list dekhni hai uski UID.
  final String uid;

  const FollowersScreen({
    super.key,
    required this.uid,
  });

  // Loading, error aur empty messages ke liye reusable UI.
  Widget buildMessage({
    required IconData icon,
    required String message,
    String? subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.grey, size: 55),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Profile image fail hone par username ka initial show karna.
  Widget buildProfileAvatar(String photoUrl, String username) {
    return CircleAvatar(
      radius: 25,
      backgroundColor: const Color(0xFF262626),
      child: photoUrl.isEmpty
          ? buildAvatarInitial(username)
          : ClipOval(
              child: Image.network(
                photoUrl,
                width: 50,
                height: 50,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) {
                    return child;
                  }

                  return const SizedBox(
                    height: 50,
                    width: 50,
                    child: Center(
                      child: SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 1.5,
                        ),
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  debugPrint('Follower profile image error: $error');
                  return buildAvatarInitial(username);
                },
              ),
            ),
    );
  }

  // Username ka initial display karna.
  Widget buildAvatarInitial(String username) {
    return Center(
      child: Text(
        username.isNotEmpty ? username[0].toUpperCase() : '?',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 17,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Selected user ka Firestore document live listen karna.
    final followersStream = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .snapshots();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Followers',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(0.5),
          child: Divider(
            height: 0.5,
            color: Color(0xFF262626),
          ),
        ),
      ),

      // Firebase se followers ki list lena.
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: followersStream,
        builder: (context, snapshot) {
          // Firestore stream error handle karna.
          if (snapshot.hasError) {
            return buildMessage(
              icon: Icons.error_outline,
              message: 'Something went wrong',
              subtitle: 'Could not load followers. Please try again.',
            );
          }

          // Data load hone tak loading show karna.
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return buildMessage(
              icon: Icons.person_off_outlined,
              message: 'User not found',
            );
          }

          // Firestore se user data safely lena.
          final userData = snapshot.data!.data();

          if (userData == null) {
            return buildMessage(
              icon: Icons.error_outline,
              message: 'Unable to read user data',
            );
          }

          // Followers list mein sirf valid String UIDs rakhna.
          final dynamic followersData = userData['followers'];

          final List<String> followers = followersData is List
              ? followersData.whereType<String>().toSet().toList()
              : [];

          if (followers.isEmpty) {
            return buildMessage(
              icon: Icons.people_outline,
              message: 'No followers yet',
              subtitle:
                  'When people follow this account, they will appear here.',
            );
          }

          // Har follower ki details show karna.
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: followers.length,
            itemBuilder: (context, index) {
              final followerUid = followers[index];

              return FutureBuilder<
                  DocumentSnapshot<Map<String, dynamic>>>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .doc(followerUid)
                    .get(),
                builder: (context, userSnapshot) {
                  // Individual follower fetch error handle karna.
                  if (userSnapshot.hasError) {
                    debugPrint(
                      'Follower fetch error ($followerUid): '
                      '${userSnapshot.error}',
                    );
                    return const SizedBox.shrink();
                  }

                  if (userSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const ListTile(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 5,
                      ),
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundColor: Color(0xFF262626),
                      ),
                      title: Text(
                        'Loading...',
                        style: TextStyle(color: Colors.grey),
                      ),
                    );
                  }

                  if (!userSnapshot.hasData ||
                      !userSnapshot.data!.exists) {
                    return const SizedBox.shrink();
                  }

                  // Follower ka data safely lena.
                  final followerData = userSnapshot.data!.data();

                  if (followerData == null) {
                    return const SizedBox.shrink();
                  }

                  final username = followerData['username'] is String
                      ? followerData['username'] as String
                      : '';

                  final fullname = followerData['fullname'] is String
                      ? followerData['fullname'] as String
                      : '';

                  final photoUrl = followerData['photoUrl'] is String
                      ? followerData['photoUrl'] as String
                      : '';

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 5,
                    ),

                    // Profile picture aur fallback initial.
                    leading: buildProfileAvatar(photoUrl, username),

                    // Username ko prominent show karna.
                    title: Text(
                      username.isNotEmpty ? username : 'Unknown user',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),

                    // Full name ko secondary text rakhna.
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        fullname,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
