
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FollowingScreen extends StatelessWidget {
  final String uid;

  const FollowingScreen({
    super.key,
    required this.uid,
  });

  @override
  Widget build(BuildContext context) {
    // KYUN: Current user ki following list Firebase se real-time
    // update karne ke liye snapshots use kar rahe hain.
    final followingStream = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .snapshots();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          'Following',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: followingStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Error loading following',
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

          // KYUN: Following array se un tamam users ki IDs milengi
          // jinhein current user follow kar raha hai.
          final userData = snapshot.data!.data()!;
          final List<String> followings = List<String>.from(
            userData['followings'] ?? [],
          );

          if (followings.isEmpty) {
            return const Center(
              child: Text(
                'Not following anyone yet',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          return ListView.builder(
            itemCount: followings.length,
            itemBuilder: (context, index) {
              final followingUid = followings[index];

              // KYUN: Har following user ki profile information
              // uski UID se Firestore mein fetch kar rahe hain.
              return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .doc(followingUid)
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

                  final followingData = userSnapshot.data!.data()!;

                  final username = followingData['username'] ?? '';
                  final fullname = followingData['fullname'] ?? '';
                  final photoUrl = followingData['photoUrl'] ?? '';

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
