
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:instagram/models/user.dart';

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

  // Screen open hote hi users fetch karna.
  @override
  void initState() {
    super.initState();
    _usersFuture = _fetchUsers();
  }

  // Firestore se users collection ka data fetch karna.
  Future<List<UserModel>> _fetchUsers() async {
    try {
      // Current logged-in user ki UID lena.
      final String? currentUid = FirebaseAuth.instance.currentUser?.uid;

      // Firestore ke users collection se records fetch karna.
      final querySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .get();

      // Firestore documents ko UserModel objects mein convert karna.
      final List<UserModel> users = [];

      for (final document in querySnapshot.docs) {
        try {
          final Map<String, dynamic> userData = document.data();

          // Agar UID field missing ho to document ID use karna.
          userData['uid'] ??= document.id;

          // Current logged-in user ko search list se exclude karna.
          if (userData['uid'] == currentUid) {
            continue;
          }

          // Valid user data ko model mein convert karna.
          users.add(UserModel.fromJson(userData));
        } catch (error) {
          // Malformed user document ko skip karna.
          debugPrint(
            'User parsing error (${document.id}): $error',
          );
        }
      }

      return users;
    } catch (error) {
      // Firestore error ko FutureBuilder tak forward karna.
      debugPrint('Users fetch error: $error');
      rethrow;
    }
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

                  // User ke type karne par search text update hoga.
                  onChanged: (value) {
                    setState(() {
                      _searchText = value.trim();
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

                    // Text likhne par clear button show hoga.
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

                // Firestore loading, error aur success states handle karna.
                Expanded(
                  child: FutureBuilder<List<UserModel>>(
                    future: _usersFuture,
                    builder: (context, snapshot) {
                      // Jab tak Firestore data fetch ho raha hai.
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Colors.white,
                          ),
                        );
                      }

                      // Firestore se data fetch karte waqt error aaye.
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

                              // Error ke baad dobara users fetch karna.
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

                      // Fetch successful hone ke baad initial state.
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
