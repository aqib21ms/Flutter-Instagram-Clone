
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:instagram/resources/storage_methods.dart';
import 'package:instagram/resources/post_methods.dart';

class AddPostScreen extends StatefulWidget {
  const AddPostScreen({super.key});

  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  Uint8List? image;

  final TextEditingController captionController =
      TextEditingController();

  bool isLoading = false;

  // Gallery se image select karne ka function.
  Future<void> selectImage() async {
    final ImagePicker picker = ImagePicker();

    final XFile? file = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (file != null) {
      final Uint8List imageBytes = await file.readAsBytes();

      setState(() {
        image = imageBytes;
      });
    }
  }

  // UPDATED: Image upload aur Firestore save dono ek function mein.
  Future<void> uploadPost() async {
    if (image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an image first'),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // Step 1: Image Cloudinary par upload hogi.
      final String imageUrl =
          await StorageMethods().uploadImageToCloudinary(image!);

      // Step 2: Caption aur image URL Firestore mein save honge.
      final String result = await PostMethods().uploadPost(
        description: captionController.text.trim(),
        postUrl: imageUrl,
        context: context,
      );

      if (!mounted) return;

      if (result == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Post uploaded successfully!'),
          ),
        );

        // Post upload hone ke baad feed screen par wapas jayenge.
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result)),
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    captionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Create Post'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(
                height: 300,
                width: double.infinity,
                color: Colors.grey[900],
                child: image == null
                    ? const Center(
                        child: Icon(
                          Icons.image,
                          size: 80,
                          color: Colors.white,
                        ),
                      )
                    : Image.memory(
                        image!,
                        fit: BoxFit.cover,
                      ),
              ),

              const SizedBox(height: 15),

              ElevatedButton(
                onPressed: isLoading ? null : selectImage,
                child: const Text('Select Image'),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: captionController,
                maxLines: 3,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Write a caption...',
                  hintStyle: TextStyle(color: Colors.grey),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : uploadPost,
                  child: isLoading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text('Post'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
