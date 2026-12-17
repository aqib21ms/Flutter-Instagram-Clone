
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:instagram/resources/storage_methods.dart';
import 'package:instagram/resources/story_methods.dart';

class AddStoryScreen extends StatefulWidget {
  const AddStoryScreen({super.key});

  @override
  State<AddStoryScreen> createState() => _AddStoryScreenState();
}

class _AddStoryScreenState extends State<AddStoryScreen> {
  // Selected story image ke bytes temporarily store karna.
  Uint8List? _storyImage;

  // Upload ke waqt loading control karna.
  bool _isLoading = false;

  // Gallery se story image select karna.
  Future<void> selectStoryImage() async {
    try {
      final XFile? file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
      );

      // Agar user gallery se image select nahi karta.
      if (file == null) return;

      // Selected image ko bytes mein convert karna.
      final Uint8List imageBytes = await file.readAsBytes();

      if (!mounted) return;

      // Image preview ke liye memory mein store karna.
      setState(() {
        _storyImage = imageBytes;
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

  // Story image Cloudinary par upload aur Firestore mein save karna.
  Future<void> uploadStory() async {
    // Image select kiye baghair upload nahi hogi.
    if (_storyImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an image first'),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Step 1: Image Cloudinary par upload karna.
      final String imageUrl =
          await StorageMethods().uploadImageToCloudinary(
        _storyImage!,
      );

      // Step 2: Image URL StoryMethods ko dena.
      // StoryMethods user details aur expiry ke saath
      // story ko Firestore mein save karega.
      final String result = await StoryMethods().uploadStory(
        imageUrl: imageUrl,
        context: context,
      );

      if (!mounted) return;

      if (result == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Story uploaded successfully!'),
          ),
        );

        // Upload successful hone par previous screen par wapas jana.
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to upload story: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          'Create Story',
          style: TextStyle(color: Colors.white),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            // Selected image ka preview show karna.
            Expanded(
              child: Container(
                width: double.infinity,
                color: Colors.grey[900],
                child: _storyImage == null
                    ? const Center(
                        child: Icon(
                          Icons.add_photo_alternate,
                          color: Colors.white,
                          size: 80,
                        ),
                      )
                    : Image.memory(
                        _storyImage!,
                        fit: BoxFit.contain,
                      ),
              ),
            ),

            const SizedBox(height: 20),

            // Gallery se image select karne ka button.
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : selectStoryImage,
                child: const Text('Select Story Image'),
              ),
            ),

            const SizedBox(height: 12),

            // Story upload karne ka button.
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : uploadStory,
                child: _isLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text('Share Story'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
