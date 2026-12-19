
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FollowersScreen extends StatelessWidget {
  // Jis user ki followers list dekhni hai uski UID.
  final String uid;

  const FollowersScreen({
    super.key,
    required this.uid,
  });

  // Ye helper loading, error aur empty messages ko consistent design dega.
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
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            );
          }

          if (snapshot.hasError) {
            return buildMessage(
              icon: Icons.error_outline,
              message: 'Something went wrong',
              subtitle: 'Could not load followers. Please try again.',
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return buildMessage(
              icon: Icons.person_off_outlined,
              message: 'User not found',
            );
          }

          // Firestore se followers ki UID list lena.
          final userData = snapshot.data!.data()!;
          final List<String> followers = List<String>.from(
            userData['followers'] ?? [],
          );

          if (followers.isEmpty) {
            return buildMessage(
              icon: Icons.people_outline,
              message: 'No followers yet',
              subtitle: 'When people follow this account, they will appear here.',
            );
          }

          // Har follower ki details show karna.
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: followers.length,
            itemBuilder: (context, index) {
              final followerUid = followers[index];

              return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .doc(followerUid)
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

                  if (!userSnapshot.hasData ||
                      !userSnapshot.data!.exists) {
                    return const SizedBox.shrink();
                  }

                  // Follower ka data lena.
                  final followerData = userSnapshot.data!.data()!;

                  final username = followerData['username'] ?? '';
                  final fullname = followerData['fullname'] ?? '';
                  final photoUrl = followerData['photoUrl'] ?? '';

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 5,
                    ),

                    // Profile picture aur fallback initial.
                    leading: CircleAvatar(
                      radius: 25,
                      backgroundColor: const Color(0xFF262626),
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
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            )
                          : null,
                    ),

                    // Username ko prominent show karna.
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
