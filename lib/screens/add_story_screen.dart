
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
  // Selected story image ko temporarily memory mein store karna.
  Uint8List? _storyImage;

  // Upload ke waqt loading state control karna.
  bool _isLoading = false;

  // Gallery se story image select karna.
  Future<void> selectStoryImage() async {
    try {
      final XFile? file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
      );

      if (file == null) return;

      final Uint8List imageBytes = await file.readAsBytes();

      if (!mounted) return;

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

  // Selected image ko Cloudinary par upload karke
  // uska URL StoryMethods ke through Firestore mein save karna.
  Future<void> uploadStory() async {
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

  // Image preview ke liye reusable widget.
  // Is se selected image aur empty placeholder dono ka design consistent rahega.
  Widget buildImagePreview() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF171717),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white12,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: _storyImage == null
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add_photo_alternate_outlined,
                    color: Colors.white70,
                    size: 55,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Your story starts here',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Select a photo from your gallery',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 13,
                  ),
                ),
              ],
            )
          : Image.memory(
              _storyImage!,
              width: double.infinity,
              fit: BoxFit.contain,
            ),
    );
  }

  // Gallery selection button ka reusable modern design.
  Widget buildSelectButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: _isLoading ? null : selectStoryImage,
        icon: const Icon(Icons.photo_library_outlined),
        label: Text(
          _storyImage == null ? 'Select from Gallery' : 'Change Photo',
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: const BorderSide(
            color: Colors.white38,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  // Share button ko loading aur normal state ke mutabiq display karna.
  Widget buildShareButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: _isLoading ? null : uploadStory,
        icon: _isLoading
            ? const SizedBox(
                height: 19,
                width: 19,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.send_rounded),
        label: Text(
          _isLoading ? 'Uploading Story...' : 'Share Story',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0095F6),
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.blueGrey,
          disabledForegroundColor: Colors.white70,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080808),

      // AppBar ko dark theme aur subtle divider dena.
      appBar: AppBar(
        backgroundColor: const Color(0xFF080808),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Create Story',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: Colors.white12,
          ),
        ),
      ),

      // ConstrainedBox web par content ko excessively wide hone se rokta hai.
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 550,
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Share a moment',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'Choose a photo to share with your followers.',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Available space ko image preview ke liye use karna.
                  Expanded(
                    child: buildImagePreview(),
                  ),

                  const SizedBox(height: 22),

                  buildSelectButton(),

                  const SizedBox(height: 12),

                  buildShareButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
