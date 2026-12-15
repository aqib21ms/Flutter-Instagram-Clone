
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

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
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
        title: const Text(
          'Edit Profile',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Profile picture preview show karna.
                  CircleAvatar(
                    radius: 55,
                    backgroundColor: Colors.grey,
                    backgroundImage: _profileImage != null
                        ? MemoryImage(_profileImage!)
                        : (_photoUrl.isNotEmpty
                            ? NetworkImage(_photoUrl)
                            : null) as ImageProvider?,
                    child: _profileImage == null && _photoUrl.isEmpty
                        ? const Icon(
                            Icons.person,
                            size: 55,
                            color: Colors.white,
                          )
                        : null,
                  ),

                  const SizedBox(height: 10),

                  // Gallery se new picture select karna.
                  TextButton(
                    onPressed: _isSaving ? null : selectProfileImage,
                    child: const Text(
                      'Change Profile Picture',
                      style: TextStyle(color: Colors.blue),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Full Name field.
                  TextField(
                    controller: _fullnameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      labelStyle: TextStyle(color: Colors.grey),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Username field.
                  TextField(
                    controller: _usernameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      labelStyle: TextStyle(color: Colors.grey),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Bio field.
                  TextField(
                    controller: _bioController,
                    maxLines: 3,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Bio',
                      hintText: 'Write something about yourself',
                      labelStyle: TextStyle(color: Colors.grey),
                      hintStyle: TextStyle(color: Colors.grey),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Save button profile information update karega.
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : saveProfile,
                      child: _isSaving
                          ? const CircularProgressIndicator()
                          : const Text('Save Changes'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
