
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FollowingScreen extends StatelessWidget {
  final String uid;

  const FollowingScreen({
    super.key,
    required this.uid,
  });

  // Loading, error aur empty states ke liye common widget.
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

  // Profile image load na hone par username ka initial show karna.
  Widget buildProfileAvatar({
    required String username,
    required String photoUrl,
  }) {
    return ClipOval(
      child: Container(
        width: 50,
        height: 50,
        color: const Color(0xFF262626),
        child: photoUrl.isNotEmpty
            ? Image.network(
                photoUrl,
                width: 50,
                height: 50,
                fit: BoxFit.cover,

                // Image load hone tak placeholder show karna.
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) {
                    return child;
                  }

                  return const Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    ),
                  );
                },

                // Network image fail hone par initial show karna.
                errorBuilder: (context, error, stackTrace) {
                  return buildAvatarInitial(username);
                },
              )
            : buildAvatarInitial(username),
      ),
    );
  }

  // Username ka first letter avatar mein show karna.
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
    // Current user ki following list Firebase se real-time update hogi.
    final followingStream = FirebaseFirestore.instance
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
          'Following',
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

      // Firebase se following users ki UID list lena.
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: followingStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            );
          }

          // Firestore stream error handle karna.
          if (snapshot.hasError) {
            debugPrint(
              'Following stream error: ${snapshot.error}',
            );

            return buildMessage(
              icon: Icons.error_outline,
              message: 'Something went wrong',
              subtitle: 'Could not load following. Please try again.',
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return buildMessage(
              icon: Icons.person_off_outlined,
              message: 'User not found',
            );
          }

          // User document safely read karna.
          final userData = snapshot.data!.data();

          if (userData == null) {
            return buildMessage(
              icon: Icons.error_outline,
              message: 'User data unavailable',
            );
          }

          // Following list mein sirf valid String UIDs rakhna.
          final List<String> followings =
              (userData['followings'] is List)
                  ? (userData['followings'] as List)
                      .whereType<String>()
                      .where((id) => id.isNotEmpty)
                      .toSet()
                      .toList()
                  : [];

          if (followings.isEmpty) {
            return buildMessage(
              icon: Icons.people_outline,
              message: 'Not following anyone yet',
              subtitle: 'People you follow will appear here.',
            );
          }

          // Har following user ki profile details fetch karna.
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: followings.length,
            itemBuilder: (context, index) {
              final followingUid = followings[index];

              return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .doc(followingUid)
                    .get(),
                builder: (context, userSnapshot) {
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

                  // Individual following user's fetch error handle karna.
                  if (userSnapshot.hasError) {
                    debugPrint(
                      'Following user fetch error: ${userSnapshot.error}',
                    );

                    return const SizedBox.shrink();
                  }

                  if (!userSnapshot.hasData ||
                      !userSnapshot.data!.exists) {
                    return const SizedBox.shrink();
                  }

                  // Following user ka data safely lena.
                  final followingData = userSnapshot.data!.data();

                  if (followingData == null) {
                    return const SizedBox.shrink();
                  }

                  // Firestore fields ka type check karna.
                  final username =
                      followingData['username'] is String
                          ? followingData['username'] as String
                          : '';

                  final fullname =
                      followingData['fullname'] is String
                          ? followingData['fullname'] as String
                          : '';

                  final photoUrl =
                      followingData['photoUrl'] is String
                          ? followingData['photoUrl'] as String
                          : '';

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 5,
                    ),

                    // Network image aur fallback avatar show karna.
                    leading: buildProfileAvatar(
                      username: username,
                      photoUrl: photoUrl,
                    ),

                    // Username prominent show karna.
                    title: Text(
                      username,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),

                    // Full name secondary text ke taur par show karna.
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
