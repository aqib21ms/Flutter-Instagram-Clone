
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

// Gallery ya Camera se image select karke uske bytes return karna.
Future<dynamic> pickImage(ImageSource source) async {
  try {
    final ImagePicker imagePicker = ImagePicker();

    final XFile? file = await imagePicker.pickImage(
      source: source,
    );

    // User image select na kare to null return karna.
    if (file == null) {
      return null;
    }

    // Selected image ko bytes mein convert karke return karna.
    return await file.readAsBytes();
  } catch (error) {
    debugPrint('Image selection failed: $error');
    return null;
  }
}

// App mein consistent SnackBar message show karna.
void showSnackBar(String content, BuildContext context) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        content,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
        ),
      ),
      backgroundColor: const Color(0xFF262626),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      margin: const EdgeInsets.all(12),
    ),
  );
}
