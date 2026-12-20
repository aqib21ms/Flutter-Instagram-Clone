
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:instagram/models/user.dart';

// SharePostScreen post ko doosre users ke saath share karne ka interface hai.
class SharePostScreen extends StatefulWidget {
  const SharePostScreen({super.key});

  @override
  State<SharePostScreen> createState() => _SharePostScreenState();
}

class _SharePostScreenState extends State<SharePostScreen> {
  // Firestore se users fetch karne ka Future.
  late Future<List<UserModel>> _usersFuture;

  @override
  void initState() {
    super.initState();
    _usersFuture = _fetchUsers();
  }

  // Firestore users collection se suggested users fetch karna.
  Future<List<UserModel>> _fetchUsers() async {
    try {
      final String? currentUid =
          FirebaseAuth.instance.currentUser?.uid;

      final querySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .get();

      final List<UserModel> users = [];

      for (final document in querySnapshot.docs) {
        try {
          final Map<String, dynamic> userData = document.data();

          // UID missing ho to document ID use karna.
          userData['uid'] ??= document.id;

          // Logged-in user ko suggested list se exclude karna.
          if (userData['uid'] == currentUid) {
            continue;
          }

          users.add(UserModel.fromJson(userData));
        } catch (error) {
          debugPrint(
            'User parsing error (${document.id}): $error',
          );
        }
      }

      return users;
    } catch (error) {
      debugPrint('Suggested users fetch error: $error');
      rethrow;
    }
  }

  // User ki profile picture show karna.
  Widget _buildUserAvatar(UserModel user) {
    return CircleAvatar(
      radius: 25,
      backgroundColor: Colors.grey.shade800,
      child: user.photoUrl.isNotEmpty
          ? ClipOval(
              child: Image.network(
                user.photoUrl,
                width: 50,
                height: 50,
                fit: BoxFit.cover,

                // Image load fail hone par default avatar show karna.
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 28,
                  );
                },
              ),
            )
          : const Icon(
              Icons.person,
              color: Colors.white,
              size: 28,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          'Share Post',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 630,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Users search field Step 4 mein functional hogi.
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search users...',
                    hintStyle: const TextStyle(color: Colors.grey),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Colors.grey,
                    ),
                    filled: true,
                    fillColor: const Color(0xFF262626),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 12,
                    ),
                  ),
                  style: const TextStyle(color: Colors.white),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Suggested',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                // Firestore se suggested users load karna.
                Expanded(
                  child: FutureBuilder<List<UserModel>>(
                    future: _usersFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Colors.white,
                          ),
                        );
                      }

                      // Firestore error handle karna aur Retry option dena.
                      if (snapshot.hasError) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: Colors.redAccent,
                                size: 45,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Unable to load users.',
                                style: TextStyle(color: Colors.white),
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    _usersFuture = _fetchUsers();
                                  });
                                },
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        );
                      }

                      final users = snapshot.data ?? [];

                      // Agar koi doosra registered user available nahi.
                      if (users.isEmpty) {
                        return const Center(
                          child: Text(
                            'No suggested users available.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        );
                      }

                      // Suggested users ki list show karna.
                      return ListView.builder(
                        itemCount: users.length,
                        itemBuilder: (context, index) {
                          final user = users[index];

                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 5,
                            ),

                            // User ki profile picture.
                            leading: _buildUserAvatar(user),

                            // Username show karna.
                            title: Text(
                              user.username,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            // Full name show karna.
                            subtitle: Text(
                              user.fullname,
                              style: const TextStyle(
                                color: Colors.grey,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),

                // Send functionality baad ke steps mein connect hogi.
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: null,
                    child: const Text('Send'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
