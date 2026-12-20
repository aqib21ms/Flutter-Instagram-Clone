
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';

import 'package:instagram/resources/storage_methods.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController _fullnameController =
      TextEditingController();
  final TextEditingController _usernameController =
      TextEditingController();
  final TextEditingController _bioController =
      TextEditingController();

  // Selected image ke bytes temporarily store karne ke liye.
  Uint8List? _profileImage;

  // Existing profile picture ka URL store karne ke liye.
  String _photoUrl = '';

  bool _isLoading = true;
  bool _isSaving = false;

  // User ki existing information Firestore se load karna.
  Future<void> loadUserData() async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      if (snapshot.exists) {
        final data = snapshot.data()!;

        _fullnameController.text = data['fullname'] ?? '';
        _usernameController.text = data['username'] ?? '';
        _bioController.text = data['bio'] ?? '';
        _photoUrl = data['photoUrl'] ?? '';
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unable to load profile: $error'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  // Gallery se profile picture select karna.
  Future<void> selectProfileImage() async {
    try {
      final XFile? image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
      );

      if (image == null) return;

      final Uint8List imageBytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        _profileImage = imageBytes;
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to select image: $error'),
        ),
      );
    }
  }

  // Profile information aur selected picture save karna.
  Future<void> saveProfile() async {
    final fullname = _fullnameController.text.trim();
    final username = _usernameController.text.trim();
    final bio = _bioController.text.trim();

    if (fullname.isEmpty || username.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Name and username are required'),
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      // Agar new picture select ki hai to Cloudinary par upload karna.
      if (_profileImage != null) {
        _photoUrl = await StorageMethods()
            .uploadImageToCloudinary(_profileImage!);
      }

      // Updated profile information Firestore mein save karna.
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update({
        'fullname': fullname,
        'username': username,
        'bio': bio,
        'photoUrl': _photoUrl,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully'),
        ),
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to update profile: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // Reusable input field taake tamam fields ka design consistent rahe.
  Widget buildProfileField({
    required String label,
    required TextEditingController controller,
    String? hint,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 15,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: Colors.grey),
        hintStyle: const TextStyle(color: Colors.grey),
        filled: true,
        fillColor: const Color(0xFF121212),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF262626)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF262626)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Colors.blue,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  // Profile picture ka fallback icon.
  Widget buildDefaultProfileIcon() {
    return const Center(
      child: Icon(
        Icons.person,
        size: 55,
        color: Colors.white,
      ),
    );
  }

  // Existing profile picture ko loading aur error handling ke saath show karna.
  Widget buildProfileImage() {
    // New selected image ko existing image par priority dena.
    if (_profileImage != null) {
      return Image.memory(
        _profileImage!,
        width: 110,
        height: 110,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          debugPrint('Selected profile image preview failed: $error');
          return buildDefaultProfileIcon();
        },
      );
    }

    // Agar profile picture URL available nahi hai to default icon.
    if (_photoUrl.isEmpty) {
      return buildDefaultProfileIcon();
    }

    // Existing network image ko load karna.
    return Image.network(
      _photoUrl,
      width: 110,
      height: 110,
      fit: BoxFit.cover,

      // Image load hone tak progress indicator.
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;

        return const Center(
          child: SizedBox(
            height: 25,
            width: 25,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2,
            ),
          ),
        );
      },

      // Image fail hone par default profile icon.
      errorBuilder: (context, error, stackTrace) {
        debugPrint('Existing profile image failed: $error');
        return buildDefaultProfileIcon();
      },
    );
  }

  @override
  void dispose() {
    _fullnameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Edit Profile',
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

      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
          : Center(
              // Web par form ko bohat zyada wide hone se rokna.
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 550),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 10),

                      // Profile picture ko modern circular border dena.
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF555555),
                              width: 1.5,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 55,
                            backgroundColor: const Color(0xFF262626),
                            child: ClipOval(
                              child: buildProfileImage(),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Gallery se new picture select karne ka button.
                      Center(
                        child: TextButton.icon(
                          onPressed:
                              _isSaving ? null : selectProfileImage,
                          icon: const Icon(
                            Icons.camera_alt_outlined,
                            color: Colors.blue,
                            size: 19,
                          ),
                          label: const Text(
                            'Change Profile Picture',
                            style: TextStyle(
                              color: Colors.blue,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Section heading user ko form ka purpose batayegi.
                      const Text(
                        'Profile Information',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Full Name field.
                      buildProfileField(
                        label: 'Full Name',
                        controller: _fullnameController,
                        hint: 'Enter your full name',
                      ),

                      const SizedBox(height: 18),

                      // Username field.
                      buildProfileField(
                        label: 'Username',
                        controller: _usernameController,
                        hint: 'Enter your username',
                      ),

                      const SizedBox(height: 18),

                      // Bio field.
                      buildProfileField(
                        label: 'Bio',
                        controller: _bioController,
                        hint: 'Write something about yourself',
                        maxLines: 3,
                      ),

                      const SizedBox(height: 30),

                      // Save button aur saving indicator.
                      SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : saveProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3797EF),
                            disabledBackgroundColor:
                                const Color(0xFF245B85),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: _isSaving
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'Save Changes',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
