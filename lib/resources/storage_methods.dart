
import 'dart:typed_data';
import 'dart:convert';
import 'package:http/http.dart' as http;

class StorageMethods {
  // Cloudinary ka Cloud Name.
  final String cloudName = 'snimzyu5';

  // Cloudinary mein banaya hua Unsigned Upload Preset.
  final String uploadPreset = 'instagram_posts';

  // Ye function image ko Cloudinary par upload karega.
  // Upload hone ke baad image ka secure URL return karega.
  Future<String> uploadImageToCloudinary(Uint8List file) async {

    // Cloudinary upload API ka URL.
    final url = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );

    // MultipartRequest image file aur text fields dono bhej sakta hai.
    final request = http.MultipartRequest('POST', url);

    // Cloudinary ko batate hain ke kaunsa upload preset use karna hai.
    request.fields['upload_preset'] = uploadPreset;

    // Image ke bytes request ke saath attach kar rahe hain.
    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        file,
        filename: 'post.jpg',
      ),
    );

    // Request Cloudinary ko send karte hain.
    final response = await request.send();

    // Cloudinary ka response text mein convert karte hain.
    final responseBody = await response.stream.bytesToString();

    // Agar upload successful ho jaye.
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(responseBody);

      // Image ka permanent HTTPS URL return hoga.
      return data['secure_url'];
    } else {
      // Agar upload fail ho to error show hoga.
      throw Exception('Cloudinary upload failed: $responseBody');
    }
  }
}
