
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:instagram/models/user.dart';
import 'package:instagram/screens/profile_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  // Search field ka text manage karne ke liye controller.
  final TextEditingController _searchController = TextEditingController();

  // Search text change hone par UI update hoga.
  String _searchText = '';

  // Firestore se users fetch karne ka Future.
  late Future<List<UserModel>> _usersFuture;

  @override
  void initState() {
    super.initState();
    _usersFuture = _fetchUsers();
  }

  // Firestore se users collection ka data fetch karna.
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

          // Current user ko search results se exclude karna.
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
      debugPrint('Users fetch error: $error');
      rethrow;
    }
  }

  // Username aur fullname dono ke mutabiq users filter karna.
  List<UserModel> _searchUsers(List<UserModel> users) {
    // Search text ko lowercase mein convert karna.
    final String query = _searchText.toLowerCase().trim();

    // Empty search par koi results show nahi karne.
    if (query.isEmpty) {
      return [];
    }

    // Username ya fullname mein query match karne wale users return karna.
    return users.where((user) {
      final String username = user.username.toLowerCase();
      final String fullname = user.fullname.toLowerCase();

      return username.contains(query) || fullname.contains(query);
    }).toList();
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

                // Image load na ho to default avatar show karna.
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

  // Selected user ki profile open karna.
  void _navigateToProfile(String uid) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfileScreen(uid: uid),
      ),
    );
  }

  // Controller ko memory se release karna.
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
        elevation: 0,
        title: const Text(
          'Search',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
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
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Functional search field.
                TextField(
                  controller: _searchController,

                  // Search text update karna.
                  onChanged: (value) {
                    setState(() {
                      _searchText = value;
                    });
                  },

                  style: const TextStyle(
                    color: Colors.white,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search users',
                    hintStyle: const TextStyle(
                      color: Colors.grey,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Colors.grey,
                    ),

                    // Text likhne par clear button show karna.
                    suffixIcon: _searchText.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchText = '';
                              });
                            },
                            icon: const Icon(
                              Icons.close,
                              color: Colors.grey,
                            ),
                          )
                        : null,

                    filled: true,
                    fillColor: const Color(0xFF262626),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Firestore users aur search results handle karna.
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
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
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

                      // Username aur fullname dono se matching users hasil karna.
                      final filteredUsers = _searchUsers(users);

                      // Search empty state.
                      if (_searchText.trim().isEmpty) {
                        return const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.search,
                                size: 55,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 12),
                              Text(
                                'Search for users',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Find people and explore their profiles.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      // Koi matching user na mile.
                      if (filteredUsers.isEmpty) {
                        return const Center(
                          child: Text(
                            'No users found.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                        );
                      }

                      // Clickable Instagram-style user search results.
                      return ListView.builder(
                        itemCount: filteredUsers.length,
                        itemBuilder: (context, index) {
                          final user = filteredUsers[index];

                          return InkWell(
                            // Selected user ki profile open karna.
                            onTap: () {
                              _navigateToProfile(user.uid);
                            },
                            child: ListTile(
                              contentPadding:
                                  const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),

                              // User ki profile picture.
                              leading: _buildUserAvatar(user),

                              // Username bold mein show karna.
                              title: Text(
                                user.username,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),

                              // Full name username ke neeche show karna.
                              subtitle: Text(
                                user.fullname,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                ),
                              ),

                              // Profile open karne ka indicator.
                              trailing: const Icon(
                                Icons.chevron_right,
                                color: Colors.grey,
                              ),
                            ),
                          );
                        },
                      );
                    },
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
