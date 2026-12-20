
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

  // Search field ka text manage karne ke liye controller.
  final TextEditingController _searchController =
      TextEditingController();

  // Search field mein enter kiya gaya text.
  String _searchText = '';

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

  // Username ya fullname ke through users filter karna.
  List<UserModel> _searchUsers(List<UserModel> users) {
    final String query = _searchText.toLowerCase().trim();

    // Search empty ho to saare suggested users show karna.
    if (query.isEmpty) {
      return users;
    }

    return users.where((user) {
      return user.username.toLowerCase().contains(query) ||
          user.fullname.toLowerCase().contains(query);
    }).toList();
  }

  // Search field mein text change hone par results update karna.
  void _onSearchChanged(String value) {
    setState(() {
      _searchText = value;
    });
  }

  // Search field ka text clear karna.
  void _clearSearch() {
    _searchController.clear();

    setState(() {
      _searchText = '';
    });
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

  // Screen close hone par controller dispose karna.
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
                // Search field ko username aur fullname search se connect karna.
                TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Search users...',
                    hintStyle: const TextStyle(color: Colors.grey),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Colors.grey,
                    ),

                    // Search text hone par clear button show karna.
                    suffixIcon: _searchText.isNotEmpty
                        ? IconButton(
                            onPressed: _clearSearch,
                            icon: const Icon(
                              Icons.close,
                              color: Colors.grey,
                            ),
                          )
                        : null,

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

                      // Search query ke mutabiq users filter karna.
                      final filteredUsers = _searchUsers(users);

                      // Search result na milne par message show karna.
                      if (filteredUsers.isEmpty) {
                        return Center(
                          child: Text(
                            _searchText.isNotEmpty
                                ? 'No users found.'
                                : 'No suggested users available.',
                            style: const TextStyle(
                              color: Colors.grey,
                            ),
                          ),
                        );
                      }

                      // Filtered suggested users ki list show karna.
                      return ListView.builder(
                        itemCount: filteredUsers.length,
                        itemBuilder: (context, index) {
                          final user = filteredUsers[index];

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
