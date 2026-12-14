
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FollowersScreen extends StatelessWidget {
  // Jis user ki followers list dekhni hai uski UID.
  final String uid;

  const FollowersScreen({
    super.key,
    required this.uid,
  });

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
        title: const Text(
          'Followers',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // Firebase se followers ki list lena.
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: followersStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Error loading followers',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
              child: Text(
                'User not found',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          // Firestore se followers ki UID list lena.
          final userData = snapshot.data!.data()!;
          final List<String> followers = List<String>.from(
            userData['followers'] ?? [],
          );

          if (followers.isEmpty) {
            return const Center(
              child: Text(
                'No followers yet',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          // Har follower ki details show karna.
          return ListView.builder(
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
                      leading: CircleAvatar(
                        backgroundColor: Colors.grey,
                      ),
                      title: Text(
                        'Loading...',
                        style: TextStyle(color: Colors.white),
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
                    leading: CircleAvatar(
                      radius: 23,
                      backgroundColor: Colors.grey,
                      backgroundImage: photoUrl.isNotEmpty
                          ? NetworkImage(photoUrl)
                          : null,
                      child: photoUrl.isEmpty
                          ? Text(
                              username.isNotEmpty
                                  ? username[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(color: Colors.white),
                            )
                          : null,
                    ),

                    title: Text(
                      username,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    subtitle: Text(
                      fullname,
                      style: const TextStyle(color: Colors.grey),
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
