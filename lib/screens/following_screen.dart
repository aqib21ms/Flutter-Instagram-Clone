
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FollowingScreen extends StatelessWidget {
  final String uid;

  const FollowingScreen({
    super.key,
    required this.uid,
  });

  // Ye helper loading, error aur empty states ko consistent design dega.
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

          if (snapshot.hasError) {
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

          // Following array se un users ki IDs milengi jinhein user follow karta hai.
          final userData = snapshot.data!.data()!;
          final List<String> followings = List<String>.from(
            userData['followings'] ?? [],
          );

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

                  if (!userSnapshot.hasData ||
                      !userSnapshot.data!.exists) {
                    return const SizedBox.shrink();
                  }

                  // Following user ka data lena.
                  final followingData = userSnapshot.data!.data()!;

                  final username = followingData['username'] ?? '';
                  final fullname = followingData['fullname'] ?? '';
                  final photoUrl = followingData['photoUrl'] ?? '';

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 5,
                    ),

                    // Profile picture aur fallback initial show karna.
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
